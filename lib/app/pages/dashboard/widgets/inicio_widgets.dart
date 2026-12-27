import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/pages/dashboard/models/resumo_inicio.dart';
import 'package:trufapp/app/utils/data_hora.dart';

/// Peças da tela Início. Todas só desenham o que recebem.

// Cores dos avisos (as mesmas da venda finalizada).
const _laranjaFundo = Color(0xFFFFE5BD);
const _laranjaTexto = Color(0xFFC76105);
const _laranjaCartao = Color(0xFFFFF3E0);
const _vermelhoFundo = Color(0xFFFBDADA);
const _vermelhoTexto = Color(0xFF8E2222);

// Tons da tela, todos da paleta darkMocha (410 a 460).
/// Borda dos blocos brancos.
const corBordaInicio = AppColors.darkMocha420;

/// Fundo das barras e trilhos sem destaque (darkMocha bem transparente).
final _trilho = AppColors.darkMocha410.withValues(alpha: 0.18);

/// Barra sem destaque no gráfico.
final _barraComum = AppColors.darkMocha410.withValues(alpha: 0.35);

/// Segundo tom (Cartão, Mão): darkMocha mais claro, sem ser cinza.
final _tomClaro = AppColors.darkMocha410.withValues(alpha: 0.5);

/// Linha separadora das categorias.
final _separador = AppColors.darkMocha410.withValues(alpha: 0.2);

/// Fundo dos cards claros (Pendentes, Você recebe).
final _fundoClaro = AppColors.darkMocha410.withValues(alpha: 0.12);

/// Card de número: "Faturado · R$ 51,00 · ▲ 12% vs ontem".
///
///   InicioKpi(rotulo: 'Faturado', valor: 'R$ 51,00', apoio: '▲ 12%')
///   InicioKpi(claro: true, ...)   // fundo claro com borda
class InicioKpi extends StatelessWidget {
  final String rotulo;
  final String valor;
  final String? apoio;
  final Color? corApoio;
  final bool claro;
  final VoidCallback? onTap;

  const InicioKpi({
    super.key,
    required this.rotulo,
    required this.valor,
    this.apoio,
    this.corApoio,
    this.claro = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final corTexto = claro ? AppColors.darkMocha460 : AppColors.lightMocha10;

    return Material(
      color: claro ? _fundoClaro : AppColors.darkMocha460,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: claro ? AppColors.darkMocha460 : Colors.transparent,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Row(
                children: [
                  Expanded(
                    child: AppText(text: rotulo, fontSize: 13, color: corTexto, maxLines: 1),
                  ),
                  if (onTap != null) Icon(LucideIcons.chevron_right, size: 16, color: corTexto),
                ],
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: AppText(
                  text: valor,
                  fontSize: 22,
                  fontWeight: AppFontsWeight.bold,
                  color: corTexto,
                ),
              ),
              AppText(
                text: apoio ?? ' ',
                fontSize: 12,
                color: corApoio ?? corTexto,
                maxLines: 1,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bloco branco com título: "Vendas · últimos 7 dias        R$ 312".
class InicioBloco extends StatelessWidget {
  final String titulo;
  final Widget? direita;
  final Widget child;
  final Color? cor;
  final Color? corBorda;

  const InicioBloco({
    super.key,
    required this.titulo,
    required this.child,
    this.direita,
    this.cor,
    this.corBorda,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: cor ?? Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: corBorda ?? corBordaInicio),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Row(
            children: [
              Expanded(
                child: AppText(
                  text: titulo,
                  fontSize: 15,
                  fontWeight: AppFontsWeight.semiBold,
                  color: AppColors.darkMocha240,
                ),
              ),
              if (direita case final d?) d,
            ],
          ),
          child,
        ],
      ),
    );
  }

}

/// Texto pequeno e claro, para o canto dos blocos.
class InicioApoio extends StatelessWidget {
  final String texto;
  final Color? cor;
  const InicioApoio(this.texto, {super.key, this.cor});

  @override
  Widget build(BuildContext context) =>
      AppText(text: texto, fontSize: 12, color: cor ?? AppColors.darkMocha150);
}

/// Bloco de vendas com as barras do período.
///
/// Sem nada tocado: título do período, total do período e a barra de
/// hoje em destaque. Toque numa barra: o título vira a data dela
/// ("Ter, 08/12", "08/12 a 14/12" ou "Dezembro de 2026") e o valor, o
/// total dela. Toque de novo na mesma barra: volta ao período.
class InicioBlocoBarras extends StatefulWidget {
  final List<BarraVendas> barras;
  final Agrupamento agrupamento;

  /// Período Hoje: as barras são os últimos 7 dias.
  final bool ultimos7Dias;

  /// Formata o valor (já escondido quando o olho está fechado).
  final String Function(double) valor;

  const InicioBlocoBarras({
    super.key,
    required this.barras,
    required this.agrupamento,
    required this.valor,
    this.ultimos7Dias = false,
  });

  @override
  State<InicioBlocoBarras> createState() => _InicioBlocoBarrasState();
}

class _InicioBlocoBarrasState extends State<InicioBlocoBarras> {
  /// Índice da barra tocada. Nulo = período todo.
  int? _escolhida;

  static const _altura = 96.0;
  static const _letras = ['S', 'T', 'Q', 'Q', 'S', 'S', 'D']; // seg..dom
  static const _meses = [
    'Janeiro', 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho', 'Julho',
    'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro',
  ];

  @override
  void didUpdateWidget(covariant InicioBlocoBarras antigo) {
    super.didUpdateWidget(antigo);
    // Trocou o período (outras barras): volta ao total.
    if (antigo.barras.length != widget.barras.length ||
        antigo.agrupamento != widget.agrupamento ||
        (widget.barras.isNotEmpty &&
            antigo.barras.isNotEmpty &&
            antigo.barras.first.inicio != widget.barras.first.inicio)) {
      _escolhida = null;
    }
  }

  void _tocar(int i) => setState(() => _escolhida = _escolhida == i ? null : i);

  static bool _mesmoDia(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool _temHoje(BarraVendas b) {
    final hoje = DataHora.soDia(DateTime.now());
    return !hoje.isBefore(b.inicio) && !hoje.isAfter(b.fim);
  }

  /// Nome da barra tocada, para o título.
  String _nomeDa(BarraVendas b) {
    switch (widget.agrupamento) {
      case Agrupamento.dia:
        final hoje = _mesmoDia(b.inicio, DateTime.now());
        final dia = hoje ? 'Hoje' : DataHora.diaSemana(b.inicio).substring(0, 3);
        return '$dia, ${DataHora.diaMes(b.inicio)}';
      case Agrupamento.semana:
        return '${DataHora.diaMes(b.inicio)} a ${DataHora.diaMes(b.fim)}';
      case Agrupamento.mes:
        return '${_meses[b.inicio.month - 1]} de ${b.inicio.year}';
    }
  }

  /// Texto embaixo de cada barra (nulo = sem texto nesta barra).
  List<String?> _rotulos() {
    final barras = widget.barras;
    final n = barras.length;
    final iHoje = barras.indexWhere(_temHoje);
    final r = List<String?>.filled(n, null);

    switch (widget.agrupamento) {
      case Agrupamento.dia:
        if (n <= 7) {
          for (var i = 0; i < n; i++) {
            r[i] = _letras[barras[i].inicio.weekday - 1];
          }
        } else {
          // Muitos dias: só o número do dia, de 7 em 7.
          for (var i = 0; i < n; i += 7) {
            r[i] = '${barras[i].inicio.day}';
          }
          // "Hoje" no lugar dele, sem encostar em outro número.
          if (iHoje >= 0) {
            for (var i = iHoje - 3; i <= iHoje + 3; i++) {
              if (i >= 0 && i < n) r[i] = null;
            }
          }
        }
        if (iHoje >= 0) r[iHoje] = 'Hoje';
      case Agrupamento.semana:
        final passo = n <= 5 ? 1 : 2;
        for (var i = 0; i < n; i += passo) {
          r[i] = DataHora.diaMes(barras[i].inicio);
        }
      case Agrupamento.mes:
        final passo = n <= 8 ? 1 : 2;
        for (var i = 0; i < n; i += passo) {
          r[i] = _meses[barras[i].inicio.month - 1].substring(0, 3);
        }
    }
    return r;
  }

  @override
  Widget build(BuildContext context) {
    final barras = widget.barras;
    if (barras.isEmpty) return const SizedBox.shrink();

    final n = barras.length;
    final escolhida = _escolhida != null && _escolhida! < n ? _escolhida : null;
    final maior = barras.fold(0.0, (m, b) => b.total > m ? b.total : m);
    final totalPeriodo = barras.fold(0.0, (s, b) => s + b.total);
    final vendasPeriodo = barras.fold(0, (s, b) => s + b.vendas);
    final iHoje = barras.indexWhere(_temHoje);
    final destaque = escolhida ?? iHoje;
    final rotulos = _rotulos();
    final espaco = n <= 7 ? 8.0 : (n <= 14 ? 5.0 : 2.5);

    final unidade = switch (widget.agrupamento) {
      Agrupamento.dia => 'num dia',
      Agrupamento.semana => 'numa semana',
      Agrupamento.mes => 'num mês',
    };

    final String titulo;
    final String apoio;
    final double total;
    final int vendas;
    if (escolhida == null) {
      titulo = widget.ultimos7Dias
          ? 'Vendas · últimos 7 dias'
          : switch (widget.agrupamento) {
              Agrupamento.dia => 'Vendas · por dia',
              Agrupamento.semana => 'Vendas · por semana',
              Agrupamento.mes => 'Vendas · por mês',
            };
      apoio = '${DataHora.diaMes(barras.first.inicio)} a '
          '${DataHora.diaMes(barras.last.fim)} · toque $unidade';
      total = totalPeriodo;
      vendas = vendasPeriodo;
    } else {
      titulo = 'Vendas · ${_nomeDa(barras[escolhida])}';
      apoio = widget.ultimos7Dias
          ? 'toque de novo para ver os 7 dias'
          : 'toque de novo para ver o período';
      total = barras[escolhida].total;
      vendas = barras[escolhida].vendas;
    }

    return InicioBloco(
      titulo: titulo,
      // "R\$ 1.284,00 · 14 vendas" (a quantidade aparece mesmo com o olho fechado).
      direita: AppText(
        text: '${widget.valor(total)} · $vendas ${vendas == 1 ? 'venda' : 'vendas'}',
        fontSize: 13,
        fontWeight: AppFontsWeight.semiBold,
        color: AppColors.darkMocha240,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Transform.translate(
            offset: const Offset(0, -6),
            child: AppText(text: apoio, fontSize: 11, color: AppColors.darkMocha150),
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: _altura,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < n; i++)
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _tocar(i),
                      // A coluna inteira recebe o toque, mesmo com a barra baixa.
                      child: Container(
                        alignment: Alignment.bottomCenter,
                        padding: EdgeInsets.symmetric(horizontal: espaco / 2),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          // Sem venda ainda mostra um tracinho.
                          height: maior == 0 ? 3 : (barras[i].total / maior * _altura).clamp(3, _altura),
                          decoration: BoxDecoration(
                            color: i == destaque ? AppColors.darkMocha460 : _barraComum,
                            borderRadius: BorderRadius.vertical(top: Radius.circular(n <= 14 ? 5 : 2)),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          // Textos embaixo, centralizados em cada barra (podem passar da
          // largura dela quando as barras são finas).
          SizedBox(
            height: 16,
            child: LayoutBuilder(
              builder: (context, c) {
                const largura = 44.0;
                final coluna = c.maxWidth / n;
                final limite = c.maxWidth > largura ? c.maxWidth - largura : 0.0;
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    for (var i = 0; i < n; i++)
                      if (rotulos[i] case final texto?)
                        Positioned(
                          left: (coluna * (i + 0.5) - largura / 2).clamp(0, limite),
                          width: largura,
                          child: GestureDetector(
                            onTap: () => _tocar(i),
                            child: AppText(
                              text: texto,
                              fontSize: 11,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              fontWeight: i == destaque ? AppFontsWeight.semiBold : AppFontsWeight.regular,
                              color: i == destaque ? AppColors.darkMocha420 : AppColors.darkMocha150,
                            ),
                          ),
                        ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Uma parte de uma barra empilhada (formas de pagamento).
class FatiaPagamento {
  final String rotulo;
  final double valor;
  final Color cor;
  const FatiaPagamento(this.rotulo, this.valor, this.cor);
}

/// Barra empilhada + legenda: Pix · Dinheiro · Cartão · Fiado.
class InicioFormasPagamento extends StatelessWidget {
  final Map<String, double> pagamentos;

  /// Formata o valor da legenda (já escondido quando o olho está fechado).
  final String Function(double) valor;

  const InicioFormasPagamento({super.key, required this.pagamentos, required this.valor});

  @override
  Widget build(BuildContext context) {
    double v(String k) => pagamentos[k] ?? 0;
    final fatias = [
      FatiaPagamento('Pix', v('pix'), AppColors.darkMocha460),
      FatiaPagamento('Dinheiro', v('dinheiro'), AppColors.darkMocha420.withValues(alpha: 0.75)),
      FatiaPagamento('Cartão', v('credito') + v('debito'), _tomClaro),
      FatiaPagamento('Fiado', v('pendente'), _laranjaTexto),
    ];
    final total = fatias.fold(0.0, (s, f) => s + f.valor);

    if (total == 0) {
      return const InicioApoio('Sem vendas no período');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: SizedBox(
            height: 12,
            child: Row(
              children: [
                for (final f in fatias)
                  if (f.valor > 0)
                    Expanded(
                      flex: (f.valor / total * 1000).round().clamp(1, 1000),
                      child: Container(color: f.cor),
                    ),
              ],
            ),
          ),
        ),
        Wrap(
          spacing: 14,
          runSpacing: 6,
          children: [
            for (final f in fatias)
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(color: f.cor, borderRadius: BorderRadius.circular(3)),
                  ),
                  AppText(
                    text: '${f.rotulo} ${valor(f.valor)}',
                    fontSize: 12,
                    color: AppColors.darkMocha240,
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

/// Linha com barra horizontal: "Chocolate ▓▓▓▓▓▓░░ 8".
class InicioLinhaBarra extends StatelessWidget {
  final String rotulo;

  /// De 0 a 1.
  final double fracao;
  final String valor;

  const InicioLinhaBarra({
    super.key,
    required this.rotulo,
    required this.fracao,
    required this.valor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 10,
      children: [
        SizedBox(
          width: 110,
          child: AppText(text: rotulo, fontSize: 13, color: AppColors.darkMocha240, maxLines: 1),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: fracao.clamp(0, 1).toDouble(),
              minHeight: 8,
              backgroundColor: _trilho,
              color: AppColors.darkMocha420,
            ),
          ),
        ),
        SizedBox(
          width: 70,
          child: AppText(
            text: valor,
            fontSize: 13,
            textAlign: TextAlign.right,
            fontWeight: AppFontsWeight.semiBold,
            color: AppColors.darkMocha240,
          ),
        ),
      ],
    );
  }
}

/// Etiqueta "baixo" (laranja) ou "zerado" (vermelho).
class EtiquetaEstoque extends StatelessWidget {
  final bool zerado;
  const EtiquetaEstoque({super.key, required this.zerado});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
        decoration: BoxDecoration(
          color: zerado ? _vermelhoFundo : _laranjaFundo,
          borderRadius: BorderRadius.circular(8),
        ),
        child: AppText(
          text: zerado ? 'zerado' : 'baixo',
          fontSize: 11,
          fontWeight: AppFontsWeight.semiBold,
          color: zerado ? _vermelhoTexto : _laranjaTexto,
        ),
      );
}

/// Cartão laranja "Estoque baixo · 2" com os produtos em chips.
class InicioAlertaEstoque extends StatelessWidget {
  final List<EstoqueProduto> produtos;
  final VoidCallback onVer;

  const InicioAlertaEstoque({super.key, required this.produtos, required this.onVer});

  @override
  Widget build(BuildContext context) {
    return InicioBloco(
      titulo: 'Estoque baixo · ${produtos.length}',
      cor: _laranjaCartao,
      corBorda: _laranjaTexto.withValues(alpha: 0.5),
      direita: InkWell(
        onTap: onVer,
        child: const Padding(
          padding: EdgeInsets.symmetric(vertical: 2),
          child: AppText(
            text: 'Ver estoque ›',
            fontSize: 13,
            fontWeight: AppFontsWeight.semiBold,
            color: _laranjaTexto,
          ),
        ),
      ),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final p in produtos)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(
                color: p.total <= 0 ? _vermelhoFundo : _laranjaFundo,
                borderRadius: BorderRadius.circular(9),
              ),
              child: AppText(
                text: '${p.nome} ${p.total}',
                fontSize: 12,
                color: p.total <= 0 ? _vermelhoTexto : _laranjaTexto,
              ),
            ),
        ],
      ),
    );
  }
}

/// "Disponível por categoria": cada categoria fechada mostra o total e a
/// barra Estabelecimento × Mão; aberta, mostra os produtos.
class InicioCategorias extends StatelessWidget {
  final ResumoInicio resumo;
  final Set<String> abertas;
  final ValueChanged<String> onAlternar;

  const InicioCategorias({
    super.key,
    required this.resumo,
    required this.abertas,
    required this.onAlternar,
  });

  @override
  Widget build(BuildContext context) {
    final porCategoria = <String, List<EstoqueProduto>>{};
    for (final p in resumo.estoque) {
      porCategoria.putIfAbsent(p.categoria, () => []).add(p);
    }
    final total = resumo.estoque.fold(0, (s, p) => s + p.total);
    final rotuloMao = resumo.admin ? 'Mãos' : 'Mão';

    return InicioBloco(
      titulo: 'Disponível por categoria',
      direita: InicioApoio('$total unid.'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: 14,
            children: [
              _legenda('Estabelecimento', AppColors.darkMocha460),
              _legenda(rotuloMao, _tomClaro),
            ],
          ),
          if (porCategoria.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 10),
              child: InicioApoio('Nenhum produto ativo'),
            ),
          for (final e in porCategoria.entries)
            _Categoria(
              nome: e.key,
              produtos: e.value,
              resumo: resumo,
              rotuloMao: rotuloMao,
              aberta: abertas.contains(e.key),
              onTap: () => onAlternar(e.key),
              ultima: e.key == porCategoria.keys.last,
            ),
        ],
      ),
    );
  }

  Widget _legenda(String texto, Color cor) => Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: cor, borderRadius: BorderRadius.circular(3)),
          ),
          InicioApoio(texto),
        ],
      );
}

class _Categoria extends StatelessWidget {
  final String nome;
  final List<EstoqueProduto> produtos;
  final ResumoInicio resumo;
  final String rotuloMao;
  final bool aberta;
  final bool ultima;
  final VoidCallback onTap;

  const _Categoria({
    required this.nome,
    required this.produtos,
    required this.resumo,
    required this.rotuloMao,
    required this.aberta,
    required this.ultima,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final casa = produtos.fold(0, (s, p) => s + p.casa);
    final mao = produtos.fold(0, (s, p) => s + p.mao);
    final total = casa + mao;
    final qtd = produtos.length;

    // Zerados vão para o fim da lista.
    final ordenados = [...produtos]..sort((a, b) {
        final za = a.total <= 0 ? 1 : 0;
        final zb = b.total <= 0 ? 1 : 0;
        return za != zb ? za.compareTo(zb) : a.nome.compareTo(b.nome);
      });

    return Container(
      decoration: BoxDecoration(
        border: ultima ? null : Border(bottom: BorderSide(color: _separador)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 6,
                children: [
                  Row(
                    spacing: 6,
                    children: [
                      Icon(
                        aberta ? LucideIcons.chevron_down : LucideIcons.chevron_right,
                        size: 16,
                        color: AppColors.darkMocha420,
                      ),
                      Expanded(
                        child: AppText(
                          text: nome,
                          fontSize: 14,
                          fontWeight: AppFontsWeight.semiBold,
                          color: AppColors.darkMocha240,
                          maxLines: 1,
                        ),
                      ),
                      AppText(
                        text: '$total unid. · $qtd ${qtd == 1 ? 'produto' : 'produtos'}',
                        fontSize: 12,
                        color: AppColors.darkMocha150,
                      ),
                    ],
                  ),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: SizedBox(
                      height: 6,
                      child: total == 0
                          ? Container(color: _trilho)
                          : Row(
                              children: [
                                if (casa > 0)
                                  Expanded(flex: casa, child: Container(color: AppColors.darkMocha460)),
                                if (mao > 0)
                                  Expanded(flex: mao, child: Container(color: _tomClaro)),
                              ],
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (aberta) ...[
            Padding(
              padding: const EdgeInsets.only(left: 22, bottom: 2),
              child: Row(
                children: [
                  const Expanded(child: SizedBox()),
                  _coluna('Estab.', cabecalho: true),
                  _coluna(rotuloMao, cabecalho: true),
                ],
              ),
            ),
            for (final p in ordenados)
              Padding(
                padding: const EdgeInsets.only(left: 22, top: 5, bottom: 5),
                child: Row(
                  children: [
                    Expanded(
                      child: Row(
                        spacing: 6,
                        children: [
                          Flexible(
                            child: AppText(
                              text: p.nome,
                              fontSize: 13,
                              color: AppColors.darkMocha240,
                              maxLines: 1,
                            ),
                          ),
                          if (resumo.zerado(p) || resumo.baixo(p))
                            EtiquetaEstoque(zerado: resumo.zerado(p)),
                        ],
                      ),
                    ),
                    _coluna('${p.casa}'),
                    _coluna('${p.mao}'),
                  ],
                ),
              ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }

  Widget _coluna(String texto, {bool cabecalho = false}) => SizedBox(
        width: 52,
        child: AppText(
          text: texto,
          fontSize: cabecalho ? 11 : 13,
          textAlign: TextAlign.right,
          fontWeight: cabecalho ? AppFontsWeight.regular : AppFontsWeight.semiBold,
          color: cabecalho ? AppColors.darkMocha150 : AppColors.darkMocha240,
        ),
      );
}
