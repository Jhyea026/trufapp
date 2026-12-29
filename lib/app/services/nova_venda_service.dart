import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trufapp/app/core/models/cliente_venda.dart';
import 'package:trufapp/app/core/models/produto_venda.dart';

/// Tudo o que a nova venda busca ou grava no Supabase fica aqui.
///
/// O controller não sabe nada de tabelas nem de colunas: ele só chama
/// estes métodos. Se o banco mudar, só este arquivo muda.
class NovaVendaRepository {
  final SupabaseClient _db;

  NovaVendaRepository({SupabaseClient? db})
    : _db = db ?? Supabase.instance.client;

  /// Produtos ativos, com categoria e estoque por local.
  ///
  /// Faz duas consultas ao mesmo tempo:
  /// - tabela "produto", trazendo junto o nome da "categoria";
  /// - view "v_estoque_produto", que já soma o estoque da casa e da rua.
  Future<List<ProdutoVenda>> buscarProdutos() async {
    // Estoque da mão = só a MINHA mão (o admin enxerga todas as mãos na
    // view, então a soma "estoque_rua" não serve para vender).
    final idMinhaMao = (await _db.rpc('id_rua') as num?)?.toInt();
    final minhaMao = idMinhaMao == null
        ? <int, int>{}
        : {
            for (final l
                in await _db
                    .from('estoque')
                    .select('id_produto, quantidade')
                    .eq('id_ambiente', idMinhaMao))
              (l['id_produto'] as num).toInt(): (l['quantidade'] as num)
                  .toInt(),
          };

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
          LocalEstoque.mao: minhaMao[id] ?? 0,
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
          .select('id, nome, unidade, telefone, saldo_pontos')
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
            unidade: c['unidade'],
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

  /// Configurações do negócio que a venda usa, da tabela
  /// "configuracao_negocio": taxas da maquininha (%) e se a fidelidade
  /// está ligada. As taxas servem só para a estimativa na tela: o valor
  /// oficial é calculado e gravado pelo banco quando a venda é paga.
  Future<({double credito, double debito, bool fidelidadeAtiva})>
  buscarConfiguracao() async {
    final linha = await _db
        .from('configuracao_negocio')
        .select(
          'pagamento_taxa_credito, pagamento_taxa_debito, fidelidade_ativa',
        )
        .eq('id', 1)
        .maybeSingle();
    return (
      credito: (linha?['pagamento_taxa_credito'] as num?)?.toDouble() ?? 0,
      debito: (linha?['pagamento_taxa_debito'] as num?)?.toDouble() ?? 0,
      fidelidadeAtiva: linha?['fidelidade_ativa'] as bool? ?? false,
    );
  }

  /// Saldo de pontos atual do cliente (o banco atualiza depois da venda).
  Future<int> buscarSaldoPontos(int idCliente) async {
    final linha = await _db
        .from('cliente')
        .select('saldo_pontos')
        .eq('id', idCliente)
        .single();
    return (linha['saldo_pontos'] as num).toInt();
  }

  /// Id do local de estoque no banco (tabela "ambiente"), usando as
  /// funções id_casa e id_rua que já existem.
  Future<int> buscarIdAmbiente(LocalEstoque local) async {
    final funcao = local == LocalEstoque.mao ? 'id_rua' : 'id_casa';
    final resposta = await _db.rpc(funcao);
    if (resposta == null) {
      throw Exception('Local de estoque não encontrado');
    }
    return (resposta as num).toInt();
  }

  /// Número da venda dentro da empresa (o banco dá ao gravar).
  /// Nulo se não encontrar.
  Future<int?> buscarNumeroVenda(int idVenda) async {
    final linha = await _db
        .from('venda')
        .select('numero')
        .eq('id', idVenda)
        .maybeSingle();
    return (linha?['numero'] as num?)?.toInt();
  }

  /// Grava a venda pela função "registrar_venda" do banco, que também
  /// dá baixa no estoque, calcula os pontos e a taxa do cartão.
  /// Devolve o código interno da venda (o número que aparece para as
  /// pessoas vem de [buscarNumeroVenda]).
  ///
  /// [itens]: {id do produto: quantidade}.
  /// [metodo]: 'pix', 'dinheiro', 'credito', 'debito' ou 'pendente'.
  Future<int> registrarVenda({
    required int idAmbiente,
    required int? idCliente,
    required String metodo,
    required Map<int, int> itens,
    required double desconto,
  }) async {
    final resposta = await _db.rpc(
      'registrar_venda',
      params: {
        'p_ambiente': idAmbiente,
        'p_cliente': idCliente,
        'p_metodo': metodo,
        'p_itens': [
          for (final item in itens.entries)
            {'id_produto': item.key, 'quantidade': item.value},
        ],
        'p_desconto': desconto,
      },
    );
    return (resposta as num).toInt();
  }
}
