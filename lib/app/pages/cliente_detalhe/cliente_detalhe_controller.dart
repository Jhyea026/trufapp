import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/components/botao_secundario.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/core/models/cliente_venda.dart';
import 'package:trufapp/app/pages/cliente_detalhe/cliente_brinde/cliente_brindes_page.dart';
import 'package:trufapp/app/pages/cliente_detalhe/cliente_brinde/mensagens_brinde.dart';
import 'package:trufapp/app/pages/cliente_detalhe/cliente_brinde/resgatar_brinde_page.dart';
import 'package:trufapp/app/pages/cliente_detalhe/cliente_historico/cliente_historico_page.dart';
import 'package:trufapp/app/pages/cliente_detalhe/models/brinde_retirado.dart';
import 'package:trufapp/app/pages/cliente_detalhe/models/venda_aberta.dart';
import 'package:trufapp/app/pages/cliente_detalhe/paineis/editar_cliente_painel.dart';
import 'package:trufapp/app/pages/cliente_detalhe/paineis/receber_tudo_painel.dart';
import 'package:trufapp/app/pages/clientes/models/cliente_resumo.dart';
import 'package:trufapp/app/pages/nova_venda/nova_venda.dart';
import 'package:trufapp/app/services/clientes_service.dart';
import 'package:trufapp/app/services/eventos_venda.dart';
import 'package:trufapp/app/utils/whatsapp.dart';

/// Estado do detalhe de um cliente (a "ficha": dados, pontos, valores a
/// receber e resumo de compras). O histórico e os brindes ficam em telas
/// próprias, abertas só quando o usuário pede.
///
/// Abra assim (a tela cria e apaga este controller):
///   ClienteDetalhePage.abrir(idCliente);
class ClienteDetalheController extends GetxController {
  final int idCliente;
  final ClientesRepository _repository;

  ClienteDetalheController(this.idCliente, {ClientesRepository? repository})
    : _repository = repository ?? ClientesRepository();

  final Rxn<ClienteResumo> cliente = Rxn<ClienteResumo>();

  /// O brinde mais recente (linha "Último brinde" no bloco de Pontos).
  final Rxn<BrindeRetirado> ultimoBrinde = Rxn<BrindeRetirado>();

  /// Todas as vendas em aberto (inclui as da mão, marcadas).
  final RxList<VendaAberta> emAberto = <VendaAberta>[].obs;

  final RxBool carregando = true.obs;
  final RxnString erro = RxnString();

  /// Escuta o aviso "algo mudou" (venda, pagamento, brinde, cliente).
  late final Worker _escuta;

  @override
  void onInit() {
    super.onInit();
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
    super.onClose();
  }

  /// Busca o cliente, o último brinde (só 1 registro) e as vendas em aberto.
  Future<void> carregar() async {
    carregando.value = true;
    erro.value = null;
    try {
      final r = await Future.wait<dynamic>([
        _repository.buscarCliente(idCliente),
        _repository.buscarBrindes(idCliente, limite: 1),
        _repository.buscarEmAberto(idCliente),
      ]);
      final c = r[0] as ClienteResumo?;
      if (c == null) {
        erro.value = 'Cliente não encontrado.';
        return;
      }
      cliente.value = c;
      final brindes = r[1] as List<BrindeRetirado>;
      ultimoBrinde.value = brindes.isEmpty ? null : brindes.first;
      emAberto.assignAll(r[2] as List<VendaAberta>);
    } catch (_) {
      erro.value = 'Não foi possível carregar o cliente.';
    } finally {
      carregando.value = false;
    }
  }

  String get _nome => cliente.value?.nome ?? '';

  /// "Ver histórico de compras". Ao voltar, recarrega (uma venda pode ter
  /// sido paga ou cancelada lá dentro).
  Future<void> verHistorico() async {
    await ClienteHistoricoPage.abrir(idCliente: idCliente, nome: _nome);
    carregar();
  }

  /// "ver todos" os brindes retirados.
  Future<void> verBrindes() async {
    await ClienteBrindesPage.abrir(idCliente: idCliente, nome: _nome);
    carregar();
  }

  /// Abre a conversa do cliente no WhatsApp (sem mensagem pronta).
  Future<void> abrirWhatsApp() async {
    final telefone = cliente.value?.telefone;
    if (telefone == null || telefone.isEmpty) return;
    final abriu = await WhatsApp.abrir(
      telefone: telefone,
      ddi: cliente.value?.ddi,
      texto: '',
    );
    if (!abriu) {
      _aviso(
        'Não foi possível abrir o WhatsApp',
        'Confira se o WhatsApp está instalado e tente de novo.',
      );
    }
  }

  /// Nova venda já com este cliente escolhido.
  Future<void> novaVenda() async {
    final c = cliente.value;
    if (c == null) return;
    await Get.to(
      () => NovaVendaPage(
        clienteInicial: ClienteVenda(
          id: c.id,
          nome: c.nome,
          unidade: c.unidade,
          telefone: c.telefone,
          ddi: c.ddi,
          saldoPontos: c.saldoPontos,
        ),
      ),
    );
    carregar();
  }

  /// Há alguma venda em aberto que o usuário pode receber agora?
  bool get podeReceber => emAberto.any((v) => v.podeAbrir);

  /// "Receber tudo": painel de pagamento; depois oferece o recibo.
  Future<void> receberTudo() async {
    final c = cliente.value;
    if (c == null || !podeReceber) {
      _aviso('Vendas da mão', 'Ligue o modo mão para receber.');
      return;
    }
    final r = await ReceberTudoPainel.abrir(
      idCliente: idCliente,
      nomeCliente: c.nome,
      abertas: emAberto.toList(),
    );
    if (r == null) return;
    await carregar();
    if (r.pagas.isEmpty) return;
    await _oferecerWhatsApp(
      titulo: 'Pagamento registrado',
      pergunta: 'Quer enviar o recibo para ${c.nome}?',
      botao: 'Enviar recibo',
      texto: MensagensCliente.recibo(
        nomeCliente: c.nome,
        pagas: r.pagas,
        formaPagamento: r.forma,
      ),
    );
  }

  /// "Cobrar": abre o WhatsApp com a mensagem pronta (todas as vendas em
  /// aberto, inclusive as da mão).
  Future<void> cobrar() async {
    final c = cliente.value;
    if (c == null || emAberto.isEmpty) return;
    final abriu = await WhatsApp.abrir(
      telefone: c.telefone,
      ddi: c.ddi,
      texto: MensagensCliente.cobranca(c.nome, emAberto.toList()),
    );
    if (!abriu) {
      _aviso(
        'Não foi possível abrir o WhatsApp',
        'Confira se o WhatsApp está instalado e tente de novo.',
      );
    }
  }

  /// "Resgatar brinde": tela dos brindes disponíveis. Recarrega ao voltar.
  Future<void> resgatarBrinde() async {
    final c = cliente.value;
    if (c == null) return;
    final resgatou = await ResgatarBrindePage.abrir(
      idCliente: idCliente,
      nomeCliente: c.nome,
      saldo: c.saldoPontos,
      telefoneCliente: c.telefone,
      ddiCliente: c.ddi,
    );
    if (resgatou) carregar();
  }

  /// Pergunta se quer mandar uma mensagem; o WhatsApp abre direto no
  /// toque do botão (o Safari bloqueia se esperar algo antes).
  Future<void> _oferecerWhatsApp({
    required String titulo,
    required String pergunta,
    required String botao,
    required String texto,
  }) {
    final telefone = cliente.value?.telefone;
    final ddi = cliente.value?.ddi;
    return Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.lightMocha10,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: AppText(
          text: titulo,
          fontSize: 19,
          fontWeight: AppFontsWeight.bold,
          color: AppColors.darkMocha240,
        ),
        content: AppText(
          text: pergunta,
          fontSize: 15,
          color: AppColors.darkMocha150,
        ),
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        actions: [
          Column(
            spacing: 6,
            children: [
              BotaoSecundario(
                texto: botao,
                icone: LucideIcons.message_circle,
                expandir: true,
                onPressed: () {
                  Get.back();
                  WhatsApp.abrir(telefone: telefone, ddi: ddi, texto: texto);
                },
              ),
              TextButton(
                onPressed: () => Get.back(),
                child: const AppText(
                  text: 'Agora não',
                  fontSize: 15,
                  fontWeight: AppFontsWeight.semiBold,
                  color: AppColors.darkMocha420,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Lápis do topo: editar (ou desativar) o cliente.
  Future<void> editar() async {
    final c = cliente.value;
    if (c == null) return;
    final r = await EditarClientePainel.abrir(c);
    if (r == ResultadoEdicao.desativado) {
      Get.back(); // o cliente sumiu: volta para a lista
      _aviso('Cliente desativado', '${c.nome} não aparece mais nas listas.');
    } else if (r == ResultadoEdicao.salvo) {
      carregar();
    }
  }

  void _aviso(String titulo, String mensagem) => Get.snackbar(
    titulo,
    mensagem,
    snackPosition: SnackPosition.BOTTOM,
    margin: const EdgeInsets.all(16),
  );
}
