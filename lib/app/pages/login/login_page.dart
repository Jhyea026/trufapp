import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/components/custom_button.dart';
import 'package:trufapp/app/core/components/custom_text_field.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/pages/login/login_controller.dart';
import 'package:trufapp/app/utils/custom_shadow.dart';

/// Tela de login.
///
/// Teclado do celular: enquanto a pessoa digita, a logo encolhe e o rodapé
/// some, para o cartão de login subir e ficar acima do teclado (no iPhone
/// o PWA não avisa o tamanho do teclado). Onde o teclado é informado, a
/// tela também rola para os campos. Tocar fora dos campos fecha o teclado.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _digitando = false;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<LoginController>();
    final teclado = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      child: Material(
        color: Colors.transparent,
        child: GetBuilder<LoginController>(
          builder: (_) {
            return LayoutBuilder(
              builder: (context, constraints) {
                return GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: () => FocusScope.of(context).unfocus(),
                  child: Container(
                    width: constraints.maxWidth >= 600 ? 400 : double.infinity,
                    height: double.infinity,
                    decoration: BoxDecoration(color: AppColors.lightMocha10),
                    child: SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: EdgeInsets.fromLTRB(10, 0, 10, teclado),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: (constraints.maxHeight - teclado).clamp(
                            0,
                            double.infinity,
                          ),
                        ),
                        child: IntrinsicHeight(
                          child: Column(
                            children: [
                              AnimatedSize(
                                duration: const Duration(milliseconds: 200),
                                curve: Curves.easeOut,
                                child: _digitando
                                    ? Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 12,
                                        ),
                                        child: Image.asset(
                                          'assets/images/TrufApp_logo.png',
                                          height: 70,
                                        ),
                                      )
                                    : Image.asset(
                                        'assets/images/TrufApp_logo.png',
                                      ),
                              ),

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
                                    // Avisa quando algum dos campos ganha ou
                                    // perde o foco (teclado aberto/fechado).
                                    Focus(
                                      canRequestFocus: false,
                                      skipTraversal: true,
                                      onFocusChange: (focado) {
                                        if (focado != _digitando) {
                                          setState(() => _digitando = focado);
                                        }
                                      },
                                      child: Column(
                                        spacing: 10,
                                        children: [
                                          CustomTextField(
                                            controller:
                                                controller.loginController,
                                            // Entra só com e-mail.
                                            hintText: "E-mail",
                                          ),
                                          CustomTextField(
                                            hintText: 'Senha',
                                            obscure: true,
                                            controller:
                                                controller.passwordController,
                                          ),
                                        ],
                                      ),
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
                              // Usuários).
                              AppText(
                                text: 'Não tem acesso? Fale com o suporte.',
                                color: AppColors.darkMocha240,
                                fontSize: 14,
                              ),
                              Spacer(),
                              if (!_digitando)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    top: 16,
                                    bottom: 16,
                                  ),
                                  child: Text(
                                    '© 2026 TrufApp. Todos os direitos reservados.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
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
