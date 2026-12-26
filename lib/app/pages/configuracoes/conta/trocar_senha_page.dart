import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/components/botao_primario.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/pages/configuracoes/configuracoes_service.dart';
import 'package:trufapp/app/pages/configuracoes/widgets/config_widgets.dart';
import 'package:trufapp/app/services/conferir_senha_cancelar_venda.dart';

/// Tela 2b · Trocar senha: confere a senha atual e grava a nova.
class TrocarSenhaPage extends StatefulWidget {
  const TrocarSenhaPage({super.key});

  @override
  State<TrocarSenhaPage> createState() => _TrocarSenhaPageState();
}

class _TrocarSenhaPageState extends State<TrocarSenhaPage> {
  final _repo = ConfiguracoesRepository();
  final _atual = TextEditingController();
  final _nova = TextEditingController();
  final _repetir = TextEditingController();
  bool _salvando = false;
  String? _erro;

  @override
  void dispose() {
    _atual.dispose();
    _nova.dispose();
    _repetir.dispose();
    super.dispose();
  }

  Future<void> _trocar() async {
    setState(() => _erro = null);
    if (_nova.text.length < 6) {
      setState(
        () => _erro = 'A nova senha precisa ter pelo menos 6 caracteres',
      );
      return;
    }
    if (_nova.text != _repetir.text) {
      setState(() => _erro = 'As duas senhas novas não são iguais');
      return;
    }

    setState(() => _salvando = true);
    try {
      final r = await ConferirSenha.conferir(_atual.text);
      if (r == ResultadoSenha.incorreta) {
        setState(() => _erro = 'A senha atual está errada');
        return;
      }
      if (r == ResultadoSenha.semConexao) {
        setState(() => _erro = 'Sem conexão. Tente de novo.');
        return;
      }
      await _repo.trocarMinhaSenha(_nova.text);
      Get.back();
      Get.snackbar('Pronto', 'Senha trocada');
    } on AuthException catch (e) {
      setState(() => _erro = e.message);
    } catch (e) {
      setState(() => _erro = '$e');
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ConfigScaffold(
      titulo: 'Trocar senha',
      rodape: BotaoPrimario(
        texto: 'Trocar senha',
        expandir: true,
        carregando: _salvando,
        onPressed: _salvando ? null : _trocar,
      ),
      children: [
        const SizedBox(height: 8),
        ConfigCampo(rotulo: 'Senha atual', controller: _atual, senha: true),
        ConfigCampo(
          rotulo: 'Nova senha',
          controller: _nova,
          senha: true,
          dica: 'Mínimo de 6 caracteres',
        ),
        ConfigCampo(
          rotulo: 'Repetir nova senha',
          controller: _repetir,
          senha: true,
        ),
        if (_erro != null)
          AppText(text: _erro!, fontSize: 13, color: Colors.red.shade700),
        const SizedBox(height: 4),
        AppText(
          text: 'Esqueceu a senha atual? Peça ao administrador para redefinir.',
          fontSize: 12,
          color: AppColors.darkMocha150,
        ),
      ],
    );
  }
}
