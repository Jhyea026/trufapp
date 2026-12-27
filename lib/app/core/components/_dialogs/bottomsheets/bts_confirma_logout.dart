import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/components/custom_button.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/services/auth/auth_controller.dart';

class BtsConfirmaLogout extends StatelessWidget {
  const BtsConfirmaLogout({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 40, left: 20, right: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 20,
        children: [
          AppText(
            text: 'Sair',
            color: AppColors.darkMocha240,
            fontSize: 28,
            fontWeight: AppFontsWeight.bold,
          ),
          AppText(
            text: 'Você realmente deseja sair?',
            color: AppColors.darkMocha240,
            fontSize: 18,
            fontWeight: AppFontsWeight.regular,
          ),
          // Os dois botões dividem a largura da tela (no celular cabem
          // inteiros); em telas largas ficam com até 185 cada, como antes.
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 185 * 2 + 12),
            child: Row(
              spacing: 12,
              children: [
                Expanded(
                  child: CustomButton(
                    acao: () => Get.back(),
                    largura: double.infinity,
                    texto: 'Cancelar',
                  ),
                ),
                Expanded(
                  child: CustomButton(
                    acao: () async {
                      await Get.find<AuthController>().logout();
                    },
                    largura: double.infinity,
                    corFundo: AppColors.darkMocha410,
                    corTexto: AppColors.lightMocha10,
                    corHover: AppColors.darkMocha420,
                    texto: 'Sair',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
