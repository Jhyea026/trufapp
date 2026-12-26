import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trufapp/app/core/models/cliente.dart';
import 'package:trufapp/app/services/cliente_service.dart';
import 'package:trufapp/app/utils/paises.dart';
import 'package:trufapp/app/utils/telefone.dart';

/// Estado e regras do formulário "Novo cliente".
///
/// O painel (BtsNovoCliente) só desenha os campos; quem lê, valida e
/// grava é este controller.
class NovoClienteController extends GetxController {
  final ClienteRepository _repository = ClienteRepository();

  final nomeController = TextEditingController();
  final unidadeController = TextEditingController();
  final apelidoController = TextEditingController();
  final enderecoController = TextEditingController();
  final telefoneController = TextEditingController();
  final observacaoController = TextEditingController();

  /// País do telefone (começa no Brasil, +55).
  final Rx<Pais> pais = Paises.brasil.obs;

  /// Enquanto grava no banco. Bloqueia o botão contra toque duplo.
  final RxBool salvando = false.obs;

  /// Mensagens de erro de cada campo e geral. Nulo = sem erro.
  final RxnString erroNome = RxnString();
  final RxnString erroTelefone = RxnString();
  final RxnString erroGeral = RxnString();

  /// Cliente que já usa o telefone digitado. Nulo = telefone livre.
  /// Permite oferecer o atalho "Usar Fulano".
  final Rx<Cliente?> clienteExistente = Rx<Cliente?>(null);

  Timer? _esperaTelefone;
  String _ultimoTelefoneConferido = '';

  void limparErroNome() => erroNome.value = null;

  /// Trocou o país: o campo já foi limpo; reconfere do zero.
  void aoMudarPais(Pais novo) {
    pais.value = novo;
    aoMudarTelefone();
  }

  bool _completo(String digitos) => Telefone.erro(pais.value, digitos) == null;

  /// Chamado a cada tecla no telefone. Quando o número fica completo,
  /// confere no banco (300 ms depois da última tecla) se já é de alguém.
  void aoMudarTelefone() {
    erroTelefone.value = null;
    clienteExistente.value = null;
    _esperaTelefone?.cancel();

    final digitos = Telefone.apenasDigitos(telefoneController.text);
    if (!_completo(digitos)) {
      _ultimoTelefoneConferido = '';
      return;
    }

    _esperaTelefone = Timer(
      const Duration(milliseconds: 300),
      () => _conferirTelefone(digitos),
    );
  }

  Future<void> _conferirTelefone(String digitos) async {
    final ddi = pais.value.ddi;
    _ultimoTelefoneConferido = '$ddi$digitos';
    try {
      final existente = await _repository.buscarPorTelefone(digitos, ddi: ddi);
      // A pessoa pode ter mudado o número enquanto a consulta rodava.
      if (Telefone.apenasDigitos(telefoneController.text) != digitos || pais.value.ddi != ddi) return;
      _marcarTelefoneEmUso(existente);
    } catch (_) {
      // Sem conexão agora: a conferência é refeita ao salvar.
      _ultimoTelefoneConferido = '';
    }
  }

  void _marcarTelefoneEmUso(Cliente? existente) {
    clienteExistente.value = existente;
    erroTelefone.value = existente == null
        ? null
        : 'Esse telefone já é do cliente ${existente.nome}';
  }

  /// Confere os campos. Devolve verdadeiro se pode salvar.
  bool _validar() {
    erroNome.value = null;
    erroGeral.value = null;

    if (nomeController.text.trim().length < 2) {
      erroNome.value = 'Digite o nome do cliente';
    }

    final digitos = Telefone.apenasDigitos(telefoneController.text);
    if (digitos.isEmpty) {
      erroTelefone.value = 'Digite o telefone do cliente';
    } else {
      final erro = Telefone.erro(pais.value, digitos);
      if (erro != null) erroTelefone.value = erro;
    }

    return erroNome.value == null && erroTelefone.value == null;
  }

  /// Valida, confere telefone repetido e grava.
  /// Devolve o cliente criado, ou nulo se não salvou.
  Future<Cliente?> salvar() async {
    if (salvando.value) return null; // toque duplo
    if (!_validar()) return null;

    salvando.value = true;
    try {
      final telefone = Telefone.apenasDigitos(telefoneController.text);
      final ddi = pais.value.ddi;

      // Confere de novo, a menos que já tenha conferido esse número.
      if ('$ddi$telefone' != _ultimoTelefoneConferido) {
        _ultimoTelefoneConferido = '$ddi$telefone';
        _marcarTelefoneEmUso(await _repository.buscarPorTelefone(telefone, ddi: ddi));
      }
      if (clienteExistente.value != null) return null;

      return await _repository.criar(
        nome: nomeController.text,
        unidade: unidadeController.text,
        apelido: apelidoController.text,
        telefone: telefone,
        ddi: ddi,
        endereco: enderecoController.text,
        observacao: observacaoController.text,
      );
    } on PostgrestException catch (e) {
      // 23505 = a trava de telefone único do banco recusou
      // (outra pessoa cadastrou o mesmo número no mesmo instante).
      if (e.code == '23505') {
        erroTelefone.value = 'Esse telefone já está cadastrado';
      } else {
        erroGeral.value =
            'Não foi possível cadastrar o cliente. Tente de novo.';
      }
      return null;
    } catch (_) {
      erroGeral.value =
          'Não foi possível cadastrar o cliente. Confira a conexão e tente de novo.';
      return null;
    } finally {
      salvando.value = false;
    }
  }

  @override
  void onClose() {
    _esperaTelefone?.cancel();
    nomeController.dispose();
    unidadeController.dispose();
    apelidoController.dispose();
    enderecoController.dispose();
    telefoneController.dispose();
    observacaoController.dispose();
    super.onClose();
  }
}
