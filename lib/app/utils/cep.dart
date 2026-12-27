import 'dart:convert';

import 'package:http/http.dart' as http;

/// Endereço devolvido pela busca do CEP.
class EnderecoCep {
  final String rua;
  final String bairro;
  final String cidade;
  final String uf;

  const EnderecoCep({
    required this.rua,
    required this.bairro,
    required this.cidade,
    required this.uf,
  });
}

/// Busca de CEP no ViaCEP (gratuito, funciona no app web).
///
///   final e = await Cep.buscar('01310-100');   // nulo se não achar
///   Cep.formatar('01310100')                    // "01310-100"
class Cep {
  Cep._();

  /// Só os números do CEP.
  static String digitos(String? texto) => (texto ?? '').replaceAll(RegExp(r'\D'), '');

  /// "01310100" → "01310-100" (com menos de 8 números, devolve como veio).
  static String formatar(String? texto) {
    final d = digitos(texto);
    return d.length == 8 ? '${d.substring(0, 5)}-${d.substring(5)}' : d;
  }

  /// Nulo quando o CEP não tem 8 números, não existe ou está sem internet.
  static Future<EnderecoCep?> buscar(String texto) async {
    final cep = digitos(texto);
    if (cep.length != 8) return null;
    try {
      final resposta = await http
          .get(Uri.parse('https://viacep.com.br/ws/$cep/json/'))
          .timeout(const Duration(seconds: 8));
      if (resposta.statusCode != 200) return null;
      final dados = jsonDecode(resposta.body) as Map<String, dynamic>;
      if (dados['erro'] != null) return null; // CEP que não existe
      return EnderecoCep(
        rua: dados['logradouro'] as String? ?? '',
        bairro: dados['bairro'] as String? ?? '',
        cidade: dados['localidade'] as String? ?? '',
        uf: dados['uf'] as String? ?? '',
      );
    } catch (_) {
      return null;
    }
  }
}
