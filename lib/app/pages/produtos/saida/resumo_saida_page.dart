import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/core/components/app_estado_lista.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/components/botao_primario.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/pages/produtos/saida/models/saida_models.dart';
import 'package:trufapp/app/pages/produtos/saida/widgets/tabela_saida.dart';
import 'package:trufapp/app/services/saida_service.dart';
import 'package:trufapp/app/utils/data_hora.dart';
import 'package:trufapp/app/utils/moeda.dart';

/// Resumo da saída, depois de fechar (lido do banco, já com o fechamento):
///
///        ✓ Saída encerrada
///        14:05 → 18:30
///   [ Vendido R$ 51,00 ] [ A receber R$ 13,00 ]
///   Produto   Levou  Vendeu  Perda  Voltou
///   Pix · Dinheiro · Cartão · Descontos/taxas · Canceladas
///   [ Concluir ]
class ResumoSaidaPage extends StatefulWidget {
  final SaidaAberta saida;
  const ResumoSaidaPage({super.key, required this.saida});

  @override
  State<ResumoSaidaPage> createState() => _ResumoSaidaPageState();
}

class _ResumoSaidaPageState extends State<ResumoSaidaPage> {
  final _service = SaidaService();
  final _fim = DateTime.now();

  List<ItemSaida> _itens = [];
  AcertoSaida _acerto = const AcertoSaida();
  bool _carregando = true;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });
    try {
      final r = await Future.wait([
        _service.itens(widget.saida.id),
        _service.acerto(widget.saida.id),
      ]);
      setState(() {
        _itens = r[0] as List<ItemSaida>;
        _acerto = r[1] as AcertoSaida;
      });
    } catch (_) {
      setState(() => _erro = 'Não foi possível carregar o resumo');
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightMocha10,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(child: _corpo()),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: BotaoPrimario(
                texto: 'Concluir',
                expandir: true,
                onPressed: () => Get.back(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _corpo() {
    if (_carregando) return const AppEstadoLista.carregando();
    if (_erro != null) return AppEstadoLista.erro(mensagem: _erro!, onTentarDeNovo: _carregar);

    final a = _acerto;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
      children: [
        Center(
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check_rounded, size: 32, color: Colors.green.shade700),
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: AppText(
            text: 'Saída encerrada',
            fontSize: 22,
            fontWeight: AppFontsWeight.bold,
            color: AppColors.darkMocha240,
          ),
        ),
        const SizedBox(height: 2),
        Center(
          child: AppText(
            text: '${DataHora.rotuloDia(widget.saida.abertaEm)} · '
                '${DataHora.hora(widget.saida.abertaEm)} → ${DataHora.hora(_fim)}',
            fontSize: 13,
            color: AppColors.darkMocha150,
          ),
        ),
        const SizedBox(height: 20),
        Row(
          spacing: 8,
          children: [
            _numero('Vendido', Moeda.formatar(a.vendido),
                apoio: '${a.qtdVendas} ${a.qtdVendas == 1 ? 'venda' : 'vendas'}'),
            _numero('A receber', Moeda.formatar(a.aReceber), alerta: a.aReceber > 0),
          ],
        ),
        const SizedBox(height: 18),
        AppText(text: 'Produtos', fontSize: 13, color: AppColors.darkMocha150),
        TabelaSaida(
          colunas: const ['Levou', 'Vendeu', 'Perda', 'Voltou'],
          linhas: [
            for (final i in _itens)
              (i.produto, ['${i.levou}', '${i.saiu}', '${i.perda}', '${i.devolveu}']),
          ],
          colunasAlerta: const {2},
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.lightMocha30,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            spacing: 6,
            children: [
              _linha('Pix', Moeda.formatar(a.pix)),
              _linha('Dinheiro', Moeda.formatar(a.dinheiro)),
              _linha('Cartão', Moeda.formatar(a.cartao)),
              _linha('Descontos · taxas', '${Moeda.formatar(a.desconto)} · ${Moeda.formatar(a.taxas)}'),
              if (a.qtdCanceladas > 0) _linha('Canceladas', '${a.qtdCanceladas} (fora do total)'),
            ],
          ),
        ),
        if (a.aReceber > 0) ...[
          const SizedBox(height: 10),
          AppText(
            text: 'Os fiados desta saída continuam em Clientes para você receber.',
            fontSize: 12,
            color: AppColors.darkMocha150,
          ),
        ],
      ],
    );
  }

  Widget _numero(String rotulo, String valor, {String? apoio, bool alerta = false}) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.lightMocha30,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              AppText(text: rotulo, fontSize: 12, color: AppColors.darkMocha150),
              AppText(
                text: valor,
                fontSize: 18,
                fontWeight: AppFontsWeight.bold,
                color: alerta ? Colors.orange.shade800 : AppColors.darkMocha240,
              ),
              if (apoio != null) AppText(text: apoio, fontSize: 12, color: AppColors.darkMocha150),
            ],
          ),
        ),
      );

  Widget _linha(String rotulo, String valor) => Row(
        children: [
          Expanded(child: AppText(text: rotulo, fontSize: 13, color: AppColors.darkMocha150)),
          AppText(text: valor, fontSize: 13, color: AppColors.darkMocha240),
        ],
      );
}
