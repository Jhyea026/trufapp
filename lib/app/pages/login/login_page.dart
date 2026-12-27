import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/components/custom_button.dart';
import 'package:trufapp/app/core/components/custom_text_field.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/pages/login/login_controller.dart';
import 'package:trufapp/app/utils/custom_shadow.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<LoginController>();
    return SafeArea(
      child: Material(
        color: Colors.transparent,
        child: GetBuilder<LoginController>(
          // init: MyController(),
          // initState: (_) {},
          builder: (_) {
            return LayoutBuilder(
              builder: (context, constraints) {
                return Container(
                  width: constraints.maxWidth >= 600 ? 400 : double.infinity,
                  height: double.infinity,
                  padding: EdgeInsets.fromLTRB(10, 0, 10, 0),
                  decoration: BoxDecoration(color: AppColors.lightMocha10),
                  child: Column(
                    children: [
                      Column(
                        children: [
                          Image.asset('assets/images/TrufApp_logo.png'),

                          Container(
                            constraints: BoxConstraints(maxWidth: 400),
                            decoration: BoxDecoration(
                              color: AppColors.darkMocha410,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [customShadow()],
                            ),
                            padding: EdgeInsets.fromLTRB(17, 20, 17, 21),
                            child: Column(
                              spacing: 15,
                              children: [
                                AppText(
                                  text: "Login",
                                  color: Colors.white,
                                  fontSize: 34,
                                  fontWeight: AppFontsWeight.regular,
                                ),
                                Column(
                                  spacing: 10,
                                  children: [
                                    CustomTextField(
                                      controller: controller.loginController,
                                      // Entra só com e-mail.
                                      hintText: "E-mail",
                                    ),
                                    CustomTextField(
                                      hintText: 'Senha',
                                      obscure: true,
                                      controller: controller.passwordController,
                                    ),
                                  ],
                                ),
                                Obx(
                                  () => CustomButton(
                                    texto: 'Entrar',
                                    corFundo: AppColors.lightMocha10,
                                    mostraBorda: false,
                                    carregando: controller.isLoading.value,
                                    acao: controller.login,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 24),
                          // Só o administrador cria contas (Configurações →
                          // Usuários). O botão "Criar Conta" saiu daqui.
                          AppText(
                            text: 'Não tem acesso? Fale com o administrador.',
                            color: AppColors.darkMocha240,
                            fontSize: 14,
                          ),
                        ],
                      ),
                      Spacer(),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Text(
                          '© 2026 TrufApp. Todos os direitos reservados.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 10, color: Colors.black),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
