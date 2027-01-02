import 'package:flutter/material.dart';
import 'package:trufapp/app/core/components/app_estado_lista.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/models/produto_model.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/pages/produtos/models/movimento_estoque.dart';
import 'package:trufapp/app/services/estoque_service.dart';
import 'package:trufapp/app/utils/data_hora.dart';
import 'package:trufapp/app/utils/moeda.dart';

/// Extrato de estoque de um produto, do mais novo para o mais antigo,
/// de 10 em 10 ("Ver mais").
///
///   [ Estab. 12 ] [ Mão 0 ] [ Custo 2,30 ]
///   Hoje
///   Compra                                  +12
///   14:05 · R$ 2,60 cada · Ana
///   Venda #71                                −2
///   11:20 · Mão
class ProdutoExtratoPage extends StatefulWidget {
  final Produto produto;
  const ProdutoExtratoPage({super.key, required this.produto});

  @override
  State<ProdutoExtratoPage> createState() => _ProdutoExtratoPageState();
}

class _ProdutoExtratoPageState extends State<ProdutoExtratoPage> {
  final _service = EstoqueService();
  final _itens = <MovimentoEstoque>[];
  bool _carregando = true;
  bool _temMais = false;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar({bool mais = false}) async {
    setState(() {
      _carregando = true;
      _erro = null;
    });
    try {
      final novos = await _service.extrato(widget.produto.id, pular: mais ? _itens.length : 0);
      setState(() {
        if (!mais) _itens.clear();
        _itens.addAll(novos);
        _temMais = novos.length == 10;
      });
    } catch (e) {
      setState(() => _erro = 'Não foi possível carregar o extrato');
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.produto;
    return Scaffold(
      backgroundColor: AppColors.lightMocha10,
      appBar: AppBar(
        backgroundColor: AppColors.lightMocha10,
        elevation: 0,
        foregroundColor: AppColors.darkMocha150,
        title: AppText(
          text: p.nomeCompleto,
          fontSize: 17,
          fontWeight: AppFontsWeight.bold,
          color: AppColors.darkMocha150,
        ),
      ),
      // Desktop: conteúdo centralizado com no máximo 900 px.
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: Row(
              spacing: 8,
              children: [
                _numero('Estab.', '${p.estoqueCasa}'),
                _numero('Mão', '${p.estoqueRua}'),
                _numero(
                  'Custo',
                  p.custo == null ? '—' : Moeda.formatar(p.custo!, simbolo: false),
                ),
              ],
            ),
          ),
          Expanded(child: _lista()),
        ],
          ),
        ),
      ),
    );
  }

  Widget _numero(String rotulo, String valor) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.lightMocha30,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            spacing: 2,
            children: [
              AppText(text: rotulo, fontSize: 12, color: AppColors.darkMocha150),
              AppText(
                text: valor,
                fontSize: 16,
                fontWeight: AppFontsWeight.bold,
                color: AppColors.darkMocha240,
              ),
            ],
          ),
        ),
      );

  /// "Hoje", "Ontem", ou "Sexta · 20/12/2026".
  static String _rotuloDia(DateTime d) {
    final r = DataHora.rotuloDia(d);
    return (r == 'Hoje' || r == 'Ontem') ? r : '$r · ${DataHora.data(d)}';
  }

  Widget _lista() {
    if (_itens.isEmpty) {
      if (_carregando) return const AppEstadoLista.carregando();
      if (_erro != null) return AppEstadoLista.erro(mensagem: _erro!, onTentarDeNovo: _carregar);
      return const AppEstadoLista.vazio(mensagem: 'Nenhum movimento ainda');
    }
    final linhas = <Widget>[];
    String? diaAtual;
    for (final m in _itens) {
      final dia = _rotuloDia(m.criadoEm);
      if (dia != diaAtual) {
        diaAtual = dia;
        linhas.add(Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 2),
          child: AppText(
            text: dia,
            fontSize: 12,
            fontWeight: AppFontsWeight.semiBold,
            color: AppColors.darkMocha150,
          ),
        ));
      }
      linhas.add(_linha(m));
    }

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      children: [
        ...linhas,
        if (_temMais)
          TextButton(
            onPressed: _carregando ? null : () => _carregar(mais: true),
            child: AppText(
              text: _carregando ? 'Carregando...' : 'Ver mais',
              fontSize: 14,
              fontWeight: AppFontsWeight.semiBold,
              color: AppColors.darkMocha420,
            ),
          ),
      ],
    );
  }

  Widget _linha(MovimentoEstoque m) {
    final detalhes = [
      DataHora.hora(m.criadoEm),
      if (m.daMao) 'Mão',
      if (m.custoUnitario != null) '${Moeda.formatar(m.custoUnitario!)} cada',
      if (m.observacao != null && m.observacao!.isNotEmpty) m.observacao!,
      if (m.usuario != null) m.usuario!,
    ].join(' · ');
    final positivo = m.delta > 0;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.lightMocha40)),
      ),
      child: Row(
        spacing: 12,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                AppText(
                  text: m.titulo,
                  fontSize: 14,
                  fontWeight: AppFontsWeight.semiBold,
                  color: AppColors.darkMocha240,
                ),
                AppText(text: detalhes, fontSize: 12, color: AppColors.darkMocha150),
              ],
            ),
          ),
          AppText(
            text: positivo ? '+${m.delta}' : '−${-m.delta}',
            fontSize: 15,
            fontWeight: AppFontsWeight.bold,
            color: positivo ? Colors.green.shade700 : Colors.red.shade700,
          ),
        ],
      ),
    );
  }
}
