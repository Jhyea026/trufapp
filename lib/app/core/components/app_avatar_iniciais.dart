import 'package:flutter/material.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';

/// Círculo marrom com as iniciais: (JH).
///
/// Serve para clientes, usuários, vendedores...
///   AppAvatarIniciais(iniciais: 'JH')
///   AppAvatarIniciais(iniciais: 'JH', tamanho: 56)   // detalhe
class AppAvatarIniciais extends StatelessWidget {
  final String iniciais;
  final double tamanho;

  const AppAvatarIniciais({
    super.key,
    required this.iniciais,
    this.tamanho = 40,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: tamanho,
      height: tamanho,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.darkMocha420,
      ),
      child: AppText(
        text: iniciais,
        fontSize: tamanho * 0.36,
        fontWeight: AppFontsWeight.semiBold,
        color: AppColors.lightMocha10,
      ),
    );
  }
}
