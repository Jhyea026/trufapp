import 'package:trufapp/app/utils/data_hora.dart';

/// Os chips de período da tela de Vendas.
enum TipoPeriodo { hoje, ontem, seteDias, mes, personalizado }

/// Intervalo de datas da tela de Vendas, no horário do aparelho
/// (Brasília). O fim é exclusivo: "hoje" vai de 00:00 de hoje até
/// 00:00 de amanhã.
class Periodo {
  final TipoPeriodo tipo;
  final DateTime inicio;
  final DateTime fim;

  const Periodo._(this.tipo, this.inicio, this.fim);

  static DateTime get _hoje => DataHora.soDia(DateTime.now());

  /// De hoje 00:00 até amanhã 00:00.
  factory Periodo.hoje() =>
      Periodo._(TipoPeriodo.hoje, _hoje, _hoje.add(const Duration(days: 1)));

  factory Periodo.ontem() => Periodo._(
        TipoPeriodo.ontem,
        _hoje.subtract(const Duration(days: 1)),
        _hoje,
      );

  /// Os últimos 7 dias, contando hoje.
  factory Periodo.seteDias() => Periodo._(
        TipoPeriodo.seteDias,
        _hoje.subtract(const Duration(days: 6)),
        _hoje.add(const Duration(days: 1)),
      );

  /// Do dia 1º deste mês até hoje.
  factory Periodo.mes() => Periodo._(
        TipoPeriodo.mes,
        DateTime(_hoje.year, _hoje.month),
        _hoje.add(const Duration(days: 1)),
      );

  /// Datas escolhidas no calendário. [ultimoDia] entra no período.
  /// Um dia só: passe o mesmo dia nos dois.
  factory Periodo.personalizado(DateTime primeiroDia, DateTime ultimoDia) =>
      Periodo._(
        TipoPeriodo.personalizado,
        DataHora.soDia(primeiroDia),
        DataHora.soDia(ultimoDia).add(const Duration(days: 1)),
      );

  /// Último dia que entra no período (o fim é exclusivo).
  DateTime get ultimoDia => fim.subtract(const Duration(days: 1));

  bool get umDiaSo => DataHora.soDia(inicio) == DataHora.soDia(ultimoDia);

  /// Texto do chip das datas escolhidas: "Sáb, 05/12" ou "01/12 – 07/12".
  String get rotulo => umDiaSo
      ? '${DataHora.diaSemana(inicio).substring(0, 3)}, ${DataHora.diaMes(inicio)}'
      : '${DataHora.diaMes(inicio)} – ${DataHora.diaMes(ultimoDia)}';

  /// Para enviar ao banco: o Supabase guarda as datas em UTC.
  String get inicioUtc => inicio.toUtc().toIso8601String();
  String get fimUtc => fim.toUtc().toIso8601String();
}
