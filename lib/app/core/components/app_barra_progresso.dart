import 'package:flutter/material.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';

class AppBarraProgresso extends StatelessWidget {
  final num valor;
  final num maximo;
  final double largura;
  final double altura;

  const AppBarraProgresso({
    super.key,
    required this.valor,
    required this.maximo,
    this.largura = 56,
    this.altura = 5,
  });

  @override
  Widget build(BuildContext context) {
    final fracao = maximo <= 0 ? 0.0 : (valor / maximo).clamp(0, 1).toDouble();

    return Container(
      width: largura,
      height: altura,
      decoration: BoxDecoration(
        color: AppColors.lightMocha40,
        borderRadius: BorderRadius.circular(altura),
      ),
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: fracao,
        heightFactor: 1,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.darkMocha420,
            borderRadius: BorderRadius.circular(altura),
          ),
        ),
      ),
    );
  }
}
