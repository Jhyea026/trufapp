import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart' show LucideIcons;
import 'package:get/get.dart';
import 'package:get/utils.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/components/custom_avatar.dart';
import 'package:trufapp/app/core/components/custom_button.dart';
import 'package:trufapp/app/core/components/custom_divider.dart';
import 'package:trufapp/app/core/components/custom_text_field.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';

class ConfiguracoesPages extends StatelessWidget {
  const ConfiguracoesPages({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      child: SingleChildScrollView(
        padding: EdgeInsets.only(bottom: 92),
        child: Column(
          children: [
            GestureDetector(
              onTap: Get.back,
              child: Padding(
                padding: const EdgeInsets.only(left: 10, top: 20),
                child: Row(
                  spacing: 5,
                  children: [
                    Icon(
                      LucideIcons.arrow_left,
                      size: 30,
                      color: AppColors.darkMocha410,
                    ),
                    AppText(
                      text: "Configurações",
                      color: AppColors.darkMocha410,
                      fontWeight: AppFontsWeight.bold,
                      fontSize: 22,
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 24),
            CustomAvatar(
              size: 100,
              corFundo: AppColors.darkMocha460,
              filho: Padding(
                padding: const EdgeInsets.all(18.0),
                child: AppText(
                  text: "JH",
                  color: AppColors.lightMocha10,
                  fontWeight: AppFontsWeight.semiBold,
                  fontSize: 100,
                ),
              ),
            ),
            // DropdownWidget(
            //   titulo: "Categoria",
            //   itens: [
            //     DropdownMenuEntry(value: 'op1', label: 'Opção 1'),
            //     DropdownMenuEntry(value: 'op2', label: 'Opção 2'),
            //     DropdownMenuEntry(value: 'op3', label: 'Opção 3'),
            //   ],
            // ),
            Container(
              padding: EdgeInsets.all(24),
              constraints: BoxConstraints(maxWidth: 400),
              child: Column(
                children: [
                  CustomTextField(
                    hintText: 'Nome',
                    controller: TextEditingController(),
                    textColor: AppColors.darkMocha410,
                    borderColor: AppColors.darkMocha180,
                    focusBorderColor: AppColors.darkMocha410,
                    cursorColor: AppColors.darkMocha410,
                    colorHint: AppColors.darkMocha150,
                  ),
                  SizedBox(height: 16),
                  CustomTextField(
                    hintText: 'Email',
                    controller: TextEditingController(),
                    textColor: AppColors.darkMocha410,
                    borderColor: AppColors.darkMocha180,
                    focusBorderColor: AppColors.darkMocha410,
                    cursorColor: AppColors.darkMocha410,
                    colorHint: AppColors.darkMocha150,
                  ),
                  SizedBox(height: 36),
                  CustomButton(
                    texto: "Salvar",
                    largura: 250,
                    altura: 47,
                    corFundo: AppColors.darkMocha420,
                    corHover: AppColors.darkMocha430,
                    corTexto: AppColors.lightMocha10,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 32, bottom: 32),
                    child: CustomDivider(),
                  ),
                  CustomButton(
                    texto: "Alterar senha",
                    altura: 47,
                    corFundo: AppColors.darkMocha420,
                    corHover: AppColors.darkMocha430,
                    corTexto: AppColors.lightMocha10,
                  ),
                  SizedBox(height: 24),
                  CustomButton(
                    texto: "Sair",
                    altura: 47,
                    corFundo: AppColors.darkMocha420,
                    corHover: AppColors.darkMocha430,
                    corTexto: AppColors.lightMocha10,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 24, bottom: 24),
                    child: CustomDivider(),
                  ),
                  CustomButton(
                    texto: "Gerenciar modo Rua",
                    altura: 47,
                    mostraBorda: true,
                    // corFundo: AppColors.darkMocha420,
                    corHover: AppColors.darkMocha430,
                    // corTexto: AppColors.lightMocha10,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
