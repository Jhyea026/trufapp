/// Como as barras do gráfico estão agrupadas.
enum Agrupamento { dia, semana, mes }

/// Uma barra do gráfico: um dia, uma semana ou um mês.
/// [fim] é o último dia que entra.
class BarraVendas {
  final DateTime inicio;
  final DateTime fim;
  final double total;

  /// Quantas vendas.
  final int vendas;

  const BarraVendas(this.inicio, this.fim, this.total, [this.vendas = 0]);
}

/// Uma linha de "Mais vendidos".
class ProdutoVendido {
  final String nome;
  final int quantidade;

  const ProdutoVendido(this.nome, this.quantidade);
}

/// Uma linha de "Por local" (só o admin recebe).
class VendasPorLocal {
  final int idAmbiente;
  final String nome;
  final bool ehCasa;
  final double total;
  final int vendas;

  const VendasPorLocal({
    required this.idAmbiente,
    required this.nome,
    required this.ehCasa,
    required this.total,
    required this.vendas,
  });

  /// "Estabelecimento" ou o nome da mão ("Mão · João Henrique").
  String get rotulo => ehCasa ? 'Estabelecimento' : nome;
}

/// Estoque de um produto ativo: casa e mão.
/// Mão = soma de todas as mãos (admin) ou só a minha (usuário comum).
class EstoqueProduto {
  final int id;
  final String nome;
  final String categoria;
  final int casa;
  final int mao;

  const EstoqueProduto({
    required this.id,
    required this.nome,
    required this.categoria,
    required this.casa,
    required this.mao,
  });

  int get total => casa + mao;
}

/// Tudo o que a tela Início mostra, vindo da função "resumo_inicio".
///
///   final r = ResumoInicio.fromMap(await db.rpc('resumo_inicio', ...));
class ResumoInicio {
  final bool admin;
  final double faturado;
  final int vendas;
  final double liquido;
  final double taxa;
  final double faturadoAnterior;

  /// Fiados em aberto, de qualquer data.
  final double fiadoTotal;
  final int fiadoClientes;

  /// Barras do gráfico. Hoje: os últimos 7 dias. Outros períodos: até
  /// 31 dias = por dia; até 92 = por semana; mais = por mês.
  final Agrupamento agrupamento;
  final List<BarraVendas> barras;

  /// {pix, dinheiro, credito, debito, pendente} → valor no período.
  final Map<String, double> pagamentos;

  final List<ProdutoVendido> maisVendidos;

  /// Nulo para o usuário comum.
  final List<VendasPorLocal>? porLocal;

  /// Até este número o produto fica "baixo". 0 = "zerado".
  final int estoqueAlerta;

  final List<EstoqueProduto> estoque;

  const ResumoInicio({
    this.admin = false,
    this.faturado = 0,
    this.vendas = 0,
    this.liquido = 0,
    this.taxa = 0,
    this.faturadoAnterior = 0,
    this.fiadoTotal = 0,
    this.fiadoClientes = 0,
    this.agrupamento = Agrupamento.dia,
    this.barras = const [],
    this.pagamentos = const {},
    this.maisVendidos = const [],
    this.porLocal,
    this.estoqueAlerta = 3,
    this.estoque = const [],
  });

  static double _d(dynamic v) => (v as num?)?.toDouble() ?? 0;
  static int _i(dynamic v) => (v as num?)?.toInt() ?? 0;

  factory ResumoInicio.fromMap(Map<String, dynamic> m) {
    final pagamentos = <String, double>{};
    (m['pagamentos'] as Map?)?.forEach((k, v) => pagamentos['$k'] = _d(v));

    return ResumoInicio(
      admin: m['admin'] as bool? ?? false,
      faturado: _d(m['faturado']),
      vendas: _i(m['vendas']),
      liquido: _d(m['liquido']),
      taxa: _d(m['taxa']),
      faturadoAnterior: _d(m['faturado_anterior']),
      fiadoTotal: _d(m['fiado_total']),
      fiadoClientes: _i(m['fiado_clientes']),
      agrupamento: switch (m['agrupamento']) {
        'semana' => Agrupamento.semana,
        'mes' => Agrupamento.mes,
        _ => Agrupamento.dia,
      },
      barras: [
        for (final b in (m['barras'] as List? ?? const []))
          BarraVendas(
            DateTime.parse(b['inicio'] as String),
            DateTime.parse(b['fim'] as String),
            _d(b['total']),
            _i(b['vendas']),
          ),
      ],
      pagamentos: pagamentos,
      maisVendidos: [
        for (final p in (m['mais_vendidos'] as List? ?? const []))
          ProdutoVendido(p['produto'] as String? ?? '', _i(p['quantidade'])),
      ],
      porLocal: m['por_local'] == null
          ? null
          : [
              for (final l in (m['por_local'] as List))
                VendasPorLocal(
                  idAmbiente: _i(l['id_ambiente']),
                  nome: l['local'] as String? ?? '',
                  ehCasa: l['tipo'] == 'casa',
                  total: _d(l['total']),
                  vendas: _i(l['vendas']),
                ),
            ],
      estoqueAlerta: (m['estoque_alerta'] as num?)?.toInt() ?? 3,
      estoque: [
        for (final e in (m['estoque'] as List? ?? const []))
          EstoqueProduto(
            id: _i(e['id']),
            nome: e['produto'] as String? ?? '',
            categoria: e['categoria'] as String? ?? 'Sem categoria',
            casa: _i(e['casa']),
            mao: _i(e['mao']),
          ),
      ],
    );
  }

  /// Valor médio por venda.
  double get ticket => vendas == 0 ? 0 : faturado / vendas;

  /// % em relação ao período anterior. Nulo = sem base para comparar.
  double? get variacao => faturadoAnterior <= 0
      ? null
      : (faturado - faturadoAnterior) / faturadoAnterior * 100;

  /// Produto baixo (total até o alerta) ou zerado?
  bool zerado(EstoqueProduto p) => p.total <= 0;
  bool baixo(EstoqueProduto p) => !zerado(p) && p.total <= estoqueAlerta;

  /// Baixos e zerados, com os zerados primeiro.
  List<EstoqueProduto> get estoqueBaixo {
    final lista = estoque.where((p) => p.total <= estoqueAlerta).toList()
      ..sort((a, b) {
        final c = a.total.compareTo(b.total);
        return c != 0 ? c : a.nome.compareTo(b.nome);
      });
    return lista;
  }
}
