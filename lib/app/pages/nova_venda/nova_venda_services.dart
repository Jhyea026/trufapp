import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trufapp/app/core/models/cliente_venda.dart';
import 'package:trufapp/app/core/models/produto_venda.dart';

class NovaVendaRepository {
  final SupabaseClient _db;

  NovaVendaRepository({SupabaseClient? db})
    : _db = db ?? Supabase.instance.client;

  Future<List<ProdutoVenda>> buscarProdutos() async {
    final resultados = await Future.wait<List<Map<String, dynamic>>>([
      _db
          .from('produto')
          .select('id, nome, sabor, preco, imagem_url, categoria(nome)')
          .eq('ativo', true)
          .order('nome', ascending: true),
      _db
          .from('v_estoque_produto')
          .select('id_produto, estoque_casa, estoque_rua'),
    ]);

    final produtos = resultados[0];

    // Estoque indexado pelo id do produto, para achar rápido.
    final estoquePorProduto = {
      for (final linha in resultados[1])
        (linha['id_produto'] as num).toInt(): linha,
    };

    return produtos.map((p) {
      final id = (p['id'] as num).toInt();
      final estoque = estoquePorProduto[id];
      final sabor = (p['sabor'] as String?)?.trim();
      final categoria = p['categoria'] as Map<String, dynamic>?;

      return ProdutoVenda(
        id: id,
        // "Trufa" + "Maracujá" vira "Trufa Maracujá".
        nome: sabor == null || sabor.isEmpty
            ? p['nome']
            : '${p['nome']} $sabor',
        categoria: categoria?['nome'] ?? 'Sem categoria',
        preco: (p['preco'] as num).toDouble(),
        fotoUrl: p['imagem_url'],
        estoque: {
          LocalEstoque.estabelecimento:
              (estoque?['estoque_casa'] as num?)?.toInt() ?? 0,
          LocalEstoque.mao: (estoque?['estoque_rua'] as num?)?.toInt() ?? 0,
        },
      );
    }).toList();
  }

  /// O usuário está com o modo mão (rua) ativado?
  /// Usa a função "em_modo_rua" que já existe no banco.
  Future<bool> emModoMao() async {
    final resposta = await _db.rpc('em_modo_rua');
    return resposta == true;
  }

  /// Clientes ativos.
  ///
  /// - Sem [termo]: os 50 primeiros em ordem alfabética.
  /// - Com [termo]: usa a função "buscar_cliente" do banco, que procura
  ///   por nome ou pelo começo do telefone (até 10 resultados).
  Future<List<ClienteVenda>> buscarClientes(String termo) async {
    final busca = termo.trim();

    final List<Map<String, dynamic>> linhas;
    if (busca.isEmpty) {
      linhas = await _db
          .from('cliente')
          .select('id, nome, telefone, saldo_pontos')
          .eq('ativo', true)
          .order('nome', ascending: true)
          .limit(50);
    } else {
      final resposta = await _db.rpc(
        'buscar_cliente',
        params: {'p_termo': busca},
      );
      linhas = List<Map<String, dynamic>>.from(resposta as List);
    }

    return linhas
        .map(
          (c) => ClienteVenda(
            id: (c['id'] as num).toInt(),
            nome: c['nome'],
            telefone: c['telefone'],
            saldoPontos: (c['saldo_pontos'] as num?)?.toInt() ?? 0,
          ),
        )
        .toList();
  }

  /// Quantos pontos o cliente precisa para o brinde mais barato.
  /// Vem do menor "pontos_resgate" entre os produtos ativos.
  /// Nulo = nenhum produto pode ser resgatado com pontos.
  Future<int?> buscarMetaPontos() async {
    final linhas = await _db
        .from('produto')
        .select('pontos_resgate')
        .eq('ativo', true)
        .not('pontos_resgate', 'is', null)
        .order('pontos_resgate', ascending: true)
        .limit(1);
    if (linhas.isEmpty) return null;
    return (linhas.first['pontos_resgate'] as num).toInt();
  }
}
