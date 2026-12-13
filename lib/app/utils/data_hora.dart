/// Datas e horas no formato brasileiro, sem pacote externo.
///
///   DataHora.formatar(agora)      → "13/12/2026 16:58"
///   DataHora.data(agora)          → "13/12/2026"
///   DataHora.hora(agora)          → "16:58"
class DataHora {
  DataHora._(); // só métodos estáticos

  static String _doisDigitos(int n) => n.toString().padLeft(2, '0');

  static String data(DateTime d) {
    final local = d.toLocal();
    return '${_doisDigitos(local.day)}/${_doisDigitos(local.month)}/${local.year}';
  }

  static String hora(DateTime d) {
    final local = d.toLocal();
    return '${_doisDigitos(local.hour)}:${_doisDigitos(local.minute)}';
  }

  static String formatar(DateTime d) => '${data(d)} ${hora(d)}';
}
