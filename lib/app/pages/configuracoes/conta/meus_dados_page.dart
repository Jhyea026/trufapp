import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/components/botao_primario.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/pages/configuracoes/configuracoes_service.dart';
import 'package:trufapp/app/pages/configuracoes/widgets/config_widgets.dart';
import 'package:trufapp/app/core/models/perfil_usuario.dart';
import 'package:trufapp/app/services/auth/auth_controller.dart';

/// Tela 2a · Meus dados: foto, nome, telefone e e-mail.
///
/// - Foto: escolhe da galeria; ao salvar, a antiga é apagada.
/// - E-mail: o Supabase manda um link para o novo endereço; o login só
///   muda depois de confirmar.
class MeusDadosPage extends StatefulWidget {
  const MeusDadosPage({super.key});

  @override
  State<MeusDadosPage> createState() => _MeusDadosPageState();
}

class _MeusDadosPageState extends State<MeusDadosPage> {
  final _repo = ConfiguracoesRepository();
  final _nome = TextEditingController();
  final _telefone = TextEditingController();
  final _email = TextEditingController();

  PerfilUsuario? _perfil;
  Uint8List? _fotoNova;
  String? _nomeArquivo;
  bool _removerFoto = false;
  bool _salvando = false;

  @override
  void initState() {
    super.initState();
    _perfil = AuthController.to.perfil.value;
    _nome.text = _perfil?.nome ?? '';
    _telefone.text = _perfil?.telefone ?? '';
    _email.text = _perfil?.email ?? '';
  }

  @override
  void dispose() {
    _nome.dispose();
    _telefone.dispose();
    _email.dispose();
    super.dispose();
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

  Future<void> _salvar() async {
    final p = _perfil;
    if (p == null) return;
    final nome = _nome.text.trim();
    final email = _email.text.trim().toLowerCase();
    if (nome.isEmpty) {
      Get.snackbar('Confira', 'Informe o seu nome');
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
          p.id,
          _fotoNova!,
          _nomeArquivo ?? 'foto.jpg',
        );
      }
      await _repo.salvarMeusDados(
        nome: nome,
        telefone: _telefone.text,
        fotoUrl: fotoUrl,
        removerFoto: _removerFoto,
      );
      // foto trocada ou removida: apaga a antiga
      if ((_fotoNova != null || _removerFoto) && p.fotoUrl != null) {
        await _repo.removerFoto(p.fotoUrl);
      }

      var aviso = 'Dados salvos';
      if (email != p.email.toLowerCase()) {
        await _repo.trocarMeuEmail(email);
        aviso =
            'Dados salvos. Enviamos um link para $email: o e-mail de login muda depois que você confirmar.';
      }
      await AuthController.to.carregarPerfil();
      Get.back();
      Get.snackbar('Pronto', aviso, duration: const Duration(seconds: 5));
    } on AuthException catch (e) {
      Get.snackbar('Não foi possível trocar o e-mail', e.message);
    } on PostgrestException catch (e) {
      Get.snackbar('Não foi possível salvar', e.message);
    } catch (e) {
      Get.snackbar('Erro', '$e');
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = _perfil;
    final temFotoAtual =
        !_removerFoto &&
        (_fotoNova != null || (p?.fotoUrl?.isNotEmpty ?? false));

    return ConfigScaffold(
      titulo: 'Meus dados',
      rodape: BotaoPrimario(
        texto: 'Salvar',
        expandir: true,
        carregando: _salvando,
        onPressed: _salvando ? null : _salvar,
      ),
      children: [
        const SizedBox(height: 8),
        Center(
          child: _fotoNova != null
              ? GestureDetector(
                  onTap: _escolherFoto,
                  child: CircleAvatar(
                    radius: 46,
                    backgroundImage: MemoryImage(_fotoNova!),
                  ),
                )
              : AvatarUsuario(
                  nome: _nome.text,
                  fotoUrl: _removerFoto ? null : p?.fotoUrl,
                  tamanho: 92,
                  aoTocar: _escolherFoto,
                ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 16,
          children: [
            TextButton(
              onPressed: _escolherFoto,
              child: AppText(
                text: temFotoAtual ? 'Trocar foto' : 'Adicionar foto',
                fontSize: 14,
                fontWeight: AppFontsWeight.semiBold,
                color: AppColors.darkMocha420,
              ),
            ),
            if (temFotoAtual)
              TextButton(
                onPressed: () => setState(() {
                  _fotoNova = null;
                  _removerFoto = true;
                }),
                child: AppText(
                  text: 'Remover',
                  fontSize: 14,
                  color: AppColors.darkMocha150,
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        ConfigCampo(
          rotulo: 'Nome',
          controller: _nome,
          capitalizacao: TextCapitalization.words,
          onChanged: (_) => setState(() {}),
        ),
        ConfigCampo(
          rotulo: 'Telefone',
          controller: _telefone,
          teclado: TextInputType.phone,
        ),
        ConfigCampo(
          rotulo: 'E-mail',
          controller: _email,
          teclado: TextInputType.emailAddress,
        ),
        const ConfigAviso(
          'Ao trocar o e-mail, enviamos um link de confirmação para o novo endereço. '
          'Até confirmar, o login continua com o e-mail atual.',
        ),
      ],
    );
  }
}
