/// Datas e horas no formato brasileiro, sem pacote externo.
///
///   DataHora.formatar(agora)      → "13/12/2026 16:58"
///   DataHora.data(agora)          → "13/12/2026"
///   DataHora.diaMes(agora)        → "13/12"
///   DataHora.hora(agora)          → "16:58"
///   DataHora.diaSemana(agora)     → "Domingo"
///   DataHora.rotuloDia(agora)     → "Hoje", "Ontem" ou "Sábado"
class DataHora {
  DataHora._(); // só métodos estáticos

  static const _diasSemana = [
    'Segunda',
    'Terça',
    'Quarta',
    'Quinta',
    'Sexta',
    'Sábado',
    'Domingo',
  ];

  static String _doisDigitos(int n) => n.toString().padLeft(2, '0');

  static String data(DateTime d) {
    final local = d.toLocal();
    return '${_doisDigitos(local.day)}/${_doisDigitos(local.month)}/${local.year}';
  }

  static String diaMes(DateTime d) {
    final local = d.toLocal();
    return '${_doisDigitos(local.day)}/${_doisDigitos(local.month)}';
  }

  static String hora(DateTime d) {
    final local = d.toLocal();
    return '${_doisDigitos(local.hour)}:${_doisDigitos(local.minute)}';
  }

  static String formatar(DateTime d) => '${data(d)} ${hora(d)}';

  /// Nome do dia da semana ("Segunda" ... "Domingo").
  static String diaSemana(DateTime d) => _diasSemana[d.toLocal().weekday - 1];

  /// Só o dia (00:00), sem a hora. Útil para agrupar e comparar datas.
  static DateTime soDia(DateTime d) {
    final local = d.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  /// "Hoje", "Ontem" ou o dia da semana.
  static String rotuloDia(DateTime d) {
    final hoje = soDia(DateTime.now());
    final dia = soDia(d);
    final diferenca = hoje.difference(dia).inDays;
    if (diferenca == 0) return 'Hoje';
    if (diferenca == 1) return 'Ontem';
    return diaSemana(dia);
  }
}
