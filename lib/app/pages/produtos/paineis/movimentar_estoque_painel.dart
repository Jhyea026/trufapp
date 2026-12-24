import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trufapp/app/core/components/app_chip.dart';
import 'package:trufapp/app/core/components/app_segmentos.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/components/botao_primario.dart';
import 'package:trufapp/app/core/models/produto_model.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/services/estoque_service.dart';
import 'package:trufapp/app/utils/moeda.dart';

enum TipoMovimento { entrada, perda }

/// Painel "Movimentar" do Estabelecimento:
///
///   Trufa Maracujá · Agora: 12
///   [ Compra/Produção | Perda ]
///   Quantidade  (−)  12  (+)
///   Custo unitário [  ]   (só Entrada de produto comprado)
///   Motivo (chips)        (só Perda)
///   Fica com: 18   ·  custo passa de R$ 2,00 para R$ 2,30
///   [ Confirmar ]
///
/// Abre com [MovimentarEstoquePainel.abrir]; devolve true se gravou.
class MovimentarEstoquePainel extends StatefulWidget {
  final Produto produto;
  const MovimentarEstoquePainel({super.key, required this.produto});

  static Future<bool> abrir(Produto produto) async {
    final r = await Get.bottomSheet<bool>(
      MovimentarEstoquePainel(produto: produto),
      isScrollControlled: true,
      backgroundColor: AppColors.lightMocha10,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    );
    return r ?? false;
  }

  @override
  State<MovimentarEstoquePainel> createState() => _MovimentarEstoquePainelState();
}

class _MovimentarEstoquePainelState extends State<MovimentarEstoquePainel> {
  final _service = EstoqueService();
  final _qtd = TextEditingController();
  final _custo = TextEditingController();
  final _outro = TextEditingController();
  final _obs = TextEditingController();

  TipoMovimento _tipo = TipoMovimento.entrada;
  String? _motivo;
  bool _salvando = false;

  Produto get p => widget.produto;
  bool get _comprado => p.origem == OrigemProduto.comprado;
  int get _agora => p.estoqueCasa;
  int? get _numero => int.tryParse(_qtd.text);
  double get _custoUnit => Moeda.paraValor(_custo.text);

  @override
  void dispose() {
    _qtd.dispose();
    _custo.dispose();
    _outro.dispose();
    _obs.dispose();
    super.dispose();
  }

  /// Quanto fica no Estabelecimento depois do movimento.
  int? get _ficaCom {
    final n = _numero;
    if (n == null) return null;
    return switch (_tipo) {
      TipoMovimento.entrada => _agora + n,
      TipoMovimento.perda => _agora - n,
    };
  }

  /// Mesmo cálculo do banco: custo médio ponderado sobre o estoque total.
  double? get _custoNovo {
    final n = _numero;
    if (!_comprado || _tipo != TipoMovimento.entrada || n == null || n <= 0) return null;
    if (_custoUnit <= 0) return null;
    final total = p.estoqueGeral;
    if (total <= 0 || p.custo == null) return _custoUnit;
    return (total * p.custo! + n * _custoUnit) / (total + n);
  }

  String? get _erro {
    final n = _numero;
    if (n == null) return 'Informe a quantidade';
    if (n <= 0) return 'A quantidade precisa ser maior que zero';
    if (_tipo == TipoMovimento.entrada && _comprado && _custoUnit <= 0) {
      return 'Informe o custo unitário da compra';
    }
    if (_tipo == TipoMovimento.perda) {
      if (n > _agora) return 'Só há $_agora no Estabelecimento';
      if (_motivo == null) return 'Escolha o motivo';
      if (_motivo == 'Outro' && _outro.text.trim().isEmpty) return 'Descreva o motivo';
    }
    return null;
  }

  Future<void> _confirmar() async {
    if (_erro != null) return;
    setState(() => _salvando = true);
    try {
      final n = _numero!;
      switch (_tipo) {
        case TipoMovimento.entrada:
          await _service.registrarEntrada(
            idProduto: p.id,
            quantidade: n,
            custoUnitario: _comprado ? _custoUnit : null,
            observacao: _obs.text,
          );
        case TipoMovimento.perda:
          await _service.registrarPerda(
            idProduto: p.id,
            quantidade: n,
            motivo: _motivo == 'Outro' ? _outro.text.trim() : _motivo!,
            observacao: _obs.text,
          );
      }
      final fica = _ficaCom;
      Get.back(result: true);
      Get.snackbar('Estoque', '${p.nomeCompleto}: agora $fica no Estabelecimento');
    } on PostgrestException catch (e) {
      Get.snackbar('Não foi possível', e.message);
    } catch (e) {
      Get.snackbar('Erro', '$e');
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fica = _ficaCom;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            spacing: 14,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.darkMocha450,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: AppText(
                      text: p.nomeCompleto,
                      fontSize: 18,
                      fontWeight: AppFontsWeight.bold,
                      color: AppColors.darkMocha150,
                    ),
                  ),
                  AppText(
                    text: 'Estab. agora: $_agora',
                    fontSize: 14,
                    fontWeight: AppFontsWeight.semiBold,
                    color: AppColors.darkMocha240,
                  ),
                ],
              ),
              AppSegmentos<TipoMovimento>(
                opcoes: [
                  Segmento(TipoMovimento.entrada, _comprado ? 'Compra' : 'Produção'),
                  const Segmento(TipoMovimento.perda, 'Perda'),
                ],
                atual: _tipo,
                onSelecionar: (t) => setState(() => _tipo = t),
              ),
              _Quantidade(
                rotulo: 'Quantidade',
                controller: _qtd,
                onChanged: () => setState(() {}),
              ),
              if (_tipo == TipoMovimento.entrada && _comprado)
                _campo(_custo, 'Custo de cada (R\$)', dinheiro: true),
              if (_tipo == TipoMovimento.perda) ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final m in EstoqueService.motivosPerda)
                      AppChip(
                        texto: m,
                        selecionado: _motivo == m,
                        onTap: () => setState(() => _motivo = m),
                      ),
                  ],
                ),
                if (_motivo == 'Outro') _campo(_outro, 'Qual motivo?', texto: true),
              ],
              _campo(_obs, 'Observação (opcional)', texto: true),
              if (fica != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.lightMocha30,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      AppText(
                        text: 'Fica com $fica',
                        fontSize: 15,
                        fontWeight: AppFontsWeight.bold,
                        color: AppColors.darkMocha150,
                      ),
                      if (_custoNovo != null)
                        AppText(
                          text: p.custo == null
                              ? 'Custo passa a ser ${Moeda.formatar(_custoNovo!)}'
                              : 'Custo passa de ${Moeda.formatar(p.custo!)} para ${Moeda.formatar(_custoNovo!)}',
                          fontSize: 13,
                          color: AppColors.darkMocha240,
                        ),
                    ],
                  ),
                ),
              if (_numero != null && _erro != null)
                AppText(text: _erro!, fontSize: 13, color: Colors.red.shade700),
              BotaoPrimario(
                texto: switch (_tipo) {
                  TipoMovimento.entrada => _comprado ? 'Confirmar compra' : 'Confirmar produção',
                  TipoMovimento.perda => 'Confirmar perda',
                },
                expandir: true,
                carregando: _salvando,
                onPressed: (_erro == null && !_salvando) ? _confirmar : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _campo(TextEditingController c, String rotulo, {bool dinheiro = false, bool texto = false}) {
    return TextField(
      controller: c,
      onChanged: (_) => setState(() {}),
      keyboardType: texto ? TextInputType.text : TextInputType.number,
      inputFormatters: texto
          ? null
          : [
              FilteringTextInputFormatter.digitsOnly,
              if (dinheiro) _FormatoMoeda(),
            ],
      decoration: InputDecoration(
        labelText: rotulo,
        isDense: true,
        filled: true,
        fillColor: AppColors.lightMocha10,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.darkMocha450),
        ),
      ),
    );
  }
}

/// Digita como caixa registradora: 2 → 0,02 → 0,26 → 2,60.
class _FormatoMoeda extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue antes, TextEditingValue depois) {
    if (depois.text.isEmpty) return depois;
    final texto = Moeda.formatar(Moeda.paraValor(depois.text), simbolo: false);
    return TextEditingValue(
      text: texto,
      selection: TextSelection.collapsed(offset: texto.length),
    );
  }
}

/// Quantidade com (−) e (+), e o número no meio para digitar.
///
///   Quantidade
///   (−)        12        (+)
class _Quantidade extends StatelessWidget {
  final String rotulo;
  final TextEditingController controller;
  final VoidCallback onChanged;
  const _Quantidade({
    required this.rotulo,
    required this.controller,
    required this.onChanged,
  });

  int get _valor => int.tryParse(controller.text) ?? 0;

  void _mudar(int delta) {
    final novo = (_valor + delta).clamp(0, 9999);
    controller.text = '$novo';
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    Widget botao(IconData icone, VoidCallback acao) => Material(
          color: AppColors.lightMocha10,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: const BorderSide(color: AppColors.darkMocha420),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: acao,
            child: SizedBox(
              width: 44,
              height: 44,
              child: Icon(icone, color: AppColors.darkMocha420),
            ),
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        AppText(text: rotulo, fontSize: 13, color: AppColors.darkMocha150),
        Row(
          children: [
            botao(Icons.remove, () => _mudar(-1)),
            Expanded(
              child: TextField(
                controller: controller,
                onChanged: (_) => onChanged(),
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(4),
                ],
                cursorColor: AppColors.darkMocha410,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkMocha240,
                ),
                decoration: const InputDecoration(
                  hintText: '0',
                  hintStyle: TextStyle(color: AppColors.darkMocha450),
                  border: InputBorder.none,
                ),
              ),
            ),
            botao(Icons.add, () => _mudar(1)),
          ],
        ),
      ],
    );
  }
}
