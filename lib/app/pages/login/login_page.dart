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
/// Celular: enquanto a pessoa digita, a logo encolhe e o rodapé some, para o
/// cartão de login subir e ficar acima do teclado (no iPhone o PWA não avisa
/// o tamanho do teclado). Onde o teclado é informado, a tela também rola para
/// os campos. Tocar fora dos campos fecha o teclado.
///
/// Desktop (≥ 600 px): logo sempre no tamanho normal, tudo centralizado e
/// sem rolagem.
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
                final celular = constraints.maxWidth < 600;
                // Logo encolhe só no celular, enquanto o teclado está aberto.
                final encolher = celular && _digitando;

                final logo = AnimatedSize(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOut,
                  child: encolher
                      ? Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Image.asset(
                            'assets/images/TrufApp_logo.png',
                            height: 70,
                          ),
                        )
                      : Image.asset('assets/images/TrufApp_logo.png'),
                );

                final cartao = _Cartao(
                  controller: controller,
                  onFocoMudou: (focado) {
                    if (focado != _digitando) {
                      setState(() => _digitando = focado);
                    }
                  },
                );

                const suporte = AppText(
                  text: 'Não tem acesso? Fale com o suporte.',
                  color: AppColors.darkMocha240,
                  fontSize: 14,
                );

                const rodape = Padding(
                  padding: EdgeInsets.only(top: 16, bottom: 16),
                  child: Text(
                    '© 2026 TrufApp. Todos os direitos reservados.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 10, color: Colors.black),
                  ),
                );

                // ── Desktop: centralizado, sem rolagem ──
                if (!celular) {
                  return GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTap: () => FocusScope.of(context).unfocus(),
                    child: Container(
                      width: double.infinity,
                      height: double.infinity,
                      color: AppColors.lightMocha10,
                      child: Column(
                        children: [
                          Expanded(
                            child: Center(
                              child: SizedBox(
                                width: 400,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    logo,
                                    cartao,
                                    const SizedBox(height: 24),
                                    suporte,
                                  ],
                                ),
                              ),
                            ),
                          ),
                          rodape,
                        ],
                      ),
                    ),
                  );
                }

                // ── Celular: como antes (rola e encolhe com o teclado) ──
                return GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: () => FocusScope.of(context).unfocus(),
                  child: Container(
                    width: double.infinity,
                    height: double.infinity,
                    decoration: const BoxDecoration(color: AppColors.lightMocha10),
                    child: SingleChildScrollView(
                      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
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
                              logo,
                              cartao,
                              const SizedBox(height: 24),
                              suporte,
                              const Spacer(),
                              if (!_digitando) rodape,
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

/// Cartão marrom: título, e-mail, senha, "Lembrar e-mail" e Entrar.
class _Cartao extends StatelessWidget {
  final LoginController controller;
  final ValueChanged<bool> onFocoMudou;

  const _Cartao({required this.controller, required this.onFocoMudou});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 400),
      decoration: BoxDecoration(
        color: AppColors.darkMocha410,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [customShadow()],
      ),
      padding: const EdgeInsets.fromLTRB(17, 20, 17, 21),
      child: Column(
        spacing: 15,
        children: [
          const AppText(
            text: "Login",
            color: Colors.white,
            fontSize: 34,
            fontWeight: AppFontsWeight.regular,
          ),
          // Avisa quando algum dos campos ganha ou perde o foco
          // (teclado aberto/fechado no celular).
          Focus(
            canRequestFocus: false,
            skipTraversal: true,
            onFocusChange: onFocoMudou,
            child: Column(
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
          ),
          // Lembrar e-mail
          Obx(
            () => InkWell(
              onTap: controller.alternarLembrarEmail,
              borderRadius: BorderRadius.circular(8),
              child: Row(
                children: [
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Checkbox(
                      value: controller.lembrarEmail.value,
                      onChanged: (_) => controller.alternarLembrarEmail(),
                      activeColor: Colors.white,
                      checkColor: AppColors.darkMocha410,
                      side: const BorderSide(color: Colors.white, width: 1.5),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const AppText(
                    text: 'Lembrar e-mail',
                    color: Colors.white,
                    fontSize: 14,
                  ),
                ],
              ),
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
    );
  }
}
