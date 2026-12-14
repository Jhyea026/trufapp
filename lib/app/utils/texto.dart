/// Ajudas para comparar textos em buscas.
///
///   Texto.normalizar('João Café')  → "joao cafe"
///   Texto.contem('Brigadeiro de Maçã', 'maca')  → true
class Texto {
  Texto._();

  static const _comAcento = 'áàâãäéèêëíìîïóòôõöúùûüçñ';
  static const _semAcento = 'aaaaaeeeeiiiiooooouuuucn';

  /// Minúsculas e sem acentos, para a busca não depender disso.
  static String normalizar(String texto) {
    final buffer = StringBuffer();
    for (final letra in texto.toLowerCase().split('')) {
      final i = _comAcento.indexOf(letra);
      buffer.write(i >= 0 ? _semAcento[i] : letra);
    }
    return buffer.toString();
  }

  /// [texto] contém [busca], ignorando maiúsculas e acentos?
  static bool contem(String? texto, String busca) =>
      texto != null && normalizar(texto).contains(normalizar(busca));
}
