import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trufapp/app/core/components/app_resumo_card.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/components/botao_primario.dart';
import 'package:trufapp/app/core/components/seletor_forma_pagamento.dart';
import 'package:trufapp/app/core/models/forma_pagamento.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/pages/cliente_detalhe/models/venda_aberta.dart';
import 'package:trufapp/app/services/clientes_service.dart';
import 'package:trufapp/app/services/vendas_service.dart';
import 'package:trufapp/app/utils/data_hora.dart';
import 'package:trufapp/app/utils/moeda.dart';

/// Resultado do "Receber tudo": o que foi recebido e com qual forma
/// (para montar o recibo do WhatsApp).
typedef RecebimentoCliente = ({List<VendaAberta> pagas, String forma});

/// Painel "Receber tudo" de um cliente:
///
///   Receber tudo
///   João Henrique · 2 vendas
///   [#37 · 13/12  R$ 10,00 | #41 · 15/12  R$ 14,00 | Valor a receber]
///   ⚠ R$ 7,00 da mão fica de fora: ligue o modo mão para receber.
///   Forma de pagamento  [Pix] [Dinheiro] [Cartão ─]
///   Você recebe / Pontos liberados
///   [ Confirmar pagamento ]
///
/// Recebe só as vendas que o usuário pode operar (o banco garante).
/// Fecha devolvendo o recebimento, ou nulo se o usuário desistir.
class ReceberTudoPainel extends StatefulWidget {
  final int idCliente;
  final String nomeCliente;
  final List<VendaAberta> abertas;

  const ReceberTudoPainel({
    super.key,
    required this.idCliente,
    required this.nomeCliente,
    required this.abertas,
  });

  static Future<RecebimentoCliente?> abrir({
    required int idCliente,
    required String nomeCliente,
    required List<VendaAberta> abertas,
  }) {
    return Get.bottomSheet<RecebimentoCliente>(
      ReceberTudoPainel(
        idCliente: idCliente,
        nomeCliente: nomeCliente,
        abertas: abertas,
      ),
      isScrollControlled: true,
      backgroundColor: AppColors.lightMocha10,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    );
  }

  @override
  State<ReceberTudoPainel> createState() => _ReceberTudoPainelState();
}

class _ReceberTudoPainelState extends State<ReceberTudoPainel> {
  final _repository = ClientesRepository();

  FormaPagamento? _forma;
  TipoCartao? _tipoCartao;
  double _taxaCredito = 0;
  double _taxaDebito = 0;
  bool _salvando = false;
  String? _erro;

  /// Só as que o usuário pode receber agora.
  List<VendaAberta> get _receber =>
      widget.abertas.where((v) => v.podeAbrir).toList();

  double get _totalMaoFora => widget.abertas
      .where((v) => !v.podeAbrir)
      .fold(0.0, (s, v) => s + v.total);

  double get _total => _receber.fold(0.0, (s, v) => s + v.total);
  int get _pontos => _receber.fold(0, (s, v) => s + v.pontosPendentes);

  String? get _metodo => metodoBancoDe(_forma, _tipoCartao);

  double get _taxaPercentual => switch (_metodo) {
    'credito' => _taxaCredito,
    'debito' => _taxaDebito,
    _ => 0,
  };

  /// Estimativa: a taxa de verdade é calculada pelo banco, venda a venda.
  double get _taxaValor => _receber.fold(
    0.0,
    (s, v) => s + (v.total * _taxaPercentual / 100 * 100).round() / 100,
  );

  String get _formaTexto => switch (_metodo) {
    'credito' => 'Cartão de crédito',
    'debito' => 'Cartão de débito',
    _ => _forma?.titulo ?? '',
  };

  @override
  void initState() {
    super.initState();
    _carregarTaxas();
  }

  /// Taxas do cartão, só para a estimativa (o banco calcula o oficial).
  Future<void> _carregarTaxas() async {
    try {
      final t = await VendasRepository().buscarTaxas();
      if (!mounted) return;
      setState(() {
        _taxaCredito = t.credito;
        _taxaDebito = t.debito;
      });
    } catch (_) {}
  }

  Future<void> _confirmar() async {
    final metodo = _metodo;
    if (metodo == null || _salvando) return;
    setState(() {
      _salvando = true;
      _erro = null;
    });
    try {
      final ids = await _repository.receberTudo(widget.idCliente, metodo);
      final pagas = widget.abertas.where((v) => ids.contains(v.id)).toList();
      Get.back(result: (pagas: pagas, forma: _formaTexto));
    } on PostgrestException catch (_) {
      setState(() => _erro = 'Não foi possível registrar o pagamento.');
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

  @override
  Widget build(BuildContext context) {
    final f = Moeda.formatar;
    final receber = _receber;
    final pct = _taxaPercentual.toStringAsFixed(2).replaceAll('.', ',');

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
                  text: 'Receber tudo',
                  fontSize: 20,
                  fontWeight: AppFontsWeight.bold,
                  color: AppColors.darkMocha240,
                ),
                AppText(
                  text:
                      '${widget.nomeCliente} · '
                      '${receber.length == 1 ? '1 venda' : '${receber.length} vendas'}',
                  fontSize: 14,
                  color: AppColors.darkMocha150,
                ),
              ],
            ),
            AppResumoCard(
              secoes: [
                [
                  for (final v in receber)
                    ResumoLinha(
                      '#${v.numeroExibir} · ${DataHora.diaMes(v.criadoEm)}',
                      f(v.total),
                    ),
                ],
                [ResumoLinha('Valor a receber', f(_total), destaque: true)],
              ],
            ),
            if (_totalMaoFora > 0)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFDEBD8),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: AppText(
                  text:
                      '${f(_totalMaoFora)} da mão fica de fora: '
                      'ligue o modo mão para receber.',
                  fontSize: 13,
                  color: const Color(0xFF9A4A05),
                ),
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
              onSelecionarForma: (forma) => setState(() {
                _forma = forma;
                if (forma != FormaPagamento.cartao) _tipoCartao = null;
                _erro = null;
              }),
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
                      f(_total - _taxaValor),
                      corValor: const Color(0xFF218C4D),
                    ),
                    if (_pontos > 0)
                      ResumoLinha('Pontos liberados', '+$_pontos pts'),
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
              onPressed: _metodo == null || receber.isEmpty ? null : _confirmar,
            ),
          ],
        ),
      ),
    );
  }
}
