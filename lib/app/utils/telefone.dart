import 'package:flutter/services.dart';
import 'package:trufapp/app/utils/paises.dart';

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

  /// Confere o telefone para o país escolhido. Devolve a mensagem de erro,
  /// ou nulo se está certo. [obrigatorio] = false aceita vazio.
  ///   Brasil: 10 (fixo) ou 11 (celular) dígitos → "Telefone incompleto".
  ///   Outros: faixa de dígitos do país → "O telefone de Portugal precisa
  ///   ter 9 dígitos".
  static String? erro(Pais pais, String texto, {bool obrigatorio = true}) {
    final d = apenasDigitos(texto);
    if (d.isEmpty) return obrigatorio ? 'Digite o telefone' : null;
    if (pais.brasil) return valido(d) ? null : 'Telefone incompleto';
    if (d.length < pais.minDigitos || d.length > pais.maxDigitos) {
      return 'O telefone de ${pais.nome} precisa ter ${pais.textoDigitos}';
    }
    return null;
  }

  /// Para exibir com o país: Brasil como sempre "(11) 9 9999-8888";
  /// outros "+351 912345678". Nulo ou vazio → "".
  static String exibir(String? ddi, String? texto) {
    final d = apenasDigitos(texto ?? '');
    if (d.isEmpty) return '';
    if (ddi == null || ddi.isEmpty || ddi == '55') return formatar(d);
    return '+$ddi $d';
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
