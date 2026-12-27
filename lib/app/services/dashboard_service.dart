import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trufapp/app/pages/dashboard/models/resumo_inicio.dart';
import 'package:trufapp/app/pages/vendas/models/periodo.dart';

/// O que a tela Início lê do Supabase.
class DashboardRepository {
  final SupabaseClient _db = Supabase.instance.client;

  /// Tudo da tela numa chamada só. O banco decide o que cada um vê:
  /// admin = negócio todo; usuário comum = só as vendas dele.
  Future<ResumoInicio> resumo(Periodo periodo) async {
    final r = await _db.rpc('resumo_inicio', params: _parametros(periodo));
    return ResumoInicio.fromMap(Map<String, dynamic>.from(r as Map));
  }

  /// Hoje · 7 dias · Mês vão pelo nome; datas escolhidas no calendário
  /// vão como 'personalizado' com o primeiro e o último dia.
  static Map<String, dynamic> _parametros(Periodo p) => switch (p.tipo) {
        TipoPeriodo.hoje => {'p_periodo': 'hoje'},
        TipoPeriodo.seteDias => {'p_periodo': '7dias'},
        TipoPeriodo.mes => {'p_periodo': 'mes'},
        _ => {
            'p_periodo': 'personalizado',
            'p_inicio': _data(p.inicio),
            'p_fim': _data(p.ultimoDia),
          },
      };

  /// 2026-12-05 (só a data, sem hora).
  static String _data(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Data do fiado em aberto mais antigo que eu posso ver.
  /// Usada no card Pendentes, para a tela de Vendas abrir desse dia
  /// até hoje. Nulo = nenhum fiado em aberto.
  Future<DateTime?> fiadoMaisAntigo() async {
    final linha = await _db
        .from('venda')
        .select('criado_em')
        .eq('pago', false)
        .isFilter('cancelada_em', null)
        .order('criado_em')
        .limit(1)
        .maybeSingle();
    final texto = linha?['criado_em'] as String?;
    return texto == null ? null : DateTime.parse(texto).toLocal();
  }
}
