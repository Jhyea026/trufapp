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
import 'package:trufapp/app/core/components/campo_telefone.dart';
import 'package:trufapp/app/utils/paises.dart';
import 'package:trufapp/app/utils/telefone.dart';

import 'package:trufapp/app/utils/whatsapp.dart';

/// Novo usuário (só admin): a conta já nasce aprovada.
///   Nome · E-mail (é o login) · Telefone · Senha [Gerar]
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
  final _email = TextEditingController();
  final _telefone = TextEditingController();
  final _senha = TextEditingController();
  bool _vendeRua = false;
  Pais _pais = Paises.brasil;
  bool _admin = false;
  bool _salvando = false;
  String? _erro;

  @override
  void dispose() {
    _nome.dispose();
    _email.dispose();
    _telefone.dispose();
    _senha.dispose();
    super.dispose();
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
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(_email.text.trim())) return 'E-mail inválido';
    final erroTel = Telefone.erro(_pais, _telefone.text, obrigatorio: false);
    if (erroTel != null) return erroTel;
    if (_senha.text.trim().length < 6) return 'A senha precisa ter pelo menos 6 caracteres';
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
        email: _email.text,
        telefone: Telefone.apenasDigitos(_telefone.text),
        ddi: _pais.ddi,
        senha: _senha.text.trim(),
        vendeRua: _vendeRua,
        admin: _admin,
      );
      await Get.off(() => _UsuarioCriadoPage(
            nome: _nome.text.trim(),
            email: _email.text.trim().toLowerCase(),
            senha: _senha.text.trim(),
            telefone: Telefone.apenasDigitos(_telefone.text),
            ddi: _pais.ddi,
          ));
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
          if (_erro != null) AppText(text: _erro!, fontSize: 13, color: Colors.red.shade700),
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
        ),
        ConfigCampo(
          rotulo: 'E-mail (é o login)',
          controller: _email,
          teclado: TextInputType.emailAddress,
        ),
        CampoTelefone(
          controller: _telefone,
          pais: _pais,
          onPaisMudou: (p) => setState(() => _pais = p),
        ),
        ConfigCampo(rotulo: 'Senha', controller: _senha, senha: true, dica: 'Mínimo de 6 caracteres'),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: _gerarSenha,
            child: const Text('Gerar senha', style: TextStyle(color: AppColors.darkMocha420, fontWeight: FontWeight.w700)),
          ),
        ),
        const ConfigSecao('Permissões'),
        ConfigCartao(children: [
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
        ]),
      ],
    );
  }
}

/// Depois de criar: mostra o acesso para mandar à pessoa.
class _UsuarioCriadoPage extends StatelessWidget {
  final String nome;
  final String email;
  final String senha;
  final String telefone;
  final String ddi;

  const _UsuarioCriadoPage({
    required this.nome,
    required this.email,
    required this.senha,
    required this.telefone,
    required this.ddi,
  });

  String get _mensagem => 'Olá, $nome! Seu acesso ao TrufApp:\n'
      'E-mail: $email\nSenha: $senha';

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
                      decoration: BoxDecoration(color: Colors.green.shade50, shape: BoxShape.circle),
                      child: Icon(Icons.check_rounded, size: 34, color: Colors.green.shade700),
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
                      Column(spacing: 8, children: [
                        _linha('E-mail', email),
                        _linha('Senha', senha),
                      ]),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (telefone.isNotEmpty)
                    BotaoPrimario(
                      texto: 'Enviar no WhatsApp',
                      expandir: true,
                      onPressed: () => WhatsApp.abrir(telefone: telefone, ddi: ddi, texto: _mensagem),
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
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Copiar acesso', style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                  TextButton(
                    onPressed: () => Get.back(result: true),
                    child: const Text('Concluir', style: TextStyle(color: AppColors.darkMocha150)),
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
          Expanded(child: AppText(text: a, fontSize: 14, color: AppColors.darkMocha150)),
          AppText(text: b, fontSize: 16, fontWeight: AppFontsWeight.bold, color: AppColors.darkMocha240),
        ],
      );
}
