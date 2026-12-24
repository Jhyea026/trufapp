import 'package:flutter/material.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';

/// Uma opção do [AppSegmentos].
class Segmento<T> {
  final T valor;
  final String texto;
  final IconData? icone;
  const Segmento(this.valor, this.texto, {this.icone});
}

/// Seletor em partes, no mesmo visual do seletor de local da tela Vendas:
///
///   [ Produtos | Estoque ]      [ Entrada | Perda | Contagem ]
class AppSegmentos<T> extends StatelessWidget {
  final List<Segmento<T>> opcoes;
  final T atual;
  final ValueChanged<T> onSelecionar;

  const AppSegmentos({
    super.key,
    required this.opcoes,
    required this.atual,
    required this.onSelecionar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.lightMocha30,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        spacing: 3,
        children: [
          for (final o in opcoes)
            Expanded(
              child: GestureDetector(
                onTap: () => onSelecionar(o.valor),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: o.valor == atual
                        ? AppColors.darkMocha420
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 4,
                    children: [
                      if (o.icone != null)
                        Icon(o.icone, size: 15, color: _cor(o)),
                      AppText(
                        text: o.texto,
                        fontSize: 13,
                        fontWeight: AppFontsWeight.semiBold,
                        color: _cor(o),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Color _cor(Segmento<T> o) =>
      o.valor == atual ? AppColors.lightMocha10 : AppColors.darkMocha420;
}
