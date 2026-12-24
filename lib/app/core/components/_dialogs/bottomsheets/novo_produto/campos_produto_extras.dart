import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/core/components/app_segmentos.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/models/produto_model.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/utils/moeda.dart';

import 'novo_produto_controller.dart';

/// Bloco novo do cadastro de produto, para colocar no lugar dos campos
/// "Estoque" e "Pontos retirada":
///
///   Origem        [ Fabricado | Comprado ]
///   Custo         R$ 2,30  (só leitura)
///   Conta pontos  (•)   Pontos por item [   ] vazio = padrão
///   Vale brinde   ( )   Meta [   ] pontos
///   Ativo         (•)
class CamposProdutoExtras extends StatelessWidget {
  final NovoProdutoController controller;

  const CamposProdutoExtras({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          const _Rotulo('Origem'),
          AppSegmentos<OrigemProduto>(
            opcoes: const [
              Segmento(OrigemProduto.fabricado, 'Fabricado'),
              Segmento(OrigemProduto.comprado, 'Comprado'),
            ],
            atual: c.origem.value,
            onSelecionar: (o) => c.origem.value = o,
          ),
          _Quadro(
            child: Row(
              children: [
                const Expanded(child: _Rotulo('Custo')),
                AppText(
                  text: c.custo == null ? '—' : Moeda.formatar(c.custo!),
                  fontSize: 15,
                  fontWeight: AppFontsWeight.semiBold,
                  color: AppColors.darkMocha150,
                ),
              ],
            ),
            rodape: c.origem.value == OrigemProduto.fabricado
                ? 'Calculado pela estrutura de custo'
                : 'Custo médio das compras (atualiza a cada entrada)',
          ),
          _Quadro(
            child: Column(
              children: [
                _Chave(
                  texto: 'Conta pontos',
                  valor: c.contaPontos.value,
                  onChanged: (v) => c.contaPontos.value = v,
                ),
                if (c.contaPontos.value)
                  _CampoNumero(
                    controller: c.pontosGanhosController,
                    rotulo: 'Pontos por item',
                    dica: 'Vazio = padrão do negócio',
                  ),
              ],
            ),
          ),
          _Quadro(
            child: Column(
              children: [
                _Chave(
                  texto: 'Vale como brinde',
                  valor: c.valeBrinde.value,
                  onChanged: (v) => c.valeBrinde.value = v,
                ),
                if (c.valeBrinde.value)
                  _CampoNumero(
                    controller: c.metaBrindeController,
                    rotulo: 'Meta (pontos para trocar)',
                    dica: 'Ex.: 10',
                  ),
              ],
            ),
          ),
          _Quadro(
            child: _Chave(
              texto: 'Ativo',
              valor: c.ativo.value,
              onChanged: (v) => c.ativo.value = v,
            ),
            rodape: c.ativo.value
                ? null
                : 'Inativo não aparece na Nova venda nem nos brindes',
          ),
        ],
      ),
    );
  }
}

class _Rotulo extends StatelessWidget {
  final String texto;
  const _Rotulo(this.texto);
  @override
  Widget build(BuildContext context) => AppText(
        text: texto,
        fontSize: 14,
        fontWeight: AppFontsWeight.semiBold,
        color: AppColors.darkMocha240,
      );
}

class _Quadro extends StatelessWidget {
  final Widget child;
  final String? rodape;
  const _Quadro({required this.child, this.rodape});
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.lightMocha30,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            child,
            if (rodape != null)
              AppText(text: rodape!, fontSize: 12, color: AppColors.darkMocha450),
          ],
        ),
      );
}

class _Chave extends StatelessWidget {
  final String texto;
  final bool valor;
  final ValueChanged<bool> onChanged;
  const _Chave({required this.texto, required this.valor, required this.onChanged});
  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(child: _Rotulo(texto)),
          Switch(
            value: valor,
            onChanged: onChanged,
            activeColor: AppColors.lightMocha10,
            activeTrackColor: AppColors.darkMocha420,
          ),
        ],
      );
}

class _CampoNumero extends StatelessWidget {
  final TextEditingController controller;
  final String rotulo;
  final String dica;
  const _CampoNumero({required this.controller, required this.rotulo, required this.dica});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 4, bottom: 4),
        child: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            labelText: rotulo,
            hintText: dica,
            isDense: true,
            filled: true,
            fillColor: AppColors.lightMocha10,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.darkMocha450),
            ),
          ),
        ),
      );
}
