import 'package:supabase_flutter/supabase_flutter.dart';

/// Resultado da conferência da senha.
enum ResultadoSenha { correta, incorreta, semConexao }

/// Confere a senha do usuário logado, para ações sensíveis
/// (cancelar venda e, depois, outras como mexer em configurações).
///
///   final r = await ConferirSenha.conferir('minhaSenha');
///   if (r == ResultadoSenha.correta) { ... }
///
/// Como funciona: chama a função "conferir_minha_senha" do banco, que
/// compara a senha com a do próprio usuário logado e responde só
/// verdadeiro ou falso. NÃO faz login de novo, então não dispara
/// nenhum evento de login no app (que recriava a home).
/// Senha errada demora 1 segundo para responder (contra tentativas
/// em sequência).
class ConferirSenha {
  ConferirSenha._();

  static Future<ResultadoSenha> conferir(String senha) async {
    if (senha.isEmpty) return ResultadoSenha.incorreta;
    try {
      final certa = await Supabase.instance.client
          .rpc('conferir_minha_senha', params: {'p_senha': senha});
      return certa == true ? ResultadoSenha.correta : ResultadoSenha.incorreta;
    } catch (_) {
      return ResultadoSenha.semConexao;
    }
  }
}
