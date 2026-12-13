import 'package:flutter/services.dart';

/// Formatação de dinheiro em reais, para usar em qualquer parte do app.
///
///   Moeda.formatar(1234.5)                  → "R$ 1.234,50"
///   Moeda.formatar(1234.5, simbolo: false)  → "1.234,50"
///   Moeda.paraValor("1.234,50")             → 1234.5
class Moeda {
  Moeda._(); // só métodos estáticos, não precisa criar objeto

  static String formatar(double valor, {bool simbolo = true}) {
    final centavos = (valor * 100).round();
    final negativo = centavos < 0;
    final absoluto = centavos.abs();

    final reais = (absoluto ~/ 100).toString().replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+(?!\d))'), // ponto a cada 3 dígitos
          (_) => '.',
        );
    final decimais = (absoluto % 100).toString().padLeft(2, '0');

    return '${negativo ? '-' : ''}${simbolo ? 'R\$ ' : ''}$reais,$decimais';
  }

  /// Lê um texto formatado ("R$ 1.234,50", "1.234,50") e devolve o número.
  /// Considera só os dígitos: os dois últimos são os centavos.
  static double paraValor(String texto) {
    final digitos = texto.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitos.isEmpty) return 0;
    return int.parse(digitos) / 100;
  }
}

/// Máscara de dinheiro para campos de texto: os números entram pela
/// direita, como numa maquininha.
///
///   digita 1   → 0,01
///   digita 15  → 0,15
///   digita 150 → 1,50
///
/// Uso: CustomTextField(inputFormatters: [MoedaInputFormatter()], ...)
/// Para ler o valor: Moeda.paraValor(controller.text).
class MoedaInputFormatter extends TextInputFormatter {
  /// Mostra "R$ " na frente do valor dentro do campo.
  final bool simbolo;

  /// Limite de dígitos (11 = até R$ 999.999.999,99).
  final int maxDigitos;

  MoedaInputFormatter({this.simbolo = false, this.maxDigitos = 11});

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digitos = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitos.length > maxDigitos) {
      digitos = digitos.substring(digitos.length - maxDigitos);
    }

    final centavos = int.tryParse(digitos) ?? 0;

    // Tudo apagado (ou só zeros): deixa o campo vazio para mostrar a dica.
    if (centavos == 0) return const TextEditingValue();

    final texto = Moeda.formatar(centavos / 100, simbolo: simbolo);
    return TextEditingValue(
      text: texto,
      selection: TextSelection.collapsed(offset: texto.length),
    );
  }
}
