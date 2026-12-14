import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/core/components/app_calendario.dart';
import 'package:trufapp/app/core/components/app_chip.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/components/botao_primario.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/pages/vendas/models/periodo.dart';
import 'package:trufapp/app/utils/data_hora.dart';

/// Painel "Escolher datas", com dois modos:
/// - Um dia: toca no dia.
/// - Período: primeiro toque = início, segundo = fim (se o segundo for
///   antes do primeiro, os dois são trocados). Atalhos: Esta semana,
///   Este mês, Mês passado.
///
/// Fecha devolvendo o Periodo escolhido:
///   final p = await EscolherDatasPainel.abrir(...);
class EscolherDatasPainel extends StatefulWidget {
  final Periodo? atual;

  /// Busca os dias com venda de um mês (pontinhos do calendário).
  final Future<Set<DateTime>> Function(DateTime mes) diasComVenda;

  const EscolherDatasPainel({
    super.key,
    required this.diasComVenda,
    this.atual,
  });

  /// O último modo usado ("Um dia" ou "Período"), lembrado entre aberturas.
  static bool _ultimoModoPeriodo = false;

  /// Abre o painel e devolve o período escolhido (ou nulo se fechar).
  static Future<Periodo?> abrir({
    required Future<Set<DateTime>> Function(DateTime mes) diasComVenda,
    Periodo? atual,
  }) {
    return Get.bottomSheet<Periodo>(
      EscolherDatasPainel(diasComVenda: diasComVenda, atual: atual),
      isScrollControlled: true,
      backgroundColor: AppColors.lightMocha10,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    );
  }

  @override
  State<EscolherDatasPainel> createState() => _EscolherDatasPainelState();
}

class _EscolherDatasPainelState extends State<EscolherDatasPainel> {
  late bool _modoPeriodo;
  late DateTime _mes;
  DateTime? _inicio;
  DateTime? _fim;
  Set<DateTime> _diasComVenda = {};

  DateTime get _hoje => DataHora.soDia(DateTime.now());

  @override
  void initState() {
    super.initState();
    _modoPeriodo = EscolherDatasPainel._ultimoModoPeriodo;

    // Abre já com as datas escolhidas antes, se houver.
    final atual = widget.atual;
    if (atual != null && atual.tipo == TipoPeriodo.personalizado) {
      _modoPeriodo = !atual.umDiaSo;
      _inicio = atual.inicio;
      _fim = atual.umDiaSo ? null : atual.ultimoDia;
    }
    _mes = DateTime((_inicio ?? _hoje).year, (_inicio ?? _hoje).month);
    _carregarPontinhos();
  }

  Future<void> _carregarPontinhos() async {
    final mes = _mes;
    try {
      final dias = await widget.diasComVenda(mes);
      if (mounted && mes == _mes) setState(() => _diasComVenda = dias);
    } catch (_) {
      // Sem os pontinhos o calendário funciona normalmente.
    }
  }

  void _trocarModo(bool periodo) {
    setState(() {
      _modoPeriodo = periodo;
      _fim = null; // começa a escolha de novo a partir do início
    });
  }

  void _trocarMes(DateTime mes) {
    setState(() {
      _mes = mes;
      _diasComVenda = {};
    });
    _carregarPontinhos();
  }

  void _tocarDia(DateTime dia) {
    setState(() {
      if (!_modoPeriodo) {
        _inicio = dia;
        _fim = null;
      } else if (_inicio == null || _fim != null) {
        // Começa um período novo.
        _inicio = dia;
        _fim = null;
      } else if (dia.isBefore(_inicio!)) {
        // Segundo toque antes do primeiro: troca os dois.
        _fim = _inicio;
        _inicio = dia;
      } else {
        _fim = dia;
      }
    });
  }

  void _atalho(DateTime inicio, DateTime fim) {
    setState(() {
      _inicio = inicio;
      _fim = fim;
      _mes = DateTime(inicio.year, inicio.month);
    });
    _carregarPontinhos();
  }

  bool get _podeAplicar =>
      _inicio != null && (!_modoPeriodo || _fim != null);

  void _aplicar() {
    EscolherDatasPainel._ultimoModoPeriodo = _modoPeriodo;
    Get.back(result: Periodo.personalizado(_inicio!, _fim ?? _inicio!));
  }

  String get _resumo {
    if (_inicio == null) return _modoPeriodo ? 'Toque no primeiro dia' : 'Toque em um dia';
    if (!_modoPeriodo) {
      return '${DataHora.diaSemana(_inicio!)}, ${DataHora.data(_inicio!)}';
    }
    if (_fim == null) return '${DataHora.diaMes(_inicio!)} a … (toque no último dia)';
    final dias = _fim!.difference(_inicio!).inDays + 1;
    return '${DataHora.diaMes(_inicio!)} a ${DataHora.diaMes(_fim!)} · $dias ${dias == 1 ? 'dia' : 'dias'}';
  }

  @override
  Widget build(BuildContext context) {
    final hoje = _hoje;
    final inicioSemana = hoje.subtract(Duration(days: hoje.weekday % 7));

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.darkMocha140,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const AppText(
              text: 'Escolher datas',
              fontSize: 20,
              fontWeight: AppFontsWeight.bold,
              color: AppColors.darkMocha240,
            ),
            _SeletorModo(periodo: _modoPeriodo, onTrocar: _trocarModo),
            if (_modoPeriodo)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  spacing: 8,
                  children: [
                    AppChip(
                      texto: 'Esta semana',
                      selecionado: false,
                      onTap: () => _atalho(inicioSemana, hoje),
                    ),
                    AppChip(
                      texto: 'Este mês',
                      selecionado: false,
                      onTap: () => _atalho(DateTime(hoje.year, hoje.month), hoje),
                    ),
                    AppChip(
                      texto: 'Mês passado',
                      selecionado: false,
                      onTap: () => _atalho(
                        DateTime(hoje.year, hoje.month - 1),
                        DateTime(hoje.year, hoje.month, 0),
                      ),
                    ),
                  ],
                ),
              ),
            AppCalendario(
              mes: _mes,
              inicio: _inicio,
              fim: _fim,
              diasMarcados: _diasComVenda,
              ultimoDiaPermitido: hoje,
              onTocarDia: _tocarDia,
              onTrocarMes: _trocarMes,
            ),
            Row(
              spacing: 6,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.accentsOrange,
                  ),
                ),
                const AppText(
                  text: 'dia com vendas',
                  fontSize: 12,
                  color: AppColors.darkMocha150,
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.lightMocha30,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                spacing: 8,
                children: [
                  const Icon(LucideIcons.calendar_days,
                      size: 18, color: AppColors.darkMocha420),
                  Expanded(
                    child: AppText(
                      text: _resumo,
                      fontSize: 14,
                      fontWeight: AppFontsWeight.semiBold,
                      color: AppColors.darkMocha240,
                    ),
                  ),
                ],
              ),
            ),
            BotaoPrimario(
              texto: _modoPeriodo ? 'Ver vendas do período' : 'Ver vendas do dia',
              expandir: true,
              onPressed: _podeAplicar ? _aplicar : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// "Um dia | Período"
class _SeletorModo extends StatelessWidget {
  final bool periodo;
  final ValueChanged<bool> onTrocar;

  const _SeletorModo({required this.periodo, required this.onTrocar});

  @override
  Widget build(BuildContext context) {
    Widget opcao(String texto, bool ativo, bool valor) => Expanded(
          child: GestureDetector(
            onTap: () => onTrocar(valor),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 9),
              decoration: BoxDecoration(
                color: ativo ? AppColors.darkMocha420 : Colors.transparent,
                borderRadius: BorderRadius.circular(9),
              ),
              child: AppText(
                text: texto,
                fontSize: 14,
                fontWeight: AppFontsWeight.semiBold,
                color: ativo ? AppColors.lightMocha10 : AppColors.darkMocha420,
                textAlign: TextAlign.center,
              ),
            ),
          ),
        );

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.lightMocha30,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        spacing: 3,
        children: [
          opcao('Um dia', !periodo, false),
          opcao('Período', periodo, true),
        ],
      ),
    );
  }
}
