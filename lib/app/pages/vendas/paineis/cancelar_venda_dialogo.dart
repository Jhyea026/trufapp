import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trufapp/app/core/components/app_chip.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/components/custom_text_field.dart';
import 'package:trufapp/app/pages/vendas_detalhes/models/venda_detalhe.dart';
import 'package:trufapp/app/services/conferir_senha_cancelar_venda.dart';
import 'package:trufapp/app/services/settings/configuracao_cliente.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/pages/vendas/models/venda_resumo.dart';
import 'package:trufapp/app/services/vendas_service.dart';
import 'package:trufapp/app/utils/moeda.dart';

/// Motivos prontos do cancelamento.
enum MotivoCancelamento {
  erro('Erro no lançamento'),
  desistiu('Cliente desistiu'),
  outro('Outro');

  final String texto;
  const MotivoCancelamento(this.texto);
}

/// Janela "Cancelar venda #37":
///
///   O que vai acontecer
///   • 2x Trufa de Maracujá voltam para o Estabelecimento
///   • Saem 3 pontos do cliente
///   • A venda sai do Recebido (devolva o dinheiro por fora)
///   Motivo
///   (Erro no lançamento) (Cliente desistiu) (Outro)
///   [ Descreva o motivo ]            ← só com "Outro"
///   Sua senha
///   [ •••••••• ]
///   [ Cancelar venda ]  (vermelho)
///        Voltar
///
/// Fecha devolvendo true se a venda foi cancelada:
///   final cancelou = await CancelarVendaDialogo.abrir(detalhe);
class CancelarVendaDialogo extends StatefulWidget {
  final VendaDetalhe detalhe;

  const CancelarVendaDialogo({super.key, required this.detalhe});

  static Future<bool> abrir(VendaDetalhe detalhe) async {
    final cancelou = await Get.dialog<bool>(
      CancelarVendaDialogo(detalhe: detalhe),
      barrierDismissible: false,
    );
    return cancelou ?? false;
  }

  @override
  State<CancelarVendaDialogo> createState() => _CancelarVendaDialogoState();
}

class _CancelarVendaDialogoState extends State<CancelarVendaDialogo> {
  static const _vermelho = Color(0xFFB3261E);

  final _repository = VendasRepository();
  final _outroController = TextEditingController();
  final _senhaController = TextEditingController();

  MotivoCancelamento? _motivo;
  bool _salvando = false;
  String? _erro;

  VendaDetalhe get _d => widget.detalhe;

  @override
  void dispose() {
    _outroController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  /// Texto gravado no banco. Nulo enquanto o motivo não está completo.
  String? get _textoMotivo => switch (_motivo) {
    null => null,
    MotivoCancelamento.outro =>
      _outroController.text.trim().isEmpty
          ? null
          : _outroController.text.trim(),
    MotivoCancelamento m => m.texto,
  };

  bool get _temSenha => _senhaController.text.isNotEmpty;

  Future<void> _confirmar() async {
    final motivo = _textoMotivo;
    if (motivo == null || !_temSenha || _salvando) return;
    setState(() {
      _salvando = true;
      _erro = null;
    });
    try {
      // 1º confere a senha; só cancela se estiver certa.
      final senha = await ConferirSenha.conferir(_senhaController.text);
      if (senha != ResultadoSenha.correta) {
        setState(() {
          _erro = switch (senha) {
            ResultadoSenha.incorreta => 'Senha incorreta.',
            _ => 'Não foi possível conferir a senha. Confira a internet.',
          };
          _senhaController.clear();
        });
        return;
      }

      await _repository.cancelarVenda(_d.venda.id, motivo);
      Get.back(result: true);
    } on PostgrestException catch (e) {
      setState(() => _erro = _mensagemErro(e.message));
    } catch (_) {
      setState(
        () => _erro =
            'Não foi possível cancelar a venda. '
            'Confira a internet e tente de novo.',
      );
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  String _mensagemErro(String mensagem) {
    if (mensagem.contains('permissão')) {
      return 'Esta venda saiu da mão. Ligue o modo mão para cancelar.';
    }
    if (mensagem.contains('já cancelada'))
      return 'Esta venda já foi cancelada.';
    return 'Não foi possível cancelar a venda.';
  }

  /// Linhas de "O que vai acontecer".
  List<(IconData, String)> get _consequencias {
    final v = _d.venda;
    final local = v.local == LocalVenda.mao ? 'a mão' : 'o Estabelecimento';
    final vendidos = _d.itens.where((i) => !i.resgate).toList();
    final brindes = _d.itens.where((i) => i.resgate).toList();
    final temCliente = v.cliente != null;
    final saldo = _d.saldoPontos;

    return [
      for (final item in vendidos)
        (
          LucideIcons.package,
          '${item.quantidade}x ${item.nome} volta para $local',
        ),
      for (final item in brindes)
        (
          LucideIcons.gift,
          '${item.quantidade}x ${item.nome} (brinde) volta para $local',
        ),
      if (temCliente && _d.pontosGanhos > 0)
        (saldo != null && saldo < _d.pontosGanhos)
            ? (
                LucideIcons.star,
                'Os ${_d.pontosGanhos} pontos ganhos não serão retirados: '
                    'o cliente já usou parte deles',
              )
            : (LucideIcons.star, 'Saem ${_d.pontosGanhos} pontos do cliente'),
      if (temCliente && _d.pontosGastos > 0)
        (LucideIcons.star, 'Voltam ${_d.pontosGastos} pontos usados no brinde'),
      if (temCliente && _d.pontosPendentes > 0)
        (
          LucideIcons.star,
          'Os ${_d.pontosPendentes} pontos do fiado deixam de existir',
        ),
      if (v.pago)
        (
          LucideIcons.banknote,
          'A venda sai do Recebido. Devolva os ${Moeda.formatar(v.total)} '
              'ao cliente por fora do app',
        )
      else
        (LucideIcons.clock, 'O fiado sai do A receber'),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final podeConfirmar = _textoMotivo != null && _temSenha && !_salvando;
    final ap = ConfiguracaoCliente.to.textoUnidade(_d.venda.clienteUnidade);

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
            AppText(
              text: 'Cancelar venda #${_d.venda.numeroExibir}?',
              fontSize: 19,
              fontWeight: AppFontsWeight.bold,
              color: AppColors.darkMocha240,
            ),
            AppText(
              text: [
                _d.venda.titulo,
                if (ap != null) ap,
                Moeda.formatar(_d.venda.total),
              ].join(' · '),
              fontSize: 14,
              color: AppColors.darkMocha150,
            ),

            // O que vai acontecer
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
                  for (final (icone, texto) in _consequencias)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 8,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 1),
                          child: Icon(
                            icone,
                            size: 16,
                            color: AppColors.darkMocha420,
                          ),
                        ),
                        Expanded(
                          child: AppText(
                            text: texto,
                            fontSize: 13,
                            maxLines: 3,
                            color: AppColors.darkMocha240,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),

            // Motivo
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
                    onTap: _salvando
                        ? null
                        : () => setState(() {
                            _motivo = m;
                            _erro = null;
                          }),
                  ),
              ],
            ),
            if (_motivo == MotivoCancelamento.outro)
              CustomTextField(
                hintText: 'Descreva o motivo',
                controller: _outroController,
                onChanged: () => setState(() {}),
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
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
              ),

            // Senha de quem está logado, para confirmar.
            const AppText(
              text: 'Sua senha',
              fontSize: 15,
              fontWeight: AppFontsWeight.semiBold,
              color: AppColors.darkMocha240,
            ),
            CustomTextField(
              hintText: 'Digite sua senha para confirmar',
              controller: _senhaController,
              onChanged: () => setState(() => _erro = null),
              obscure: true,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _confirmar(),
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
              prefixBuilder: (temFoco) => Icon(
                LucideIcons.lock,
                size: 18,
                color: temFoco
                    ? AppColors.darkMocha420
                    : AppColors.darkMocha150,
              ),
            ),

            if (_erro != null)
              AppText(text: _erro!, fontSize: 14, color: _vermelho),

            _BotaoVermelho(
              texto: 'Cancelar venda',
              carregando: _salvando,
              onPressed: podeConfirmar ? _confirmar : null,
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
}

/// Botão vermelho de ação destrutiva, no mesmo formato do BotaoPrimario.
class _BotaoVermelho extends StatelessWidget {
  final String texto;
  final bool carregando;
  final VoidCallback? onPressed;

  const _BotaoVermelho({
    required this.texto,
    required this.onPressed,
    this.carregando = false,
  });

  @override
  Widget build(BuildContext context) {
    final ativo = onPressed != null || carregando;
    return SizedBox(
      height: 52,
      child: Material(
        color: ativo ? const Color(0xFFB3261E) : AppColors.darkMocha140,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: carregando ? null : onPressed,
          borderRadius: BorderRadius.circular(14),
          child: Center(
            child: carregando
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppColors.lightMocha10,
                    ),
                  )
                : AppText(
                    text: texto,
                    fontSize: 17,
                    fontWeight: AppFontsWeight.semiBold,
                    color: AppColors.lightMocha10,
                  ),
          ),
        ),
      ),
    );
  }
}
