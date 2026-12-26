import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trufapp/app/core/models/cliente.dart';

/// Tudo o que o app grava ou busca na tabela "cliente".
/// Usado pelo cadastro de cliente e, depois, pela tela de Clientes.
class ClienteRepository {
  final SupabaseClient _db;

  ClienteRepository({SupabaseClient? db})
      : _db = db ?? Supabase.instance.client;

  static const _colunas =
      'id, nome, unidade, apelido, telefone, ddi, endereco, observacao, saldo_pontos';

  /// Cliente ativo que já usa esse telefone (no mesmo país), ou nulo.
  /// [telefone] deve vir só com números, sem o DDI.
  Future<Cliente?> buscarPorTelefone(String telefone, {String ddi = '55'}) async {
    final linha = await _db
        .from('cliente')
        .select(_colunas)
        .eq('telefone', telefone)
        .eq('ddi', ddi)
        .eq('ativo', true)
        .limit(1)
        .maybeSingle();
    return linha == null ? null : Cliente.fromMap(linha);
  }

  /// Grava um cliente novo e devolve o cliente criado (já com o id).
  /// Campos opcionais vazios são gravados como nulos.
  Future<Cliente> criar({
    required String nome,
    String? unidade,
    String? apelido,
    String? telefone,
    String ddi = '55',
    String? endereco,
    String? observacao,
  }) async {
    String? limpo(String? texto) {
      final t = texto?.trim();
      return (t == null || t.isEmpty) ? null : t;
    }

    final linha = await _db
        .from('cliente')
        .insert({
          'nome': nome.trim(),
          'unidade': limpo(unidade),
          'apelido': limpo(apelido),
          'telefone': limpo(telefone),
          'ddi': ddi,
          'endereco': limpo(endereco),
          'observacao': limpo(observacao),
          'criado_por': _db.auth.currentUser?.id,
        })
        .select(_colunas)
        .single();

    return Cliente.fromMap(linha);
  }
}
