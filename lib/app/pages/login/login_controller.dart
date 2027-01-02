import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trufapp/app/services/auth/auth_controller.dart';
import 'package:trufapp/app/services/auth/auth_services.dart';

class LoginController extends GetxController {
  final AuthService _authService = AuthService();

  final loginController = TextEditingController();
  final passwordController = TextEditingController();

  final isLoading = false.obs;

  /// "Lembrar e-mail": guarda no navegador o último e-mail que entrou com
  /// sucesso. A senha nunca é guardada.
  final lembrarEmail = true.obs;

  static const _chaveEmail = 'login_ultimo_email';
  static const _chaveLembrar = 'login_lembrar_email';

  @override
  void onInit() {
    super.onInit();
    _carregarEmailLembrado();
  }

  Future<void> _carregarEmailLembrado() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      lembrarEmail.value = prefs.getBool(_chaveLembrar) ?? true;
      final email = prefs.getString(_chaveEmail);
      if (lembrarEmail.value && email != null && loginController.text.isEmpty) {
        loginController.text = email;
      }
    } catch (_) {
      // Sem acesso ao armazenamento do navegador: só não preenche.
    }
  }

  void alternarLembrarEmail() => lembrarEmail.toggle();

  Future<void> _guardarEmail(String email) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_chaveLembrar, lembrarEmail.value);
      if (lembrarEmail.value) {
        await prefs.setString(_chaveEmail, email);
      } else {
        await prefs.remove(_chaveEmail);
      }
    } catch (_) {}
  }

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

      // Entrou: lembra (ou esquece) o e-mail, conforme a caixinha.
      await _guardarEmail(login.toLowerCase());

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
