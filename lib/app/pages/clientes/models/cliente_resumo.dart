import 'package:trufapp/app/utils/texto.dart';

/// Um cliente do jeito que a lista precisa: uma linha da função
/// "clientes_lista" do Supabase.
///
/// Os números (compras, gasto, fiado) somam Estabelecimento e mão, para
/// todos os usuários aprovados (decisão do usuário: opção B).
class ClienteResumo {
  final int id;
  final String nome;

  /// Apartamento/unidade (ex.: "302"). Opcional.
  final String? unidade;
  final String? apelido;

  /// Só números, ex.: "11987654321". Para exibir, use Telefone.formatar.
  final String? telefone;

  /// País do telefone (ex.: "55").
  final String ddi;
  final String? endereco;
  final String? observacao;
  final int saldoPontos;
  final DateTime? criadoEm;

  final int qtdCompras;
  final double totalGasto;
  final DateTime? ultimaCompra;

  /// Fiados em aberto, de todos os locais.
  final double fiadoTotal;
  final int fiadoQtd;

  /// Parte do fiado que é da mão.
  final double fiadoMaoTotal;

  /// Pontos do brinde mais barato. Nulo = nenhum produto vale brinde.
  final int? metaBrinde;

  /// O saldo já alcança a meta.
  final bool temBrinde;

  const ClienteResumo({
    required this.id,
    required this.nome,
    this.unidade,
    this.apelido,
    this.telefone,
    this.ddi = '55',
    this.endereco,
    this.observacao,
    this.saldoPontos = 0,
    this.criadoEm,
    this.qtdCompras = 0,
    this.totalGasto = 0,
    this.ultimaCompra,
    this.fiadoTotal = 0,
    this.fiadoQtd = 0,
    this.fiadoMaoTotal = 0,
    this.metaBrinde,
    this.temBrinde = false,
  });

  factory ClienteResumo.fromMap(Map<String, dynamic> m) {
    DateTime? data(String chave) =>
        m[chave] == null ? null : DateTime.parse(m[chave] as String).toLocal();
    double n(String chave) => (m[chave] as num?)?.toDouble() ?? 0;
    int i(String chave) => (m[chave] as num?)?.toInt() ?? 0;

    return ClienteResumo(
      id: i('id'),
      nome: m['nome'] as String,
      unidade: m['unidade'] as String?,
      apelido: m['apelido'] as String?,
      telefone: m['telefone'] as String?,
      ddi: m['ddi'] as String? ?? '55',
      endereco: m['endereco'] as String?,
      observacao: m['observacao'] as String?,
      saldoPontos: i('saldo_pontos'),
      criadoEm: data('criado_em'),
      qtdCompras: i('qtd_compras'),
      totalGasto: n('total_gasto'),
      ultimaCompra: data('ultima_compra'),
      fiadoTotal: n('fiado_total'),
      fiadoQtd: i('fiado_qtd'),
      fiadoMaoTotal: n('fiado_mao_total'),
      metaBrinde: (m['meta_brinde'] as num?)?.toInt(),
      temBrinde: m['tem_brinde'] as bool? ?? false,
    );
  }

  bool get temFiado => fiadoTotal > 0;

  /// "JH" para "João Henrique"; "A" para "Ana".
  String get iniciais {
    final partes = nome.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (partes.isEmpty) return '?';
    final primeira = partes.first[0];
    final ultima = partes.length > 1 ? partes.last[0] : '';
    return (primeira + ultima).toUpperCase();
  }

  /// "9/10", ou "9 pts" quando nenhum produto vale brinde.
  String get pontosTexto =>
      metaBrinde == null ? '$saldoPontos pts' : '$saldoPontos/$metaBrinde';

  /// Dias desde a última compra. Nulo = nunca comprou.
  int? get diasSemComprar => ultimaCompra == null
      ? null
      : DateTime.now().difference(ultimaCompra!).inDays;

  /// Sem comprar há [dias] dias ou mais (só quem já comprou alguma vez).
  bool sumido({int dias = 30}) =>
      diasSemComprar != null && diasSemComprar! >= dias;

  /// O cliente combina com o texto da busca? Procura no nome, no apelido
  /// e no apartamento (sem acento e sem maiúsculas) e no telefone.
  /// Só números (ex.: "302") procura no apartamento e no telefone.
  bool combinaCom(String busca) {
    final b = busca.trim();
    if (b.isEmpty) return true;

    final temLetra = RegExp(r'[a-zA-ZÀ-ÿ]').hasMatch(b);
    if (!temLetra) {
      final numeros = b.replaceAll(RegExp(r'\D'), '');
      if (numeros.isNotEmpty) {
        final ap = (unidade ?? '').replaceAll(RegExp(r'\D'), '');
        return ap.startsWith(numeros) ||
            (telefone ?? '').replaceAll(RegExp(r'\D'), '').contains(numeros);
      }
    }
    return Texto.contem(nome, b) ||
        Texto.contem(apelido, b) ||
        Texto.contem(unidade, b);
  }
}
