import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/components/botao_primario.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/pages/configuracoes/configuracoes_service.dart';
import 'package:trufapp/app/pages/configuracoes/models/config_models.dart';
import 'package:trufapp/app/pages/configuracoes/widgets/config_widgets.dart';
import 'package:trufapp/app/services/auth/auth_controller.dart';
import 'package:trufapp/app/utils/data_hora.dart';
import 'package:trufapp/app/utils/moeda.dart';
import 'package:trufapp/app/utils/whatsapp.dart';

/// Tela 3b · Detalhe do usuário (admin):
///   foto · DADOS (nome, telefone, e-mail de login) [Salvar dados]
///   SENHA (Redefinir senha) · PERMISSÕES (vender na rua, admin)
///   ESTE MÊS · [Bloquear acesso] ou [Desbloquear]
///
/// Devolve true se mudou algo (para a lista recarregar).
class UsuarioDetalhePage extends StatefulWidget {
  final UsuarioResumo usuario;
  const UsuarioDetalhePage({super.key, required this.usuario});

  @override
  State<UsuarioDetalhePage> createState() => _UsuarioDetalhePageState();
}

class _UsuarioDetalhePageState extends State<UsuarioDetalhePage> {
  final _repo = ConfiguracoesRepository();
  late final _nome = TextEditingController(text: widget.usuario.nome);
  late final _telefone = TextEditingController(
    text: widget.usuario.telefone ?? '',
  );
  late final _email = TextEditingController(text: widget.usuario.email);
  final _login = TextEditingController();
  String? _loginAtual;

  late UsuarioResumo u = widget.usuario;
  ResumoUsuarioMes _mes = const ResumoUsuarioMes();
  Uint8List? _fotoNova;
  String? _nomeArquivo;
  bool _removerFoto = false;
  bool _salvando = false;
  bool _ocupado = false;
  bool _mudou = false;

  bool get _souEu => u.id == AuthController.to.perfil.value?.id;
  bool get _bloqueado => u.situacao == SituacaoUsuario.bloqueado;

  @override
  void initState() {
    super.initState();
    _repo
        .loginDe(u.id)
        .then((l) {
          if (!mounted) return;
          setState(() {
            _loginAtual = l;
            _login.text = l ?? '';
          });
        })
        .catchError((_) {});
    _repo
        .resumoMes(u.id)
        .then((m) {
          if (mounted) setState(() => _mes = m);
        })
        .catchError((_) {});
  }

  @override
  void dispose() {
    _nome.dispose();
    _telefone.dispose();
    _email.dispose();
    _login.dispose();
    super.dispose();
  }

  Future<void> _recarregar() async {
    final lista = await _repo.usuarios();
    final novo = lista.where((x) => x.id == u.id).firstOrNull;
    if (novo != null && mounted) setState(() => u = novo);
  }

  /// Executa uma ação do admin; devolve true se deu certo.
  Future<bool> _executar(Future<void> Function() f, String ok) async {
    setState(() => _ocupado = true);
    try {
      await f();
      _mudou = true;
      await _recarregar();
      Get.snackbar('Pronto', ok);
      return true;
    } on PostgrestException catch (e) {
      Get.snackbar('Não foi possível', e.message);
    } catch (e) {
      Get.snackbar('Não foi possível', '$e'.replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
    return false;
  }

  Future<void> _escolherFoto() async {
    final img = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 600,
    );
    if (img == null) return;
    final bytes = await img.readAsBytes();
    setState(() {
      _fotoNova = bytes;
      _nomeArquivo = img.name;
      _removerFoto = false;
    });
  }

  Future<void> _salvarDados() async {
    final nome = _nome.text.trim();
    final email = _email.text.trim().toLowerCase();
    if (nome.isEmpty) {
      Get.snackbar('Confira', 'Informe o nome');
      return;
    }
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      Get.snackbar('Confira', 'E-mail inválido');
      return;
    }
    setState(() => _salvando = true);
    try {
      String? fotoUrl;
      if (_fotoNova != null) {
        fotoUrl = await _repo.enviarFoto(
          u.id,
          _fotoNova!,
          _nomeArquivo ?? 'foto.jpg',
        );
      }
      await _repo.atualizarUsuario(
        u.id,
        nome: nome,
        telefone: _telefone.text,
        fotoUrl: fotoUrl,
        removerFoto: _removerFoto,
      );
      if ((_fotoNova != null || _removerFoto) && u.fotoUrl != null) {
        await _repo.removerFoto(u.fotoUrl);
      }
      final login = _login.text.trim().toLowerCase();
      if (login.isNotEmpty && login != (_loginAtual ?? '')) {
        await _repo.trocarLoginDeUsuario(u.id, login);
        _loginAtual = login;
      }
      if (email != u.email.toLowerCase()) {
        await _repo.trocarEmailDeUsuario(u.id, email);
      }
      _mudou = true;
      _fotoNova = null;
      _removerFoto = false;
      await _recarregar();
      if (_souEu) await AuthController.to.carregarPerfil();
      Get.snackbar('Pronto', 'Dados de ${u.nome} salvos');
    } on PostgrestException catch (e) {
      Get.snackbar('Não foi possível salvar', e.message);
    } catch (e) {
      Get.snackbar(
        'Não foi possível salvar',
        '$e'.replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  Future<void> _redefinirSenha() async {
    final senha = await RedefinirSenhaPainel.abrir(u.nome);
    if (senha == null) return;
    final ok = await _executar(
      () => _repo.redefinirSenha(u.id, senha),
      'Senha de ${u.nome} redefinida',
    );
    if (!ok || !mounted) return;
    // Oferece mandar a senha para a pessoa.
    await Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.lightMocha10,
        title: AppText(
          text: 'Senha redefinida',
          fontSize: 18,
          fontWeight: AppFontsWeight.bold,
          color: AppColors.darkMocha240,
        ),
        content: AppText(
          text: 'Nova senha de ${u.nome}: $senha',
          fontSize: 14,
          color: AppColors.darkMocha240,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: senha));
              Get.back();
              Get.snackbar('Copiado', 'Senha copiada');
            },
            child: const Text(
              'Copiar',
              style: TextStyle(color: AppColors.darkMocha420),
            ),
          ),
          if ((u.telefone ?? '').isNotEmpty)
            TextButton(
              onPressed: () {
                Get.back();
                WhatsApp.abrir(
                  telefone: u.telefone,
                  texto: 'Olá, ${u.nome}! Sua nova senha do TrufApp é: $senha',
                );
              },
              child: const Text(
                'Enviar no WhatsApp',
                style: TextStyle(
                  color: AppColors.darkMocha420,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          TextButton(
            onPressed: () => Get.back(),
            child: const Text(
              'Fechar',
              style: TextStyle(color: AppColors.darkMocha150),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _bloquear() async {
    final ok = await confirmarAcao(
      titulo: 'Bloquear o acesso de ${u.nome}?',
      mensagem:
          'A pessoa sai do app e não consegue mais entrar. As vendas e o histórico continuam guardados.',
      confirmar: 'Bloquear',
      perigosa: true,
    );
    if (ok)
      _executar(() => _repo.bloquear(u.id), 'Acesso de ${u.nome} bloqueado');
  }

  @override
  Widget build(BuildContext context) {
    final temFoto =
        !_removerFoto &&
        (_fotoNova != null || (u.fotoUrl?.isNotEmpty ?? false));

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Get.back(result: _mudou);
      },
      child: ConfigScaffold(
        titulo: u.nome,
        acoes: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: AppText(
                text: 'Desde ${DataHora.data(u.criadoEm)}',
                fontSize: 12,
                color: AppColors.darkMocha150,
              ),
            ),
          ),
        ],
        children: [
          const SizedBox(height: 4),
          Center(
            child: _fotoNova != null
                ? GestureDetector(
                    onTap: _escolherFoto,
                    child: CircleAvatar(
                      radius: 38,
                      backgroundImage: MemoryImage(_fotoNova!),
                    ),
                  )
                : AvatarUsuario(
                    nome: u.nome,
                    fotoUrl: _removerFoto ? null : u.fotoUrl,
                    tamanho: 76,
                    aoTocar: _escolherFoto,
                  ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(
                onPressed: _escolherFoto,
                child: AppText(
                  text: temFoto ? 'Trocar foto' : 'Adicionar foto',
                  fontSize: 13,
                  fontWeight: AppFontsWeight.semiBold,
                  color: AppColors.darkMocha420,
                ),
              ),
              if (temFoto)
                TextButton(
                  onPressed: () => setState(() {
                    _fotoNova = null;
                    _removerFoto = true;
                  }),
                  child: AppText(
                    text: 'Remover',
                    fontSize: 13,
                    color: AppColors.darkMocha150,
                  ),
                ),
            ],
          ),

          const ConfigSecao('Dados'),
          ConfigCampo(
            rotulo: 'Nome',
            controller: _nome,
            capitalizacao: TextCapitalization.words,
          ),
          ConfigCampo(
            rotulo: 'Usuário (para entrar)',
            controller: _login,
            formatadores: [
              FilteringTextInputFormatter.allow(RegExp(r'[a-z0-9._-]')),
            ],
          ),
          ConfigCampo(
            rotulo: 'Telefone',
            controller: _telefone,
            teclado: TextInputType.phone,
          ),
          ConfigCampo(
            rotulo: 'E-mail de login',
            controller: _email,
            teclado: TextInputType.emailAddress,
          ),
          BotaoPrimario(
            texto: 'Salvar dados',
            expandir: true,
            carregando: _salvando,
            onPressed: _salvando ? null : _salvarDados,
          ),

          const ConfigSecao('Senha'),
          ConfigCartao(
            children: [
              ConfigItem(
                icone: LucideIcons.key_round,
                texto: 'Redefinir senha',
                onTap: _ocupado ? null : _redefinirSenha,
              ),
            ],
          ),

          if (!_bloqueado) ...[
            const ConfigSecao('Permissões'),
            ConfigCartao(
              children: [
                ConfigChave(
                  texto: 'Pode vender na rua',
                  apoio: u.naRua ? 'Está na rua agora' : null,
                  valor: u.podeVenderRua,
                  onChanged: _ocupado
                      ? null
                      : (v) => _executar(
                          () => _repo.liberarVendaRua(u.id, v),
                          v
                              ? '${u.nome} pode vender na rua'
                              : '${u.nome} não vende mais na rua',
                        ),
                ),
                ConfigChave(
                  texto: 'Administrador',
                  apoio: 'Vê tudo e mexe nas configurações',
                  valor: u.isAdmin,
                  onChanged: _ocupado || (_souEu && u.isAdmin)
                      ? null
                      : (v) => _executar(
                          () => _repo.definirAdmin(u.id, v),
                          v
                              ? '${u.nome} agora é administrador'
                              : '${u.nome} não é mais administrador',
                        ),
                ),
              ],
            ),
          ],

          const ConfigSecao('Este mês'),
          ConfigCartao(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            children: [
              Column(
                spacing: 6,
                children: [
                  _linha(
                    'Vendas',
                    '${_mes.qtdVendas} · ${Moeda.formatar(_mes.totalVendas)}',
                  ),
                  _linha('Saídas na rua', '${_mes.saidas}'),
                ],
              ),
            ],
          ),

          const SizedBox(height: 20),
          if (!_souEu)
            _bloqueado
                ? BotaoPrimario(
                    texto: 'Desbloquear acesso',
                    expandir: true,
                    carregando: _ocupado,
                    onPressed: _ocupado
                        ? null
                        : () => _executar(
                            () => _repo.desbloquear(u.id),
                            '${u.nome} pode usar o app de novo',
                          ),
                  )
                : OutlinedButton(
                    onPressed: _ocupado ? null : _bloquear,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red.shade700,
                      side: BorderSide(color: Colors.red.shade700),
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Bloquear acesso',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
          if (_bloqueado) ...[
            const SizedBox(height: 8),
            AppText(
              text:
                  'Ao desbloquear, a liberação para vender na rua volta desligada.',
              fontSize: 12,
              color: AppColors.darkMocha150,
            ),
          ],
        ],
      ),
    );
  }

  Widget _linha(String a, String b) => Row(
    children: [
      Expanded(
        child: AppText(text: a, fontSize: 14, color: AppColors.darkMocha240),
      ),
      AppText(
        text: b,
        fontSize: 14,
        fontWeight: AppFontsWeight.semiBold,
        color: AppColors.darkMocha240,
      ),
    ],
  );
}

/// Painel "Redefinir senha": digita (ou gera) a nova senha.
/// Devolve a senha escolhida, ou nulo se cancelou.
class RedefinirSenhaPainel extends StatefulWidget {
  final String nome;
  const RedefinirSenhaPainel({super.key, required this.nome});

  static Future<String?> abrir(String nome) =>
      Get.dialog<String>(RedefinirSenhaPainel(nome: nome));

  @override
  State<RedefinirSenhaPainel> createState() => _RedefinirSenhaPainelState();
}

class _RedefinirSenhaPainelState extends State<RedefinirSenhaPainel> {
  final _senha = TextEditingController();
  String? _erro;

  @override
  void dispose() {
    _senha.dispose();
    super.dispose();
  }

  void _gerar() {
    // Fácil de ditar: 5 letras + 3 números, sem letras/números parecidos.
    const letras = 'abcdefghjkmnpqrstuvwxyz';
    const numeros = '23456789';
    final r = Random.secure();
    final b = StringBuffer();
    for (var i = 0; i < 5; i++) {
      b.write(letras[r.nextInt(letras.length)]);
    }
    for (var i = 0; i < 3; i++) {
      b.write(numeros[r.nextInt(numeros.length)]);
    }
    setState(() {
      _senha.text = b.toString();
      _erro = null;
    });
  }

  void _confirmar() {
    final s = _senha.text.trim();
    if (s.length < 6) {
      setState(() => _erro = 'A senha precisa ter pelo menos 6 caracteres');
      return;
    }
    Get.back(result: s);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.lightMocha10,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: AppText(
        text: 'Nova senha para ${widget.nome}',
        fontSize: 18,
        fontWeight: AppFontsWeight.bold,
        color: AppColors.darkMocha240,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ConfigCampo(
            rotulo: 'Nova senha',
            controller: _senha,
            senha: true,
            dica: 'Mínimo de 6 caracteres',
          ),
          Row(
            children: [
              Expanded(
                child: AppText(
                  text: 'Ou gere uma automática',
                  fontSize: 12,
                  color: AppColors.darkMocha150,
                ),
              ),
              TextButton(
                onPressed: _gerar,
                child: const Text(
                  'Gerar',
                  style: TextStyle(
                    color: AppColors.darkMocha420,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (_erro != null)
            AppText(text: _erro!, fontSize: 12, color: Colors.red.shade700),
          AppText(
            text:
                'A senha vale na hora. Depois você pode copiar ou mandar no WhatsApp.',
            fontSize: 12,
            color: AppColors.darkMocha150,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: const Text(
            'Cancelar',
            style: TextStyle(color: AppColors.darkMocha150),
          ),
        ),
        TextButton(
          onPressed: _confirmar,
          child: const Text(
            'Redefinir',
            style: TextStyle(
              color: AppColors.darkMocha420,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
