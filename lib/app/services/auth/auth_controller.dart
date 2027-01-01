import 'dart:async';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trufapp/app/core/models/perfil_usuario.dart';
import 'package:trufapp/app/core/routes/pages_routes.dart';
import 'package:trufapp/app/pages/autoriza_page/autoriza_page.dart';
import 'package:trufapp/app/pages/vendas/vendas_controller.dart';
import 'package:trufapp/app/services/auth/auth_services.dart';
import 'package:trufapp/app/services/settings/configuracao_cliente.dart';
import 'package:trufapp/app/pages/clientes/clientes_controller.dart';
import 'package:trufapp/app/pages/nova_venda/nova_venda_controller.dart';
import 'package:trufapp/app/pages/produtos/produtos_controller.dart';

class AuthController extends GetxController {
  final AuthService _authService = AuthService();
  final SupabaseClient _db = Supabase.instance.client;

  static AuthController get to => Get.find<AuthController>();

  final Rxn<User> user = Rxn<User>();
  final Rxn<PerfilUsuario> perfil = Rxn<PerfilUsuario>();

  /// Nome da empresa de quem está logado (cabeçalho das Configurações).
  final RxnString nomeEmpresa = RxnString();

  static const _avisoSuspenso =
      'O acesso desta empresa está suspenso. Entre em contato com o suporte.';

  /// Conta sem perfil (ex.: conta do Venduxx Painel) não usa o App.
  static const _avisoSemPerfil =
      'Esta conta não tem acesso ao App. Use a conta do seu estabelecimento.';

  /// true quando a última leitura do perfil achou a conta SEM perfil
  /// (diferente de "sem conexão", que também devolve nulo).
  bool _contaSemPerfil = false;

  StreamSubscription<AuthState>? _authSubscription;

  bool get isAuthenticated => user.value != null;
  bool get ehAdmin => perfil.value?.isAdmin ?? false;

  @override
  void onInit() {
    super.onInit();

    user.value = _authService.currentUser;

    // Só acompanha quem está logado. NÃO navega aqui: antes, qualquer
    // evento (renovar o token a cada hora, trocar senha ou e-mail) jogava
    // a pessoa de volta para a Home.
    _authSubscription = _authService.authStateChanges.listen((data) {
      user.value = data.session?.user;
      if (data.event == AuthChangeEvent.signedOut) {
        perfil.value = null;
        nomeEmpresa.value = null;
      }
    });

    // App aberto já logado (ex.: recarregou a página): confere se a conta
    // continua liberada.
    if (user.value != null) _conferirAcesso();
  }

  /// Relê o perfil do usuário logado. Se a conta foi bloqueada ou recusada
  /// enquanto a pessoa usava o app, tira ela do app.
  Future<void> carregarPerfil() async {
    final p = await _lerPerfil();
    if (p == null) {
      if (_contaSemPerfil) await _sairComAviso(_avisoSemPerfil);
      return;
    }
    final motivo = p.motivoSemAcesso;
    if (motivo != null) {
      await _sairComAviso(motivo);
    } else if (await _empresaSuspensa()) {
      await _sairComAviso(_avisoSuspenso, titulo: 'Acesso suspenso');
    }
  }

  /// Chamado pelo login, logo depois de entrar.
  Future<void> entrarNoApp() async {
    // Nada da conta anterior fica na memória (configurações, vendas).
    _limparSessao();
    final p = await _lerPerfil();
    if (p == null && _contaSemPerfil) {
      await _sairComAviso(_avisoSemPerfil);
      return;
    }
    if (p == null) {
      // Não conseguiu ler o perfil (ex.: sem conexão): segue para a Home;
      // o banco continua barrando quem não pode.
      Get.offAllNamed(Routes.dashboard);
      return;
    }
    if (p.motivoSemAcesso != null) {
      await _sairComAviso(p.motivoSemAcesso!);
      return;
    }
    if (await _empresaSuspensa()) {
      await _sairComAviso(_avisoSuspenso, titulo: 'Acesso suspenso');
      return;
    }
    if (!p.aprovado) {
      await _authService.logout();
      perfil.value = null;
      Get.offAll(() => const AutorizaPage());
      return;
    }
    Get.offAllNamed(Routes.dashboard);
  }

  Future<void> _conferirAcesso() async {
    final p = await _lerPerfil();
    if (p == null) {
      if (_contaSemPerfil) await _sairComAviso(_avisoSemPerfil);
      return;
    }
    if (p.motivoSemAcesso != null) {
      await _sairComAviso(p.motivoSemAcesso!);
    } else if (await _empresaSuspensa()) {
      await _sairComAviso(_avisoSuspenso, titulo: 'Acesso suspenso');
    } else if (!p.aprovado) {
      await _authService.logout();
      perfil.value = null;
      Get.offAll(() => const AutorizaPage());
    }
  }

  Future<PerfilUsuario?> _lerPerfil() async {
    _contaSemPerfil = false;
    final id = _db.auth.currentUser?.id;
    if (id == null) {
      perfil.value = null;
      return null;
    }
    try {
      final linha = await _db
          .from('perfil')
          .select(
            'id, nome, email, telefone, ddi, foto_url, is_admin, aprovado, '
            'pode_vender_rua, bloqueado_em, recusado_em, esconder_valores, id_empresa',
          )
          .eq('id', id)
          .maybeSingle();
      if (linha == null) {
        // Logado, conexão ok, mas sem perfil: conta que não é do App.
        _contaSemPerfil = true;
        perfil.value = null;
        return null;
      }
      final p = PerfilUsuario.fromMap(linha);
      perfil.value = p;
      // Nome da empresa (o banco só devolve a da própria pessoa).
      final empresa = await _db.from('empresa').select('nome').maybeSingle();
      nomeEmpresa.value = empresa?['nome'] as String?;
      return p;
    } catch (_) {
      return null; // sem conexão: mantém o que já tinha
    }
  }

  /// A empresa está suspensa ou com o teste vencido? O banco só responde
  /// sim/não ("posso entrar?"). Sem conexão: deixa seguir (o banco
  /// continua barrando).
  Future<bool> _empresaSuspensa() async {
    try {
      return (await _db.rpc('acesso_liberado')) == false;
    } catch (_) {
      return false;
    }
  }

  /// Apaga da memória o que era da conta anterior: configurações do
  /// negócio e a tela de Vendas (que fica viva entre as abas).
  /// Ao entrar e ao sair, apaga da memória tudo o que é da empresa
  /// anterior (configuração, listas e telas que ficam guardadas).
  void _limparSessao() {
    if (Get.isRegistered<ConfiguracaoCliente>()) {
      Get.delete<ConfiguracaoCliente>(force: true);
    }
    if (Get.isRegistered<VendasController>()) {
      Get.delete<VendasController>(force: true);
    }
    if (Get.isRegistered<ClientesController>()) {
      Get.delete<ClientesController>(force: true);
    }
    if (Get.isRegistered<ProdutosController>()) {
      Get.delete<ProdutosController>(force: true);
    }
    if (Get.isRegistered<NovaVendaController>()) {
      Get.delete<NovaVendaController>(force: true);
    }
  }

  Future<void> _sairComAviso(
    String motivo, {
    String titulo = 'Sem acesso',
  }) async {
    await _authService.logout();
    perfil.value = null;
    nomeEmpresa.value = null;
    _limparSessao();
    Get.offAllNamed(Routes.login);
    Get.snackbar(titulo, motivo, duration: const Duration(seconds: 6));
  }

  Future<void> logout() async {
    await _authService.logout();
    perfil.value = null;
    nomeEmpresa.value = null;
    _limparSessao();
    Get.offAllNamed(Routes.initial);
  }

  @override
  void onClose() {
    _authSubscription?.cancel();
    super.onClose();
  }
}
