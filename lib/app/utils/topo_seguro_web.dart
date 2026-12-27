import 'dart:js_interop';

/// Função criada no web/index.html (trufappTopoSeguro).
@JS('trufappTopoSeguro')
external JSNumber? _medirTopo();

/// Altura da barra do relógio em pixels (0 se não houver ou der erro).
double alturaTopoSeguro() {
  try {
    return _medirTopo()?.toDartDouble ?? 0;
  } catch (_) {
    return 0;
  }
}
