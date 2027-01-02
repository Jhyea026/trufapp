import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/core/components/app_estado_lista.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/pages/dashboard/dashboard_controller.dart';
import 'package:trufapp/app/pages/dashboard/models/resumo_inicio.dart';
import 'package:trufapp/app/pages/dashboard/widgets/inicio_widgets.dart';
import 'package:trufapp/app/pages/vendas/models/periodo.dart';
import 'package:trufapp/app/pages/vendas/widget/seletor_periodo.dart';
import 'package:trufapp/app/utils/data_hora.dart';
import 'package:trufapp/app/utils/moeda.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late final String _tag = 'inicio_${identityHashCode(this)}';
  late final DashboardController c;

  @override
  void initState() {
    super.initState();
    c = Get.put(DashboardController(), tag: _tag);
  }

  @override
  void dispose() {
    Get.delete<DashboardController>(tag: _tag);
    super.dispose();
  }

  static const _meses = [
    'janeiro',
    'fevereiro',
    'março',
    'abril',
    'maio',
    'junho',
    'julho',
    'agosto',
    'setembro',
    'outubro',
    'novembro',
    'dezembro',
  ];

  /// "sábado, 26 de dezembro"
  String get _dataDeHoje {
    final hoje = DateTime.now();
    final dia = DataHora.diaSemana(hoje).toLowerCase();
    return '$dia, ${hoje.day} de ${_meses[hoje.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    // Lido aqui fora do Obx (regra do Flutter com o context).
    final celular = MediaQuery.sizeOf(context).width < 600;

    // Largura disponível para a tela (sem o menu lateral). Com 860 px ou
    // mais, o Início usa o layout de desktop: cards numa linha e blocos lado
    // a lado. Abaixo disso, continua igual ao celular.
    return LayoutBuilder(
      builder: (context, cx) => _tela(celular, cx.maxWidth >= 860),
    );
  }

  Widget _tela(bool celular, bool largo) {
    return Obx(() {
      final r = c.resumo.value;
      final visivel = c.valoresVisiveis.value;
      final nome = (c.sessao.perfil.value?.nome ?? '')
          .trim()
          .split(RegExp(r'\s+'))
          .first;

      String reais(double v) => visivel ? Moeda.formatar(v) : 'R\$ •••••';

      return RefreshIndicator(
        color: AppColors.darkMocha420,
        onRefresh: c.carregar,
        child: ListView(
          padding: EdgeInsets.fromLTRB(16, 14, 16, celular ? 130 : 24),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: largo ? 1120 : 640),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    _Cabecalho(
                      saudacao: nome.isEmpty ? 'Olá!' : 'Olá, $nome',
                      data: _dataDeHoje,
                      visivel: visivel,
                      onOlho: c.alternarValores,
                    ),
                    // Os mesmos chips e calendário da tela de Vendas, sem "Ontem".
                    SeletorPeriodo(
                      atual: c.periodo.value,
                      onSelecionar: c.selecionarPeriodo,
                      onAbrirCalendario: c.abrirCalendario,
                      mostrarOntem: false,
                      padding: EdgeInsets.zero,
                    ),
                    if (r == null && c.carregando.value)
                      const SizedBox(
                        height: 240,
                        child: AppEstadoLista.carregando(),
                      )
                    else if (r == null)
                      SizedBox(
                        height: 240,
                        child: AppEstadoLista.erro(
                          mensagem:
                              c.erro.value ??
                              'Não foi possível carregar o resumo.',
                          onTentarDeNovo: c.carregar,
                        ),
                      )
                    else
                      ...(largo ? _conteudoLargo(r, reais) : _conteudo(r, reais)),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  List<Widget> _conteudo(ResumoInicio r, String Function(double) reais) {
    final variacao = r.variacao;
    final porLocal = r.porLocal;
    final maiorLocal = (porLocal ?? const <VendasPorLocal>[]).fold(
      0.0,
      (m, l) => l.total > m ? l.total : m,
    );
    final maiorProduto = r.maisVendidos.isEmpty
        ? 0
        : r.maisVendidos.first.quantidade;
    final baixos = r.estoqueBaixo;

    return [
      // 4 CARDS
      Row(
        spacing: 10,
        children: [
          Expanded(
            child: InicioKpi(
              rotulo: 'Faturado',
              valor: reais(r.faturado),
              apoio: variacao == null
                  ? 'Sem comparação'
                  : '${variacao >= 0 ? '▲' : '▼'} ${variacao.abs().round()}%',
              corApoio: variacao == null
                  ? AppColors.lightMocha30
                  : (variacao >= 0
                        ? const Color(0xFFBFE3C8)
                        : const Color(0xFFF7C1C1)),
            ),
          ),
          Expanded(
            child: InicioKpi(
              rotulo: 'Vendas',
              valor: '${r.vendas}',
              apoio: 'Ticket ${reais(r.ticket)}',
            ),
          ),
        ],
      ),
      Row(
        spacing: 10,
        children: [
          Expanded(
            child: InicioKpi(
              claro: true,
              rotulo: 'Pendentes',
              valor: reais(r.fiadoTotal),
              apoio: r.fiadoClientes == 1
                  ? '1 cliente'
                  : '${r.fiadoClientes} clientes',
              onTap: c.verFiados,
            ),
          ),
          Expanded(
            child: InicioKpi(
              claro: true,
              rotulo: 'Você recebe',
              valor: reais(r.liquido),
              apoio: 'taxa ${reais(r.taxa)}',
            ),
          ),
        ],
      ),

      // GRÁFICO: barras do período (Hoje = últimos 7 dias). Toque numa
      // barra para ver só ela; toque de novo para voltar ao período.
      InicioBlocoBarras(
        barras: r.barras,
        agrupamento: r.agrupamento,
        valor: reais,
        ultimos7Dias: c.periodo.value.tipo == TipoPeriodo.hoje,
      ),

      InicioBloco(
        titulo: 'Formas de pagamento',
        child: InicioFormasPagamento(pagamentos: r.pagamentos, valor: reais),
      ),

      InicioBloco(
        titulo: 'Mais vendidos',
        direita: const InicioApoio('unid.'),
        child: r.maisVendidos.isEmpty
            ? const InicioApoio('Sem vendas no período')
            : Column(
                spacing: 8,
                children: [
                  for (final p in r.maisVendidos)
                    InicioLinhaBarra(
                      rotulo: p.nome,
                      fracao: maiorProduto == 0
                          ? 0
                          : p.quantidade / maiorProduto,
                      valor: '${p.quantidade}',
                    ),
                ],
              ),
      ),

      if (porLocal != null)
        InicioBloco(
          titulo: 'Por local',
          child: Column(
            spacing: 8,
            children: [
              for (final l in porLocal)
                InicioLinhaBarra(
                  rotulo: l.rotulo,
                  fracao: maiorLocal == 0 ? 0 : l.total / maiorLocal,
                  valor: reais(l.total),
                ),
            ],
          ),
        ),

      if (baixos.isNotEmpty)
        InicioAlertaEstoque(produtos: baixos, onVer: c.verEstoque),

      InicioCategorias(
        resumo: r,
        abertas: c.categoriasAbertas.toSet(),
        onAlternar: c.alternarCategoria,
      ),
    ];
  }
}


// Desktop: os mesmos blocos do celular, arrumados lado a lado.
extension _InicioLargo on _DashboardPageState {
  List<Widget> _conteudoLargo(ResumoInicio r, String Function(double) reais) {
    final blocos = _conteudo(r, reais);
    // _conteudo devolve: [linha cards 1, linha cards 2, barras, formas,
    //   mais vendidos, (por local), (alerta estoque), categorias]
    final cards1 = blocos[0] as Row;
    final cards2 = blocos[1] as Row;
    final barras = blocos[2];
    final formas = blocos[3];
    final resto = blocos.sublist(4, blocos.length - 1); // mais vendidos, local, alerta
    final categorias = blocos.last;

    Widget linha(List<Widget> filhos, {List<int>? pesos}) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        for (var i = 0; i < filhos.length; i++)
          Expanded(flex: pesos?[i] ?? 1, child: filhos[i]),
      ],
    );

    return [
      // 4 cards numa linha
      Row(spacing: 10, children: [...cards1.children, ...cards2.children]),
      // gráfico (2/3) + formas de pagamento (1/3)
      linha([barras, formas], pesos: [2, 1]),
      // mais vendidos, por local e alerta de estoque lado a lado
      if (resto.isNotEmpty) linha(resto),
      categorias,
    ];
  }
}

/// "Olá, João · sábado, 26 de dezembro" + o botão do olho.
class _Cabecalho extends StatelessWidget {
  final String saudacao;
  final String data;
  final bool visivel;
  final VoidCallback onOlho;

  const _Cabecalho({
    required this.saudacao,
    required this.data,
    required this.visivel,
    required this.onOlho,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              AppText(
                text: saudacao,
                fontSize: 26,
                fontWeight: AppFontsWeight.bold,
                color: AppColors.darkMocha240,
                maxLines: 1,
              ),
              AppText(text: data, fontSize: 13, color: AppColors.darkMocha150),
            ],
          ),
        ),
        Material(
          color: AppColors.darkMocha410.withValues(alpha: 0.12),
          shape: const CircleBorder(),
          child: IconButton(
            tooltip: visivel ? 'Esconder valores' : 'Mostrar valores',
            onPressed: onOlho,
            icon: Icon(
              visivel ? LucideIcons.eye : LucideIcons.eye_off,
              color: AppColors.darkMocha420,
              size: 22,
            ),
          ),
        ),
      ],
    );
  }
}
