import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trufapp/app/core/components/app_resumo_card.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/components/botao_primario.dart';
import 'package:trufapp/app/core/components/botao_secundario.dart';
import 'package:trufapp/app/core/components/seletor_forma_pagamento.dart';
import 'package:trufapp/app/core/models/forma_pagamento.dart';
import 'package:trufapp/app/pages/vendas_detalhes/models/venda_detalhe.dart';
import 'package:trufapp/app/services/settings/configuracao_cliente.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/pages/nova_venda/comprovante_whatsapp.dart';
import 'package:trufapp/app/pages/vendas/models/venda_resumo.dart';
import 'package:trufapp/app/services/vendas_service.dart';
import 'package:trufapp/app/utils/moeda.dart';
import 'package:trufapp/app/utils/whatsapp.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

/// Painel "Receber pagamento" de um fiado:
///
///   Receber pagamento
///   Venda #37 · João Henrique
///   ┌ Valor a receber      R$ 14,00 ┐
///   Forma de pagamento
///   [Pix] [Dinheiro]
///   [Cartão ─────────]  (Crédito) (Débito)
///   ┌ Taxa do cartão (x%)   - R$ … ┐
///   │ Você recebe            R$ …   │
///   │ Pontos liberados       +3 pts │
///   [ Confirmar pagamento ]
///
/// Fecha devolvendo true se o pagamento foi gravado:
///   final pagou = await MarcarPagoPainel.abrir(venda);
class MarcarPagoPainel extends StatefulWidget {
  final VendaResumo venda;

  const MarcarPagoPainel({super.key, required this.venda});

  static Future<bool> abrir(VendaResumo venda) async {
    final pagou = await Get.bottomSheet<bool>(
      MarcarPagoPainel(venda: venda),
      isScrollControlled: true,
      backgroundColor: AppColors.lightMocha10,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    );
    return pagou ?? false;
  }

  /// Depois de receber: pergunta se quer enviar o comprovante (já como
  /// pago). O WhatsApp abre direto no toque do botão, com os dados já
  /// carregados, para o Safari não bloquear.
  static Future<void> oferecerComprovante(VendaDetalhe detalhe) {
    return Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.lightMocha10,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const AppText(
          text: 'Pagamento registrado',
          fontSize: 19,
          fontWeight: AppFontsWeight.bold,
          color: AppColors.darkMocha240,
        ),
        content: AppText(
          text:
              'Quer enviar o comprovante da venda #${detalhe.venda.numeroExibir} '
              'para ${detalhe.venda.cliente ?? 'o cliente'}?',
          fontSize: 15,
          color: AppColors.darkMocha150,
        ),
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        actions: [
          Column(
            spacing: 6,
            children: [
              BotaoSecundario(
                texto: 'Enviar comprovante',
                icone: LucideIcons.message_circle,
                expandir: true,
                onPressed: () {
                  Get.back();
                  WhatsApp.abrir(
                    telefone: detalhe.venda.clienteTelefone,
                    texto: ComprovanteWhatsApp.texto(detalhe.paraComprovante()),
                  );
                },
              ),
              TextButton(
                onPressed: () => Get.back(),
                child: const AppText(
                  text: 'Agora não',
                  fontSize: 15,
                  fontWeight: AppFontsWeight.semiBold,
                  color: AppColors.darkMocha420,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  State<MarcarPagoPainel> createState() => _MarcarPagoPainelState();
}

class _MarcarPagoPainelState extends State<MarcarPagoPainel> {
  final _repository = VendasRepository();

  FormaPagamento? _forma;
  TipoCartao? _tipoCartao;
  double _taxaCredito = 0;
  double _taxaDebito = 0;
  bool _salvando = false;
  String? _erro;

  VendaResumo get _venda => widget.venda;

  @override
  void initState() {
    super.initState();
    _carregarTaxas();
  }

  Future<void> _carregarTaxas() async {
    try {
      final taxas = await _repository.buscarTaxas();
      if (!mounted) return;
      setState(() {
        _taxaCredito = taxas.credito;
        _taxaDebito = taxas.debito;
      });
    } catch (_) {
      // Sem as taxas, a estimativa fica sem desconto; o banco calcula
      // o valor certo ao gravar.
    }
  }

  String? get _metodo => metodoBancoDe(_forma, _tipoCartao);

  double get _taxaPercentual => switch (_metodo) {
    'credito' => _taxaCredito,
    'debito' => _taxaDebito,
    _ => 0,
  };

  double get _taxaValor =>
      (_venda.total * _taxaPercentual / 100 * 100).round() / 100;

  void _selecionarForma(FormaPagamento forma) => setState(() {
    _forma = forma;
    if (forma != FormaPagamento.cartao) _tipoCartao = null;
    _erro = null;
  });

  Future<void> _confirmar() async {
    final metodo = _metodo;
    if (metodo == null || _salvando) return;
    setState(() {
      _salvando = true;
      _erro = null;
    });
    try {
      await _repository.marcarComoPago(_venda.id, metodo);
      Get.back(result: true);
    } on PostgrestException catch (e) {
      setState(() => _erro = _mensagemErro(e.message));
    } catch (_) {
      setState(
        () => _erro =
            'Não foi possível registrar o pagamento. '
            'Confira a internet e tente de novo.',
      );
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  /// Traduz as mensagens do banco para o usuário.
  String _mensagemErro(String mensagem) {
    if (mensagem.contains('permissão')) {
      return 'Esta venda saiu da mão. Ligue o modo mão para receber.';
    }
    if (mensagem.contains('já está paga')) return 'Esta venda já está paga.';
    if (mensagem.contains('cancelada')) return 'Esta venda foi cancelada.';
    return 'Não foi possível registrar o pagamento.';
  }

  @override
  Widget build(BuildContext context) {
    final f = Moeda.formatar;
    final pct = _taxaPercentual.toStringAsFixed(2).replaceAll('.', ',');
    final pontos = _venda.cliente != null ? _venda.pontosPendentes : 0;
    final ap = ConfiguracaoCliente.to.textoUnidade(_venda.clienteUnidade);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.darkMocha140,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                const AppText(
                  text: 'Receber pagamento',
                  fontSize: 20,
                  fontWeight: AppFontsWeight.bold,
                  color: AppColors.darkMocha240,
                ),
                AppText(
                  text: [
                    'Venda #${_venda.numeroExibir}',
                    _venda.titulo,
                    if (ap != null) ap,
                  ].join(' · '),
                  fontSize: 14,
                  color: AppColors.darkMocha150,
                ),
              ],
            ),
            AppResumoCard(
              secoes: [
                [
                  ResumoLinha(
                    'Valor a receber',
                    f(_venda.total),
                    destaque: true,
                  ),
                ],
              ],
            ),
            const AppText(
              text: 'Forma de pagamento',
              fontSize: 17,
              fontWeight: AppFontsWeight.bold,
              color: AppColors.darkMocha240,
            ),
            SeletorFormaPagamento(
              selecionada: _forma,
              tipoCartao: _tipoCartao,
              onSelecionarForma: _selecionarForma,
              onSelecionarTipoCartao: (tipo) =>
                  setState(() => _tipoCartao = tipo),
              mostrarPendente: false,
            ),
            if (_metodo != null)
              AppResumoCard(
                secoes: [
                  [
                    if (_taxaPercentual > 0)
                      ResumoLinha(
                        'Taxa do cartão ($pct%)',
                        '- ${f(_taxaValor)}',
                        corValor: AppColors.secondary500,
                      ),
                    ResumoLinha(
                      'Você recebe',
                      f(_venda.total - _taxaValor),
                      corValor: const Color(0xFF218C4D),
                    ),
                    if (pontos > 0)
                      ResumoLinha('Pontos liberados', '+$pontos pts'),
                  ],
                ],
              ),
            if (_erro != null)
              AppText(
                text: _erro!,
                fontSize: 14,
                color: const Color(0xFFB3261E),
              ),
            BotaoPrimario(
              texto: 'Confirmar pagamento',
              expandir: true,
              carregando: _salvando,
              onPressed: _metodo == null ? null : _confirmar,
            ),
          ],
        ),
      ),
    );
  }
}
