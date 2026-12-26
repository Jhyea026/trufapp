import 'package:get/get.dart';
import 'package:trufapp/app/pages/configuracoes/configuracoes_service.dart';
import 'package:trufapp/app/pages/configuracoes/models/config_models.dart';
import 'package:trufapp/app/services/auth/auth_controller.dart';

/// Tela principal de Configurações: perfil + números do bloco Negócio
/// (só admin).
class ConfiguracoesController extends GetxController {
  final _repo = ConfiguracoesRepository();
  AuthController get sessao => AuthController.to;

  final RxInt aguardando = 0.obs;
  final RxInt naRua = 0.obs;
  final RxInt categorias = 0.obs;
  final Rx<ConfiguracaoNegocio> config = const ConfiguracaoNegocio().obs;

  @override
  void onInit() {
    super.onInit();
    carregar();
  }

  /// Relê o perfil e, para o admin, os números do bloco Negócio.
  Future<void> carregar() async {
    await sessao.carregarPerfil();
    if (!sessao.ehAdmin) return;
    try {
      final r = await Future.wait<dynamic>([
        _repo.usuarios(),
        _repo.saidasAbertas(),
        _repo.categorias(),
        _repo.configuracao(),
      ]);
      final usuarios = r[0] as List<UsuarioResumo>;
      aguardando.value = usuarios
          .where((u) => u.situacao == SituacaoUsuario.aguardando)
          .length;
      naRua.value = (r[1] as List).length;
      categorias.value = (r[2] as List<CategoriaResumo>)
          .where((c) => c.ativo)
          .length;
      config.value = r[3] as ConfiguracaoNegocio;
    } catch (_) {
      // sem conexão: os números ficam como estavam
    }
  }
}
