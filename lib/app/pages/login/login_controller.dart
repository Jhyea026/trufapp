import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trufapp/app/services/auth/auth_controller.dart';
import 'package:trufapp/app/services/auth/auth_services.dart';

class LoginController extends GetxController {
  final AuthService _authService = AuthService();

  final loginController = TextEditingController();
  final passwordController = TextEditingController();

  final isLoading = false.obs;

  Future<void> login() async {
    if (isLoading.value) return;

    final login = loginController.text.trim();
    final password = passwordController.text;

    if (login.isEmpty || password.isEmpty) {
      Get.snackbar('Atenção', 'Preencha o e-mail e a senha.');
      return;
    }

    // Entra só com e-mail (o login por "usuário" saiu).
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(login)) {
      Get.snackbar('Atenção', 'Digite um e-mail válido.');
      return;
    }

    try {
      isLoading.value = true;

      await _authService.login(login: login.toLowerCase(), password: password);

      // Confere a conta antes de entrar: aprovada → Home; aguardando →
      // "Conta em análise"; bloqueada ou recusada → aviso e fica no login.
      await AuthController.to.entrarNoApp();
    } on AuthException catch (e) {
      Get.snackbar('Erro ao entrar', e.message);
    } catch (e) {
      Get.snackbar('Erro', 'Não foi possível realizar o login.');
    } finally {
      isLoading.value = false;
    }
  }
}
