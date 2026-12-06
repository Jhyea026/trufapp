import 'package:supabase_flutter/supabase_flutter.dart';

class EstoqueService {
  final SupabaseClient _client = Supabase.instance.client;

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

  Future<void> registrarMovimento({
    required int idProduto,
    required int delta,
    required String tipo,
    String? observacao,
  }) async {
    if (delta == 0) return; // nada a fazer, evita registro vazio

    final idCasa = await obterIdCasa();
    final idUsuario = _client.auth.currentUser?.id;

    if (idUsuario == null) {
      throw Exception('Usuário não autenticado');
    }

    await _client.from('movimento_estoque').insert({
      'id_produto': idProduto,
      'id_ambiente': idCasa,
      'delta': delta,
      'tipo': tipo,
      'id_usuario': idUsuario,
      if (observacao != null) 'observacao': observacao,
    });
  }
}
