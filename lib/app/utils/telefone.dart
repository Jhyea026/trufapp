import 'package:flutter/services.dart';

/// Telefone brasileiro, para usar em qualquer parte do app.
///
/// No banco, o telefone é gravado só com números ("99999998888").
/// Na tela, aparece formatado ("(99) 9 9999-8888").
///
///   Telefone.formatar('99999998888')  → "(99) 9 9999-8888"
///   Telefone.formatar('9933334444')   → "(99) 3333-4444"
///   Telefone.apenasDigitos('(99) 9 9999-8888') → "99999998888"
///   Telefone.valido('99999998888')    → true (10 ou 11 dígitos)
class Telefone {
  Telefone._(); // só métodos estáticos

  static String apenasDigitos(String texto) =>
      texto.replaceAll(RegExp(r'[^0-9]'), '');

  /// Fixo tem 10 dígitos (com DDD) e celular tem 11.
  static bool valido(String texto) {
    final d = apenasDigitos(texto);
    return d.length == 10 || d.length == 11;
  }

  /// Formata enquanto digita ou para exibir. Nulo ou vazio → "".
  static String formatar(String? texto) {
    final d = apenasDigitos(texto ?? '');
    if (d.isEmpty) return '';
    if (d.length <= 2) return '($d';
    if (d.length <= 6) return '(${d.substring(0, 2)}) ${d.substring(2)}';
    if (d.length <= 10) {
      return '(${d.substring(0, 2)}) ${d.substring(2, 6)}-${d.substring(6)}';
    }
    return '(${d.substring(0, 2)}) ${d.substring(2, 3)} '
        '${d.substring(3, 7)}-${d.substring(7, 11)}';
  }
}

/// Máscara de telefone: digita só números e o campo mostra
/// "(99) 9 9999-8888". Aceita até 11 dígitos.
///
/// Uso: CustomTextField(inputFormatters: [TelefoneInputFormatter()], ...)
/// Para gravar: Telefone.apenasDigitos(controller.text).
class TelefoneInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digitos = Telefone.apenasDigitos(newValue.text);

    // Apagou só um caractere da máscara, como o "-" ou o ")"?
    // Então apaga o número anterior a ele, senão o campo "trava".
    final digitosAntes = Telefone.apenasDigitos(oldValue.text);
    if (newValue.text.length < oldValue.text.length &&
        digitos == digitosAntes &&
        digitos.isNotEmpty) {
      digitos = digitos.substring(0, digitos.length - 1);
    }

    if (digitos.length > 11) digitos = digitos.substring(0, 11);

    final texto = Telefone.formatar(digitos);
    return TextEditingValue(
      text: texto,
      selection: TextSelection.collapsed(offset: texto.length),
    );
  }
}
