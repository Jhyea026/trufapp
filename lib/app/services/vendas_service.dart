import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trufapp/app/pages/vendas/models/filtro_pagamento.dart';
import 'package:trufapp/app/pages/vendas/models/periodo.dart';
import 'package:trufapp/app/pages/vendas/models/resumo_vendas.dart';
import 'package:trufapp/app/pages/vendas/models/venda_resumo.dart';
import 'package:trufapp/app/pages/vendas_detalhes/models/venda_detalhe.dart';
import 'package:trufapp/app/services/eventos_venda.dart';
import 'package:trufapp/app/utils/data_hora.dart';

/// Tudo o que a tela de Vendas lê ou grava no Supabase.
///
/// Tudo aqui respeita o modo mão: sem ele, o banco não entrega nada
/// da mão (vendas, fiados ou totais).
class VendasRepository {
  final SupabaseClient _db;

  VendasRepository({SupabaseClient? db}) : _db = db ?? Supabase.instance.client;

  /// Valor do banco para o local: 'casa', 'rua' ou nulo (todos).
  static String? _localBanco(LocalVenda? local) => switch (local) {
    LocalVenda.estabelecimento => 'casa',
    LocalVenda.mao => 'rua',
    null => null,
  };

  /// Vendas feitas no período, da mais nova para a mais antiga.
  /// [local] nulo = todos os locais que o usuário pode ver.
  Future<List<VendaResumo>> buscarVendas(
    Periodo periodo, {
    LocalVenda? local,
  }) async {
    var consulta = _db
        .from('v_vendas_lista')
        .select()
        .gte('criado_em', periodo.inicioUtc)
        .lt('criado_em', periodo.fimUtc);

    final localBanco = _localBanco(local);
    if (localBanco != null) consulta = consulta.eq('local', localBanco);

    final linhas = await consulta.order('criado_em', ascending: false);
    return linhas.map(VendaResumo.fromMap).toList();
  }

  /// Números dos quadros: Vendido e Recebido (função resumo_vendas,
  /// respeitando o [filtro] de pagamento) e A receber (fiados em aberto,
  /// de qualquer data, sem depender do filtro).
  Future<ResumoVendas> buscarResumo(
    Periodo periodo, {
    LocalVenda? local,
    FiltroPagamento filtro = FiltroPagamento.todas,
  }) async {
    final localBanco = _localBanco(local);

    var fiados = _db
        .from('v_vendas_lista')
        .select('total')
        .eq('pago', false)
        .isFilter('cancelada_em', null);
    if (localBanco != null) fiados = fiados.eq('local', localBanco);

    final resultados = await Future.wait<dynamic>([
      _db.rpc(
        'resumo_vendas',
        params: {
          'p_inicio': periodo.inicioUtc,
          'p_fim': periodo.fimUtc,
          'p_local': localBanco,
          'p_filtro': filtro.valorBanco,
        },
      ),
      fiados,
    ]);

    final linha = (resultados[0] as List).first as Map<String, dynamic>;
    final abertos = resultados[1] as List;

    return ResumoVendas.fromMap(
      linha,
      aReceberTotal: abertos.fold(
        0.0,
        (soma, f) => soma + ((f as Map)['total'] as num).toDouble(),
      ),
      aReceberQtd: abertos.length,
    );
  }

  /// O usuário está com o modo mão ligado?
  Future<bool> emModoMao() async {
    final resposta = await _db.rpc('em_modo_rua');
    return resposta == true;
  }

  /// Dias do mês que tiveram venda (para os pontinhos do calendário).
  Future<Set<DateTime>> diasComVenda(DateTime mes) async {
    final inicio = DateTime(mes.year, mes.month);
    final fim = DateTime(mes.year, mes.month + 1);

    final linhas = await _db
        .from('v_vendas_lista')
        .select('criado_em')
        .gte('criado_em', inicio.toUtc().toIso8601String())
        .lt('criado_em', fim.toUtc().toIso8601String())
        .isFilter('cancelada_em', null);

    return {
      for (final l in linhas)
        DataHora.soDia(DateTime.parse(l['criado_em'] as String)),
    };
  }

  /// Tudo do detalhe de uma venda: a linha da view, os itens com o nome
  /// do produto, os pontos ganhos e, para o comprovante, o saldo do
  /// cliente e a meta do brinde (só com a fidelidade ligada).
  /// Nulo se a venda não existe ou o usuário não pode vê-la (ex.: venda
  /// da mão com o modo mão desligado).
  Future<VendaDetalhe?> buscarDetalhe(int idVenda) async {
    final resultados = await Future.wait<dynamic>([
      _db.from('v_vendas_lista').select().eq('id', idVenda).maybeSingle(),
      _db
          .from('item_venda')
          .select(
            'quantidade, preco_unitario, total, resgate, pontos_gastos, '
            'produto(nome)',
          )
          .eq('id_venda', idVenda)
          .order('id', ascending: true),
      _db
          .from('movimento_pontos')
          .select('delta')
          .eq('id_venda', idVenda)
          .eq('tipo', 'ganho_venda'),
      _db
          .from('configuracao_negocio')
          .select('fidelidade_ativa')
          .eq('id', 1)
          .maybeSingle(),
    ]);

    final linha = resultados[0] as Map<String, dynamic>?;
    if (linha == null) return null;

    final itens = (resultados[1] as List)
        .map((m) => ItemDetalhe.fromMap(m as Map<String, dynamic>))
        .toList();
    final pontosGanhos = (resultados[2] as List).fold<int>(
      0,
      (soma, m) => soma + ((m as Map)['delta'] as num).toInt(),
    );

    // Pontos do comprovante: só com fidelidade ligada e cliente na venda.
    int? saldo;
    int? meta;
    final fidelidade =
        (resultados[3] as Map?)?['fidelidade_ativa'] as bool? ?? false;
    final idCliente = (linha['id_cliente'] as num?)?.toInt();
    if (fidelidade && idCliente != null) {
      try {
        final extra = await Future.wait<dynamic>([
          _db
              .from('cliente')
              .select('saldo_pontos')
              .eq('id', idCliente)
              .maybeSingle(),
          _db
              .from('produto')
              .select('pontos_resgate')
              .eq('ativo', true)
              .not('pontos_resgate', 'is', null)
              .order('pontos_resgate', ascending: true)
              .limit(1),
        ]);
        saldo = ((extra[0] as Map?)?['saldo_pontos'] as num?)?.toInt();
        final metas = extra[1] as List;
        meta = metas.isEmpty
            ? null
            : ((metas.first as Map)['pontos_resgate'] as num).toInt();
      } catch (_) {
        // Sem os pontos, o comprovante sai sem essa linha.
      }
    }

    return VendaDetalhe.fromMap(
      linha,
      itens: itens,
      pontosGanhos: pontosGanhos,
      saldoPontos: saldo,
      metaPontos: meta,
    );
  }

  /// Marca um fiado como pago com a forma usada ([metodo]: 'pix',
  /// 'dinheiro', 'credito' ou 'debito'). O banco grava a data do
  /// pagamento, calcula a taxa do cartão e libera os pontos pendentes.
  /// Venda da mão só com o modo mão ligado (o banco recusa).
  Future<void> marcarComoPago(int idVenda, String metodo) async {
    await _db.rpc(
      'quitar_venda',
      params: {'p_venda': idVenda, 'p_metodo': metodo},
    );
    EventosVenda.to.avisar();
  }

  /// Taxas da maquininha (%), só para a estimativa na tela.
  /// O valor oficial é calculado e gravado pelo banco.
  Future<({double credito, double debito})> buscarTaxas() async {
    final linha = await _db
        .from('configuracao_negocio')
        .select('pagamento_taxa_credito, pagamento_taxa_debito')
        .eq('id', 1)
        .maybeSingle();
    return (
      credito: (linha?['pagamento_taxa_credito'] as num?)?.toDouble() ?? 0,
      debito: (linha?['pagamento_taxa_debito'] as num?)?.toDouble() ?? 0,
    );
  }

  /// Cancela a venda e grava o [motivo]. O banco devolve o estoque ao
  /// mesmo local de onde saiu, acerta os pontos do cliente e tira a
  /// venda dos totais. Venda da mão só com o modo mão ligado.
  Future<void> cancelarVenda(int idVenda, String motivo) async {
    await _db.rpc(
      'cancelar_venda',
      params: {'p_venda': idVenda, 'p_motivo': motivo},
    );
    EventosVenda.to.avisar();
  }
}
