import 'package:trufapp/app/utils/texto.dart';

/// De qual estoque a venda saiu.
enum LocalVenda { estabelecimento, mao }

/// Uma venda do jeito que a lista precisa: uma linha da view
/// "v_vendas_lista" do Supabase.
class VendaResumo {
  /// Código interno da venda no banco (usado para abrir a venda).
  final int id;

  /// Número da venda dentro da empresa (1, 2, 3...).
  final int? numero;

  /// O número que aparece para as pessoas.
  int get numeroExibir => numero ?? id;

  final DateTime criadoEm;
  final DateTime? pagoEm;
  final DateTime? canceladaEm;

  /// Valor do banco: 'pix', 'dinheiro', 'credito', 'debito' ou 'pendente'.
  final String metodo;
  final bool pago;
  final double total;

  /// O que realmente entrou (total menos a taxa do cartão).
  /// Nulo enquanto a venda não está paga.
  final double? valorLiquido;

  final LocalVenda local;
  final String? cliente;

  /// Apartamento do cliente (ex.: "302").
  final String? clienteUnidade;
  final String? clienteTelefone;
  final String? vendedor;
  final int qtdItens;

  /// Nomes dos produtos separados por vírgula (usado na busca).
  final String produtos;

  /// Pontos que o cliente ganha quando o fiado for pago.
  final int pontosPendentes;

  const VendaResumo({
    required this.id,
    this.numero,
    required this.criadoEm,
    required this.metodo,
    required this.pago,
    required this.total,
    required this.local,
    required this.qtdItens,
    this.pagoEm,
    this.canceladaEm,
    this.valorLiquido,
    this.cliente,
    this.clienteUnidade,
    this.clienteTelefone,
    this.vendedor,
    this.produtos = '',
    this.pontosPendentes = 0,
  });

  factory VendaResumo.fromMap(Map<String, dynamic> m) {
    DateTime? data(String chave) =>
        m[chave] == null ? null : DateTime.parse(m[chave] as String).toLocal();

    return VendaResumo(
      id: (m['id'] as num).toInt(),
      numero: (m['numero'] as num?)?.toInt(),
      criadoEm: data('criado_em')!,
      pagoEm: data('pago_em'),
      canceladaEm: data('cancelada_em'),
      metodo: m['metodo'] as String,
      pago: m['pago'] as bool,
      total: (m['total'] as num).toDouble(),
      valorLiquido: (m['valor_liquido'] as num?)?.toDouble(),
      local: m['local'] == 'rua' ? LocalVenda.mao : LocalVenda.estabelecimento,
      cliente: m['cliente'] as String?,
      clienteTelefone: m['cliente_telefone'] as String?,
      clienteUnidade: m['cliente_unidade'] as String?,
      vendedor: m['vendedor'] as String?,
      qtdItens: (m['qtd_itens'] as num?)?.toInt() ?? 0,
      produtos: m['produtos'] as String? ?? '',
      pontosPendentes: (m['pontos_pendentes'] as num?)?.toInt() ?? 0,
    );
  }

  bool get cancelada => canceladaEm != null;
  bool get pendente => !pago && !cancelada;

  /// Título do card: nome do cliente ou "Sem cliente".
  String get titulo => cliente ?? 'Sem cliente';

  /// "Pix", "Dinheiro", "Crédito", "Débito" ou "Pendente".
  String get metodoTexto => switch (metodo) {
        'pix' => 'Pix',
        'dinheiro' => 'Dinheiro',
        'credito' => 'Crédito',
        'debito' => 'Débito',
        _ => 'Pendente',
      };

  /// A venda combina com o texto da busca? Procura no cliente, no
  /// telefone (só os números), nos produtos, no vendedor e no número
  /// da venda ("37" ou "#37"). Ignora maiúsculas e acentos.
  bool combinaCom(String busca) {
    final b = busca.trim();
    if (b.isEmpty) return true;

    final numeros = b.replaceAll(RegExp(r'\D'), '');
    final temLetra = RegExp(r'[a-zA-ZÀ-ÿ]').hasMatch(b);
    if (numeros.isNotEmpty && !temLetra) {
      // Só números (ex.: "37", "#37", "(11) 98765"): número da venda
      // ou pedaço do telefone.
      if ('$numeroExibir' == numeros) return true;
      final tel = (clienteTelefone ?? '').replaceAll(RegExp(r'\D'), '');
      if (numeros.length >= 3 && tel.contains(numeros)) return true;
      final ap = (clienteUnidade ?? '').replaceAll(RegExp(r'\D'), '');
      if (ap.isNotEmpty && ap.startsWith(numeros)) return true;
    }

    return Texto.contem(cliente, b) ||
        Texto.contem(produtos, b) ||
        Texto.contem(vendedor, b);
  }

  /// "1 item" ou "3 itens".
  String get itensTexto => qtdItens == 1 ? '1 item' : '$qtdItens itens';
}
