import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trufapp/app/core/components/app_chip.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/components/custom_text_field.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/pages/cliente_detalhe/models/brinde_retirado.dart';
import 'package:trufapp/app/pages/vendas/models/venda_resumo.dart';
import 'package:trufapp/app/pages/vendas/paineis/cancelar_venda_dialogo.dart'
    show MotivoCancelamento;
import 'package:trufapp/app/services/clientes_service.dart';
import 'package:trufapp/app/services/conferir_senha_cancelar_venda.dart';

/// Janela "Cancelar brinde?", no mesmo jeito da de cancelar venda:
///
///   Cancelar brinde?
///   1x Controle Pet · 02/12
///   O que vai acontecer
///   • 1x Controle Pet volta para o Estabelecimento
///   • Voltam 10 pontos para o cliente
///   Motivo  (Erro no lançamento) (Cliente desistiu) (Outro)
///   Sua senha  [ •••••••• ]
///   [ Cancelar brinde ]  (vermelho)
///        Voltar
///
/// Fecha devolvendo true se o brinde foi cancelado.
class CancelarBrindeDialogo extends StatefulWidget {
  final BrindeRetirado brinde;

  const CancelarBrindeDialogo({super.key, required this.brinde});

  static Future<bool> abrir(BrindeRetirado brinde) async {
    final r = await Get.dialog<bool>(
      CancelarBrindeDialogo(brinde: brinde),
      barrierDismissible: false,
    );
    return r ?? false;
  }

  @override
  State<CancelarBrindeDialogo> createState() => _CancelarBrindeDialogoState();
}

class _CancelarBrindeDialogoState extends State<CancelarBrindeDialogo> {
  static const _vermelho = Color(0xFFB3261E);

  final _repository = ClientesRepository();
  final _outroController = TextEditingController();
  final _senhaController = TextEditingController();

  MotivoCancelamento? _motivo;
  bool _salvando = false;
  String? _erro;

  BrindeRetirado get _b => widget.brinde;

  @override
  void dispose() {
    _outroController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  String? get _textoMotivo => switch (_motivo) {
    null => null,
    MotivoCancelamento.outro =>
      _outroController.text.trim().isEmpty
          ? null
          : _outroController.text.trim(),
    MotivoCancelamento m => m.texto,
  };

  bool get _podeConfirmar =>
      _textoMotivo != null && _senhaController.text.isNotEmpty && !_salvando;

  Future<void> _confirmar() async {
    final motivo = _textoMotivo;
    if (motivo == null || !_podeConfirmar) return;
    setState(() {
      _salvando = true;
      _erro = null;
    });
    try {
      final senha = await ConferirSenha.conferir(_senhaController.text);
      if (senha != ResultadoSenha.correta) {
        setState(() {
          _erro = senha == ResultadoSenha.incorreta
              ? 'Senha incorreta.'
              : 'Não foi possível conferir a senha. Confira a internet.';
          _senhaController.clear();
        });
        return;
      }
      await _repository.cancelarBrinde(_b.id, motivo);
      Get.back(result: true);
    } on PostgrestException catch (e) {
      setState(
        () => _erro = e.message.contains('permissão')
            ? 'Este brinde saiu da mão. Ligue o modo mão para cancelar.'
            : e.message.contains('já cancelado')
            ? 'Este brinde já foi cancelado.'
            : 'Não foi possível cancelar o brinde.',
      );
    } catch (_) {
      setState(() => _erro = 'Não foi possível cancelar. Confira a internet.');
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final local = _b.local == LocalVenda.mao ? 'a mão' : 'o Estabelecimento';

    return Dialog(
      backgroundColor: AppColors.lightMocha10,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            const AppText(
              text: 'Cancelar brinde?',
              fontSize: 19,
              fontWeight: AppFontsWeight.bold,
              color: AppColors.darkMocha240,
            ),
            AppText(
              text: _b.itens,
              fontSize: 14,
              color: AppColors.darkMocha150,
            ),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.lightMocha30,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.darkMocha450),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  const AppText(
                    text: 'O que vai acontecer',
                    fontSize: 14,
                    fontWeight: AppFontsWeight.semiBold,
                    color: AppColors.darkMocha240,
                  ),
                  _linha(LucideIcons.package, 'Os brindes voltam para $local'),
                  _linha(
                    LucideIcons.star,
                    'Voltam ${_b.pontos} pontos para o cliente',
                  ),
                ],
              ),
            ),
            const AppText(
              text: 'Motivo',
              fontSize: 15,
              fontWeight: AppFontsWeight.semiBold,
              color: AppColors.darkMocha240,
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final m in MotivoCancelamento.values)
                  AppChip(
                    texto: m.texto,
                    selecionado: _motivo == m,
                    onTap: _salvando ? null : () => setState(() => _motivo = m),
                  ),
              ],
            ),
            if (_motivo == MotivoCancelamento.outro)
              _campo(
                controller: _outroController,
                hint: 'Descreva o motivo',
                autofocus: true,
              ),
            const AppText(
              text: 'Sua senha',
              fontSize: 15,
              fontWeight: AppFontsWeight.semiBold,
              color: AppColors.darkMocha240,
            ),
            _campo(
              controller: _senhaController,
              hint: 'Digite sua senha para confirmar',
              senha: true,
            ),
            if (_erro != null)
              AppText(text: _erro!, fontSize: 14, color: _vermelho),
            SizedBox(
              height: 52,
              child: Material(
                color: _podeConfirmar || _salvando
                    ? _vermelho
                    : AppColors.darkMocha140,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  onTap: _podeConfirmar ? _confirmar : null,
                  borderRadius: BorderRadius.circular(14),
                  child: Center(
                    child: _salvando
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: AppColors.lightMocha10,
                            ),
                          )
                        : const AppText(
                            text: 'Cancelar brinde',
                            fontSize: 17,
                            fontWeight: AppFontsWeight.semiBold,
                            color: AppColors.lightMocha10,
                          ),
                  ),
                ),
              ),
            ),
            TextButton(
              onPressed: _salvando ? null : () => Get.back(result: false),
              child: const AppText(
                text: 'Voltar',
                fontSize: 15,
                fontWeight: AppFontsWeight.semiBold,
                color: AppColors.darkMocha420,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _linha(IconData icone, String texto) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 8,
    children: [
      Icon(icone, size: 16, color: AppColors.darkMocha420),
      Expanded(
        child: AppText(
          text: texto,
          fontSize: 13,
          color: AppColors.darkMocha240,
        ),
      ),
    ],
  );

  Widget _campo({
    required TextEditingController controller,
    required String hint,
    bool senha = false,
    bool autofocus = false,
  }) {
    return CustomTextField(
      hintText: hint,
      controller: controller,
      onChanged: () => setState(() => _erro = null),
      obscure: senha,
      autofocus: autofocus,
      height: 48,
      fillColor: Colors.white,
      fontSize: 15,
      fontWeight: AppFontsWeight.regular,
      borderRadius: BorderRadius.circular(12),
      borderColor: AppColors.darkMocha450,
      focusBorderColor: AppColors.darkMocha420,
      textColor: AppColors.darkMocha240,
      colorHint: AppColors.darkMocha150,
      cursorColor: AppColors.darkMocha420,
    );
  }
}
