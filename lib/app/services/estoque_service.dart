import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trufapp/app/pages/produtos/models/movimento_estoque.dart';

/// Estoque. Desde 24/12 o app NÃO grava movimentos direto na tabela:
/// tudo passa pelas funções do banco, que conferem as regras
/// (permissão, quantidade, motivo, custo médio).
class EstoqueService {
  final SupabaseClient _client = Supabase.instance.client;

  /// Motivos de perda (decididos com o usuário).
  static const motivosPerda = [
    'Vencido',
    'Quebrado ou estragado',
    'Consumo próprio',
    'Cortesia ou degustação',
    'Outro',
  ];

  Future<int> obterIdCasa() async {
    final response = await _client.rpc('id_casa');
    return response as int;
  }

  Future<int> buscarQuantidadeCasa(int idProduto) async {
    final idCasa = await obterIdCasa();

    final response = await _client
        .from('estoque')
        .select('quantidade')
        .eq('id_produto', idProduto)
        .eq('id_ambiente', idCasa)
        .maybeSingle();

    if (response == null) return 0;
    return response['quantidade'] as int;
  }

  /// Entrada no Estabelecimento. Produto fabricado = Produção (sem custo);
  /// comprado = Compra ([custoUnitario] obrigatório; o banco atualiza o
  /// custo médio ponderado do produto).
  Future<void> registrarEntrada({
    required int idProduto,
    required int quantidade,
    double? custoUnitario,
    String? observacao,
  }) async {
    await _client.rpc('registrar_entrada', params: {
      'p_produto': idProduto,
      'p_quantidade': quantidade,
      'p_custo_unitario': custoUnitario,
      'p_observacao': _limpo(observacao),
    });
  }

  /// Perda no Estabelecimento, com motivo obrigatório.
  Future<void> registrarPerda({
    required int idProduto,
    required int quantidade,
    required String motivo,
    String? observacao,
  }) async {
    await _client.rpc('registrar_perda', params: {
      'p_produto': idProduto,
      'p_ambiente': await obterIdCasa(),
      'p_quantidade': quantidade,
      'p_motivo': motivo,
      'p_observacao': _limpo(observacao),
    });
  }

  /// Extrato do produto, do mais novo para o mais antigo, de 10 em 10.
  Future<List<MovimentoEstoque>> extrato(int idProduto, {int pular = 0}) async {
    final linhas = (await _client.rpc('extrato_estoque', params: {
      'p_produto': idProduto,
      'p_limite': 10,
      'p_pular': pular,
    })) as List;
    return linhas
        .map((m) => MovimentoEstoque.fromMap(m as Map<String, dynamic>))
        .toList();
  }

  static String? _limpo(String? t) {
    final v = t?.trim();
    return (v == null || v.isEmpty) ? null : v;
  }
}
