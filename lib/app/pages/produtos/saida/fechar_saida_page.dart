import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trufapp/app/core/components/app_chip.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/components/botao_primario.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/pages/produtos/saida/models/saida_models.dart';
import 'package:trufapp/app/pages/produtos/saida/resumo_saida_page.dart';
import 'package:trufapp/app/pages/produtos/saida/widgets/tabela_saida.dart';
import 'package:trufapp/app/pages/produtos/saida/widgets/linha_produto_quantidade.dart';
import 'package:trufapp/app/services/estoque_service.dart';
import 'package:trufapp/app/services/saida_service.dart';
import 'package:trufapp/app/utils/data_hora.dart';
import 'package:trufapp/app/utils/moeda.dart';

/// Telas E e F · Fechar saída, em duas etapas na mesma página:
///
/// E · Contagem
///   Trufa Maracujá   Deveria ter 2      [−] 2 [+]   Certo
///   Empada Frango    Deveria ter 2      [−] 1 [+]
///   Falta 1 · motivo: (Quebrado) (Vencido) (Consumo próprio) (Outro)
///   [ Ver acerto ]
///
/// F · Acerto
///   Produto   Levou  Vend.  Perda  Volta
///   5 vendas R$ 51,00 · Pix · Dinheiro · Cartão · A receber · Descontos/taxas
///   [ Confirmar fechamento ]
///
/// Ao confirmar, volta para o início e abre o Resumo da saída.
class FecharSaidaPage extends StatefulWidget {
  final SaidaAberta saida;
  final List<ItemSaida> itens;
  final AcertoSaida acerto;

  const FecharSaidaPage({
    super.key,
    required this.saida,
    required this.itens,
    required this.acerto,
  });

  @override
  State<FecharSaidaPage> createState() => _FecharSaidaPageState();
}

class _FecharSaidaPageState extends State<FecharSaidaPage> {
  final _service = SaidaService();

  /// Motivos de perda: os mesmos do Estabelecimento.
  static const _motivos = EstoqueService.motivosPerda;

  late final List<ItemSaida> _naMao = widget.itens.where((i) => i.naMao > 0).toList();
  late final Map<int, int> _contado = {for (final i in _naMao) i.idProduto: i.naMao};
  final Map<int, String> _motivo = {};
  final Map<int, TextEditingController> _outro = {};

  bool _noAcerto = false;
  bool _salvando = false;

  @override
  void dispose() {
    for (final c in _outro.values) {
      c.dispose();
    }
    super.dispose();
  }

  int _falta(ItemSaida i) => i.naMao - (_contado[i.idProduto] ?? 0);

  /// Motivo final (o texto, quando é "Outro").
  String? _motivoFinal(int idProduto) {
    final m = _motivo[idProduto];
    if (m == 'Outro') {
      final t = _outro[idProduto]?.text.trim() ?? '';
      return t.isEmpty ? null : t;
    }
    return m;
  }

  /// Primeiro problema da contagem (nulo se está tudo certo).
  String? get _pendencia {
    for (final i in _naMao) {
      if (_falta(i) > 0 && _motivoFinal(i.idProduto) == null) {
        return 'Informe o motivo da diferença em ${i.produto}';
      }
    }
    return null;
  }

  int get _volta => _contado.values.fold(0, (a, b) => a + b);

  Future<void> _confirmar() async {
    setState(() => _salvando = true);
    try {
      await _service.fechar(widget.saida.id, {
        for (final i in _naMao)
          i.idProduto: (
            contado: _contado[i.idProduto] ?? 0,
            motivo: _falta(i) > 0 ? _motivoFinal(i.idProduto) : null,
          ),
      });
      // Sai das telas da saída (Fechar e Na rua) e mostra o resumo.
      Get.until((rota) => rota.isFirst);
      Get.to(() => ResumoSaidaPage(saida: widget.saida));
    } on PostgrestException catch (e) {
      Get.snackbar('Não foi possível', e.message);
    } catch (e) {
      Get.snackbar('Erro', '$e');
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_noAcerto,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _noAcerto) setState(() => _noAcerto = false);
      },
      child: Scaffold(
        backgroundColor: AppColors.lightMocha10,
        appBar: AppBar(
          backgroundColor: AppColors.lightMocha10,
          elevation: 0,
          foregroundColor: AppColors.darkMocha240,
          leading: IconButton(
            onPressed: () => _noAcerto ? setState(() => _noAcerto = false) : Get.back(),
            icon: Icon(_noAcerto ? LucideIcons.arrow_left : LucideIcons.x),
          ),
          title: AppText(
            text: _noAcerto ? 'Acerto da saída' : 'Fechar saída',
            fontSize: 20,
            fontWeight: AppFontsWeight.bold,
            color: AppColors.darkMocha240,
          ),
          actions: [
            if (_noAcerto)
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: AppText(
                    text: '${DataHora.hora(widget.saida.abertaEm)} → ${DataHora.hora(DateTime.now())}',
                    fontSize: 13,
                    color: AppColors.darkMocha150,
                  ),
                ),
              ),
          ],
        ),
        body: SafeArea(child: _noAcerto ? _etapaAcerto() : _etapaContagem()),
      ),
    );
  }

  // ───────────────────────── E · contagem ─────────────────────────

  Widget _etapaContagem() {
    final pendencia = _pendencia;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            children: [
              AppText(text: 'Conte o que sobrou na mão', fontSize: 13, color: AppColors.darkMocha150),
              const SizedBox(height: 4),
              if (_naMao.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: AppText(
                    text: 'A mão está vazia. É só ver o acerto e confirmar.',
                    fontSize: 14,
                    color: AppColors.darkMocha240,
                  ),
                ),
              for (final i in _naMao) _linhaContagem(i),
            ],
          ),
        ),
        _rodape(
          aviso: pendencia,
          botao: BotaoPrimario(
            texto: 'Ver acerto',
            expandir: true,
            onPressed: pendencia == null ? () => setState(() => _noAcerto = true) : null,
          ),
        ),
      ],
    );
  }

  Widget _linhaContagem(ItemSaida i) {
    final falta = _falta(i);
    return LinhaProdutoQuantidade(
      titulo: i.produto,
      subtitulo: 'Deveria ter ${i.naMao}',
      valor: _contado[i.idProduto] ?? 0,
      maximo: i.naMao,
      onChanged: (v) => setState(() => _contado[i.idProduto] = v),
      rodape: falta == 0
          ? AppText(
              text: 'Certo',
              fontSize: 12,
              fontWeight: AppFontsWeight.bold,
              color: Colors.green.shade700,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                AppText(
                  text: 'Falta $falta · motivo:',
                  fontSize: 12,
                  fontWeight: AppFontsWeight.bold,
                  color: Colors.red.shade700,
                ),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final m in _motivos)
                      AppChip(
                        texto: m,
                        selecionado: _motivo[i.idProduto] == m,
                        onTap: () => setState(() => _motivo[i.idProduto] = m),
                      ),
                  ],
                ),
                if (_motivo[i.idProduto] == 'Outro')
                  TextField(
                    controller: _outro.putIfAbsent(i.idProduto, TextEditingController.new),
                    onChanged: (_) => setState(() {}),
                    textCapitalization: TextCapitalization.sentences,
                    cursorColor: AppColors.darkMocha410,
                    decoration: InputDecoration(
                      hintText: 'Qual motivo?',
                      isDense: true,
                      filled: true,
                      fillColor: AppColors.lightMocha10,
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: AppColors.darkMocha450),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: AppColors.darkMocha420, width: 1.5),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  // ───────────────────────── F · acerto ─────────────────────────

  Widget _etapaAcerto() {
    final a = widget.acerto;
    // Itens que passaram pela saída (inclusive os que já foram todos vendidos).
    final linhas = [
      for (final i in widget.itens)
        (
          i.produto,
          [
            '${i.levouLiquido}',
            '${i.saiu}',
            '${i.perda + (i.naMao > 0 ? _falta(i) : 0)}',
            '${_contado[i.idProduto] ?? 0}',
          ],
        ),
    ];

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            children: [
              TabelaSaida(
                colunas: const ['Levou', 'Vend.', 'Perda', 'Volta'],
                linhas: linhas,
                colunasAlerta: const {2},
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.lightMocha30,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  spacing: 6,
                  children: [
                    _valor('${a.qtdVendas} ${a.qtdVendas == 1 ? 'venda' : 'vendas'}', a.vendido, forte: true),
                    _valor('Pix', a.pix, apoio: true),
                    _valor('Dinheiro', a.dinheiro, apoio: true),
                    _valor('Cartão', a.cartao, apoio: true),
                    _valor('A receber', a.aReceber, cor: a.aReceber > 0 ? Colors.orange.shade800 : null),
                    _linhaTexto(
                      'Descontos · taxas',
                      '${Moeda.formatar(a.desconto)} · ${Moeda.formatar(a.taxas)}',
                    ),
                    if (a.qtdCanceladas > 0)
                      _linhaTexto('Canceladas', '${a.qtdCanceladas} (fora do total)'),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              AppText(
                text: '$_volta ${_volta == 1 ? 'item volta' : 'itens voltam'} para o Estabelecimento',
                fontSize: 13,
                color: AppColors.darkMocha150,
              ),
            ],
          ),
        ),
        _rodape(
          botao: BotaoPrimario(
            texto: 'Confirmar fechamento',
            expandir: true,
            carregando: _salvando,
            onPressed: _salvando ? null : _confirmar,
          ),
        ),
      ],
    );
  }

  Widget _valor(String rotulo, double v, {bool forte = false, bool apoio = false, Color? cor}) => Row(
        children: [
          Expanded(
            child: AppText(
              text: rotulo,
              fontSize: apoio ? 13 : 14,
              fontWeight: forte ? AppFontsWeight.bold : AppFontsWeight.regular,
              color: cor ?? (apoio ? AppColors.darkMocha150 : AppColors.darkMocha240),
            ),
          ),
          AppText(
            text: Moeda.formatar(v),
            fontSize: apoio ? 13 : 14,
            fontWeight: forte || cor != null ? AppFontsWeight.bold : AppFontsWeight.regular,
            color: cor ?? (apoio ? AppColors.darkMocha150 : AppColors.darkMocha240),
          ),
        ],
      );

  Widget _linhaTexto(String rotulo, String valor) => Row(
        children: [
          Expanded(child: AppText(text: rotulo, fontSize: 13, color: AppColors.darkMocha150)),
          AppText(text: valor, fontSize: 13, color: AppColors.darkMocha150),
        ],
      );

  Widget _rodape({String? aviso, required Widget botao}) => Container(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.lightMocha40)),
        ),
        child: Column(
          spacing: 8,
          children: [
            if (aviso != null) AppText(text: aviso, fontSize: 13, color: Colors.red.shade700),
            botao,
          ],
        ),
      );
}
