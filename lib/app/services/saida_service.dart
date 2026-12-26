import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trufapp/app/pages/produtos/saida/models/saida_models.dart';

/// Venda na rua (saída para a mão). Tudo passa pelas funções do banco,
/// que conferem permissão, estoque e contagem.
class SaidaService {
  final SupabaseClient _client = Supabase.instance.client;

  /// O admin liberou o usuário logado para vender na rua?
  Future<bool> podeVenderRua() async {
    final id = _client.auth.currentUser?.id;
    if (id == null) return false;
    final r = await _client
        .from('perfil')
        .select('pode_vender_rua')
        .eq('id', id)
        .maybeSingle();
    return r?['pode_vender_rua'] as bool? ?? false;
  }

  /// Minha saída aberta (nula se eu não estou na rua).
  Future<SaidaAberta?> minhaSaidaAberta() async {
    final linhas = (await _client.rpc('saidas_abertas')) as List;
    for (final l in linhas) {
      final s = SaidaAberta.fromMap(l as Map<String, dynamic>);
      if (s.minha) return s;
    }
    return null;
  }

  Future<List<ItemSaida>> itens(int idSaida) async {
    final linhas = (await _client.rpc('itens_saida', params: {'p_saida': idSaida})) as List;
    return linhas.map((m) => ItemSaida.fromMap(m as Map<String, dynamic>)).toList();
  }

  Future<AcertoSaida> acerto(int idSaida) async {
    final linhas = (await _client.rpc('acerto_saida', params: {'p_saida': idSaida})) as List;
    if (linhas.isEmpty) return const AcertoSaida();
    return AcertoSaida.fromMap(linhas.first as Map<String, dynamic>);
  }

  /// [itens]: id do produto → quantidade (só as maiores que zero vão).
  static List<Map<String, int>> _lista(Map<int, int> itens) => [
        for (final e in itens.entries)
          if (e.value > 0) {'id_produto': e.key, 'quantidade': e.value},
      ];

  Future<int> abrir(Map<int, int> itens) async {
    final r = await _client.rpc('abrir_saida', params: {'p_itens': _lista(itens)});
    return (r as num).toInt();
  }

  Future<void> buscarMais(Map<int, int> itens) =>
      _client.rpc('reforcar_saida', params: {'p_itens': _lista(itens)});

  Future<void> devolverParte(Map<int, int> itens) =>
      _client.rpc('devolver_parte_saida', params: {'p_itens': _lista(itens)});

  /// [contagem]: id do produto → (contado, motivo da diferença).
  Future<void> fechar(int idSaida, Map<int, ({int contado, String? motivo})> contagem) =>
      _client.rpc('fechar_saida', params: {
        'p_saida': idSaida,
        'p_contagem': [
          for (final e in contagem.entries)
            {
              'id_produto': e.key,
              'contado': e.value.contado,
              if (e.value.motivo != null) 'motivo': e.value.motivo,
            },
        ],
      });
}
