import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:trufapp/app/core/components/custom_text_field.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';

class AppCampoBusca extends StatelessWidget {
  final String hintText;
  final TextEditingController controller;
  final VoidCallback? onChanged;
  final TextInputType? keyboardType;

  const AppCampoBusca({
    super.key,
    required this.hintText,
    required this.controller,
    this.onChanged,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      hintText: hintText,
      controller: controller,
      onChanged: onChanged,
      keyboardType: keyboardType,
      height: 50,
      borderRadius: BorderRadius.circular(26),
      fillColor: Colors.white,
      fontSize: 15,
      fontWeight: AppFontsWeight.regular,
      mostrarLimpar: true,
      borderColor: AppColors.darkMocha450,
      focusBorderColor: AppColors.darkMocha420,
      textColor: AppColors.darkMocha240,
      colorHint: AppColors.darkMocha150,
      cursorColor: AppColors.darkMocha420,
      prefixBuilder: (temFoco) => Icon(
        LucideIcons.search,
        size: 20,
        color: temFoco ? AppColors.darkMocha420 : AppColors.darkMocha150,
      ),
    );
  }
}
