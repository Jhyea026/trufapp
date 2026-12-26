import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/components/botao_primario.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/pages/configuracoes/configuracoes_service.dart';
import 'package:trufapp/app/pages/configuracoes/widgets/config_widgets.dart';
import 'package:trufapp/app/utils/whatsapp.dart';

/// Novo usuário (só admin): a conta já nasce aprovada.
///   Nome · Usuário (para entrar) · E-mail · Telefone · Senha [Gerar]
///   PERMISSÕES: Pode vender na rua · Administrador
///   [Criar usuário] → tela de sucesso com o acesso (WhatsApp / Copiar)
///
/// Devolve true se criou.
class NovoUsuarioPage extends StatefulWidget {
  const NovoUsuarioPage({super.key});

  @override
  State<NovoUsuarioPage> createState() => _NovoUsuarioPageState();
}

class _NovoUsuarioPageState extends State<NovoUsuarioPage> {
  final _repo = ConfiguracoesRepository();
  final _nome = TextEditingController();
  final _usuario = TextEditingController();
  final _email = TextEditingController();
  final _telefone = TextEditingController();
  final _senha = TextEditingController();
  bool _vendeRua = false;
  bool _admin = false;
  bool _salvando = false;
  String? _erro;

  @override
  void dispose() {
    _nome.dispose();
    _usuario.dispose();
    _email.dispose();
    _telefone.dispose();
    _senha.dispose();
    super.dispose();
  }

  /// "Maria Souza" → sugere "maria" no usuário, se ainda estiver vazio.
  void _sugerirUsuario(String nome) {
    if (_usuario.text.isNotEmpty) return;
    final primeiro = nome.trim().split(RegExp(r'\s+')).first.toLowerCase();
    _usuario.text = _semAcento(
      primeiro,
    ).replaceAll(RegExp(r'[^a-z0-9._-]'), '');
  }

  static String _semAcento(String t) {
    const de = 'áàâãäéèêëíìîïóòôõöúùûüç';
    const para = 'aaaaaeeeeiiiiooooouuuuc';
    final b = StringBuffer();
    for (final ch in t.split('')) {
      final i = de.indexOf(ch);
      b.write(i >= 0 ? para[i] : ch);
    }
    return b.toString();
  }

  void _gerarSenha() {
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
    setState(() => _senha.text = b.toString());
  }

  String? _validar() {
    if (_nome.text.trim().isEmpty) return 'Informe o nome';
    if (!RegExp(
      r'^[a-z0-9._-]{3,30}$',
    ).hasMatch(_usuario.text.trim().toLowerCase())) {
      return 'Usuário: de 3 a 30 letras minúsculas, números, ponto, traço ou _';
    }
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(_email.text.trim()))
      return 'E-mail inválido';
    if (_senha.text.trim().length < 6)
      return 'A senha precisa ter pelo menos 6 caracteres';
    return null;
  }

  Future<void> _criar() async {
    final erro = _validar();
    setState(() => _erro = erro);
    if (erro != null) return;

    setState(() => _salvando = true);
    try {
      await _repo.criarUsuario(
        nome: _nome.text,
        usuario: _usuario.text,
        email: _email.text,
        telefone: _telefone.text,
        senha: _senha.text.trim(),
        vendeRua: _vendeRua,
        admin: _admin,
      );
      await Get.off(
        () => _UsuarioCriadoPage(
          nome: _nome.text.trim(),
          usuario: _usuario.text.trim().toLowerCase(),
          senha: _senha.text.trim(),
          telefone: _telefone.text.trim(),
        ),
      );
    } catch (e) {
      setState(() => _erro = '$e'.replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ConfigScaffold(
      titulo: 'Novo usuário',
      rodape: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          if (_erro != null)
            AppText(text: _erro!, fontSize: 13, color: Colors.red.shade700),
          BotaoPrimario(
            texto: 'Criar usuário',
            expandir: true,
            carregando: _salvando,
            onPressed: _salvando ? null : _criar,
          ),
        ],
      ),
      children: [
        const SizedBox(height: 8),
        ConfigCampo(
          rotulo: 'Nome',
          controller: _nome,
          capitalizacao: TextCapitalization.words,
          onChanged: _sugerirUsuario,
        ),
        ConfigCampo(
          rotulo: 'Usuário (para entrar)',
          controller: _usuario,
          dica: 'maria',
          formatadores: [
            FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9._-]')),
            _Minusculas(),
          ],
        ),
        ConfigCampo(
          rotulo: 'E-mail',
          controller: _email,
          teclado: TextInputType.emailAddress,
        ),
        ConfigCampo(
          rotulo: 'Telefone',
          controller: _telefone,
          teclado: TextInputType.phone,
        ),
        ConfigCampo(
          rotulo: 'Senha',
          controller: _senha,
          senha: true,
          dica: 'Mínimo de 6 caracteres',
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: _gerarSenha,
            child: const Text(
              'Gerar senha',
              style: TextStyle(
                color: AppColors.darkMocha420,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const ConfigSecao('Permissões'),
        ConfigCartao(
          children: [
            ConfigChave(
              texto: 'Pode vender na rua',
              valor: _vendeRua,
              onChanged: (v) => setState(() => _vendeRua = v),
            ),
            ConfigChave(
              texto: 'Administrador',
              apoio: 'Vê tudo e mexe nas configurações',
              valor: _admin,
              onChanged: (v) => setState(() => _admin = v),
            ),
          ],
        ),
      ],
    );
  }
}

class _Minusculas extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue antes,
    TextEditingValue depois,
  ) => depois.copyWith(text: depois.text.toLowerCase());
}

/// Depois de criar: mostra o acesso para mandar à pessoa.
class _UsuarioCriadoPage extends StatelessWidget {
  final String nome;
  final String usuario;
  final String senha;
  final String telefone;

  const _UsuarioCriadoPage({
    required this.nome,
    required this.usuario,
    required this.senha,
    required this.telefone,
  });

  String get _mensagem =>
      'Olá, $nome! Seu acesso ao TrufApp:\n'
      'Usuário: $usuario\nSenha: $senha';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightMocha10,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  Center(
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.check_rounded,
                        size: 34,
                        color: Colors.green.shade700,
                      ),
                    ),
                  ),
                  Center(
                    child: AppText(
                      text: '$nome já pode entrar',
                      fontSize: 20,
                      fontWeight: AppFontsWeight.bold,
                      color: AppColors.darkMocha240,
                    ),
                  ),
                  ConfigCartao(
                    padding: const EdgeInsets.all(14),
                    children: [
                      Column(
                        spacing: 8,
                        children: [
                          _linha('Usuário', usuario),
                          _linha('Senha', senha),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (telefone.isNotEmpty)
                    BotaoPrimario(
                      texto: 'Enviar no WhatsApp',
                      expandir: true,
                      onPressed: () =>
                          WhatsApp.abrir(telefone: telefone, texto: _mensagem),
                    ),
                  OutlinedButton(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: _mensagem));
                      Get.snackbar('Copiado', 'Acesso copiado');
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.darkMocha420,
                      side: const BorderSide(color: AppColors.darkMocha420),
                      minimumSize: const Size.fromHeight(46),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Copiar acesso',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Get.back(result: true),
                    child: const Text(
                      'Concluir',
                      style: TextStyle(color: AppColors.darkMocha150),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _linha(String a, String b) => Row(
    children: [
      Expanded(
        child: AppText(text: a, fontSize: 14, color: AppColors.darkMocha150),
      ),
      AppText(
        text: b,
        fontSize: 16,
        fontWeight: AppFontsWeight.bold,
        color: AppColors.darkMocha240,
      ),
    ],
  );
}
