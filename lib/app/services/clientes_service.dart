import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trufapp/app/pages/cliente_detalhe/models/brinde_disponivel.dart';
import 'package:trufapp/app/pages/cliente_detalhe/models/brinde_retirado.dart';
import 'package:trufapp/app/pages/cliente_detalhe/models/compras_do_cliente.dart';
import 'package:trufapp/app/pages/cliente_detalhe/models/venda_aberta.dart';
import 'package:trufapp/app/pages/clientes/models/cliente_resumo.dart';
import 'package:trufapp/app/pages/vendas/models/venda_resumo.dart';
import 'package:trufapp/app/services/eventos_venda.dart';

/// Tudo o que a tela de Clientes lê ou grava no Supabase.
///
/// As consultas daqui mostram os números e as listas do cliente para
/// todos os aprovados, incluindo o que é da mão (opção B). As AÇÕES
/// (receber, cancelar) continuam respeitando o modo mão no banco.
class ClientesRepository {
  final SupabaseClient _db;

  ClientesRepository({SupabaseClient? db})
    : _db = db ?? Supabase.instance.client;

  /// Tamanho das páginas do detalhe (o banco aceita no máximo 50).
  static const comprasPorPagina = 10;
  static const brindesPorPagina = 10;

  /// Clientes ativos com pontos, fiado, compras e última compra.
  Future<List<ClienteResumo>> buscarClientes() async {
    final linhas = (await _db.rpc('clientes_lista')) as List;
    return linhas
        .map((m) => ClienteResumo.fromMap(m as Map<String, dynamic>))
        .toList();
  }

  /// Um cliente só (mesmos números da lista). Nulo se não existir mais.
  Future<ClienteResumo?> buscarCliente(int id) async {
    final linha = await _db.rpc('clientes_lista').eq('id', id).maybeSingle();
    return linha == null ? null : ClienteResumo.fromMap(linha);
  }

  /// Histórico de compras, da mais nova para a mais antiga, de 10 em 10.
  /// [pular]: quantas já foram carregadas.
  Future<List<CompraCliente>> buscarCompras(
    int idCliente, {
    int pular = 0,
    int limite = comprasPorPagina,
  }) async {
    final linhas =
        (await _db.rpc(
              'vendas_do_cliente',
              params: {
                'p_cliente': idCliente,
                'p_limite': limite,
                'p_pular': pular,
              },
            ))
            as List;
    return linhas
        .map((m) => CompraCliente.fromMap(m as Map<String, dynamic>))
        .toList();
  }

  /// Brindes retirados, do mais novo para o mais antigo, de 10 em 10.
  /// Com [limite] 1, traz só o último (usado no bloco de Pontos).
  Future<List<BrindeRetirado>> buscarBrindes(
    int idCliente, {
    int pular = 0,
    int limite = brindesPorPagina,
  }) async {
    final linhas =
        (await _db.rpc(
              'brindes_do_cliente',
              params: {
                'p_cliente': idCliente,
                'p_limite': limite,
                'p_pular': pular,
              },
            ))
            as List;
    return linhas
        .map((m) => BrindeRetirado.fromMap(m as Map<String, dynamic>))
        .toList();
  }

  // ---------------------------------------------------------------------------
  // A RECEBER (Passo 5)
  // ---------------------------------------------------------------------------

  /// Todas as vendas em aberto do cliente (inclui as da mão).
  Future<List<VendaAberta>> buscarEmAberto(int idCliente) async {
    final linhas =
        (await _db.rpc(
              'vendas_em_aberto_cliente',
              params: {'p_cliente': idCliente},
            ))
            as List;
    return linhas
        .map((m) => VendaAberta.fromMap(m as Map<String, dynamic>))
        .toList();
  }

  /// Recebe de uma vez todos os fiados que o usuário pode operar
  /// ([metodo]: 'pix', 'dinheiro', 'credito' ou 'debito').
  /// Devolve os ids das vendas recebidas.
  Future<List<int>> receberTudo(int idCliente, String metodo) async {
    final linhas =
        (await _db.rpc(
              'quitar_fiados_cliente',
              params: {'p_cliente': idCliente, 'p_metodo': metodo},
            ))
            as List;
    EventosVenda.to.avisar(); // Vendas, Clientes e detalhe se atualizam
    return [for (final l in linhas) ((l as Map)['id_venda'] as num).toInt()];
  }

  // ---------------------------------------------------------------------------
  // BRINDES (Passo 6)
  // ---------------------------------------------------------------------------

  /// O usuário está com o modo mão ligado?
  Future<bool> emModoMao() async => (await _db.rpc('em_modo_rua')) == true;

  /// Id do local no banco (ambiente): Estabelecimento = casa, Mão = a mão
  /// do usuário logado. Nulo para quem ainda não tem mão (não liberado).
  Future<int?> idLocal(LocalVenda local) async {
    final r = await _db.rpc(local == LocalVenda.mao ? 'id_rua' : 'id_casa');
    return (r as num?)?.toInt();
  }

  /// Produtos que valem brinde, com o estoque no local escolhido.
  Future<List<BrindeDisponivel>> brindesDisponiveis(
    int idCliente,
    int idAmbiente,
  ) async {
    final linhas =
        (await _db.rpc(
              'brindes_disponiveis',
              params: {'p_cliente': idCliente, 'p_ambiente': idAmbiente},
            ))
            as List;
    return linhas
        .map((m) => BrindeDisponivel.fromMap(m as Map<String, dynamic>))
        .toList();
  }

  /// Registra o resgate. [itens]: id do produto → quantidade.
  /// Devolve o número do resgate.
  Future<int> resgatarBrinde({
    required int idCliente,
    required int idAmbiente,
    required Map<int, int> itens,
    int? idVenda,
  }) async {
    final r = await _db.rpc(
      'resgatar_brinde',
      params: {
        'p_cliente': idCliente,
        'p_ambiente': idAmbiente,
        'p_itens': [
          for (final e in itens.entries)
            if (e.value > 0) {'id_produto': e.key, 'quantidade': e.value},
        ],
        'p_venda': idVenda,
      },
    );
    EventosVenda.to.avisar();
    return (r as num).toInt();
  }

  /// Cancela um resgate: o estoque volta ao mesmo local e os pontos ao
  /// cliente. Brinde da mão só com o modo mão ligado.
  Future<void> cancelarBrinde(int idResgate, String motivo) async {
    await _db.rpc(
      'cancelar_resgate_brinde',
      params: {'p_resgate': idResgate, 'p_motivo': motivo},
    );
    EventosVenda.to.avisar();
  }

  // ---------------------------------------------------------------------------
  // EDITAR E DESATIVAR (Passo 9)
  // ---------------------------------------------------------------------------

  /// Outro cliente ATIVO já usa esse telefone (no mesmo país)? Devolve o
  /// nome dele, ou nulo. [telefone] só com números; [exceto] = o próprio.
  Future<String?> telefoneEmUso(
    String telefone, {
    required int exceto,
    String ddi = '55',
  }) async {
    final linha = await _db
        .from('cliente')
        .select('nome')
        .eq('telefone', telefone)
        .eq('ddi', ddi)
        .eq('ativo', true)
        .neq('id', exceto)
        .limit(1)
        .maybeSingle();
    return linha?['nome'] as String?;
  }

  /// Salva as alterações do cadastro. Campos opcionais vazios viram nulos.
  Future<void> atualizarCliente({
    required int id,
    required String nome,
    required String telefone,
    String ddi = '55',
    String? unidade,
    String? apelido,
    String? endereco,
    String? observacao,
  }) async {
    String? limpo(String? t) {
      final v = t?.trim();
      return (v == null || v.isEmpty) ? null : v;
    }

    await _db
        .from('cliente')
        .update({
          'nome': nome.trim(),
          'telefone': telefone,
          'ddi': ddi,
          'unidade': limpo(unidade),
          'apelido': limpo(apelido),
          'endereco': limpo(endereco),
          'observacao': limpo(observacao),
        })
        .eq('id', id);
    EventosVenda.to.avisar();
  }

  /// Desativa o cliente: some das listas e libera o telefone; o histórico
  /// (vendas, pontos, brindes) continua guardado.
  Future<void> desativarCliente(int id) async {
    await _db.from('cliente').update({'ativo': false}).eq('id', id);
    EventosVenda.to.avisar();
  }
}
