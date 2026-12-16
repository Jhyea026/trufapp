import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/services/clientes_service.dart';
import 'package:trufapp/app/pages/clientes/models/cliente_resumo.dart';
import 'package:trufapp/app/pages/clientes/models/filtro_cliente.dart';
import 'package:trufapp/app/services/eventos_venda.dart';

/// Estado da aba Clientes: lista, busca e filtros.
class ClientesController extends GetxController {
  final ClientesRepository _repository = ClientesRepository();

  final RxList<ClienteResumo> clientes = <ClienteResumo>[].obs;
  final RxBool carregando = false.obs;
  final RxnString erro = RxnString();

  /// Texto da busca (nome, apelido ou telefone).
  final buscaController = TextEditingController();
  final RxString busca = ''.obs;

  /// Filtro escolhido nos chips.
  final Rx<FiltroCliente> filtro = FiltroCliente.todos.obs;

  void selecionarFiltro(FiltroCliente novo) => filtro.value = novo;

  /// Conta as buscas, para ignorar uma resposta antiga que chegue depois
  /// de uma mais nova.
  int _buscaAtual = 0;

  /// Escuta o aviso "algo mudou" (venda, pagamento, brinde, cliente).
  late final Worker _escuta;

  @override
  void onInit() {
    super.onInit();
    buscaController.addListener(() => busca.value = buscaController.text);
    // Vários avisos seguidos viram uma recarga só.
    _escuta = debounce(
      EventosVenda.to.versao,
      (_) => carregar(),
      time: const Duration(milliseconds: 300),
    );
    carregar();
  }

  @override
  void onClose() {
    _escuta.dispose();
    buscaController.dispose();
    super.onClose();
  }

  Future<void> carregar() async {
    final id = ++_buscaAtual;
    carregando.value = true;
    erro.value = null;
    try {
      final lista = await _repository.buscarClientes();
      if (id != _buscaAtual) return;
      clientes.assignAll(lista);
    } catch (_) {
      if (id != _buscaAtual) return;
      erro.value = 'Não foi possível carregar os clientes.';
    } finally {
      if (id == _buscaAtual) carregando.value = false;
    }
  }

  /// Clientes que combinam com a busca (antes do filtro).
  List<ClienteResumo> get _daBusca =>
      clientes.where((c) => c.combinaCom(busca.value)).toList();

  /// Clientes da busca + filtro, na ordem do filtro. A ordenação é
  /// estável: empates continuam em ordem de nome.
  List<ClienteResumo> get clientesFiltrados {
    final f = filtro.value;
    final lista = _daBusca.where(f.aceita).toList();
    if (f == FiltroCliente.todos) return lista;
    final comIndice = lista.asMap().entries.toList()
      ..sort((a, b) {
        final r = f.comparar(a.value, b.value);
        return r != 0 ? r : a.key.compareTo(b.key);
      });
    return [for (final e in comIndice) e.value];
  }

  String get mensagemVazia {
    if (busca.value.trim().isNotEmpty) return 'Nenhum cliente encontrado';
    return switch (filtro.value) {
      FiltroCliente.todos => 'Nenhum cliente cadastrado',
      FiltroCliente.aReceber => 'Nenhum cliente com valores a receber',
      FiltroCliente.brinde => 'Nenhum cliente com brinde disponível',
      FiltroCliente.sumidos =>
        'Ninguém sem comprar há ${FiltroCliente.diasSumido} dias ou mais',
    };
  }
}
