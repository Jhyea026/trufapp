import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/pages/nova_venda/comprovante_whatsapp.dart';
import 'package:trufapp/app/pages/vendas/paineis/cancelar_venda_dialogo.dart';
import 'package:trufapp/app/pages/vendas/paineis/marcar_pago_painel.dart';
import 'package:trufapp/app/pages/vendas_detalhes/models/venda_detalhe.dart';
import 'package:trufapp/app/services/vendas_service.dart';
import 'package:trufapp/app/utils/whatsapp.dart';

/// Estado da tela de detalhe de uma venda.
///
/// Abra assim (o controller nasce e morre junto com a tela):
///   VendaDetalhePage.abrir(idVenda);
class VendaDetalheController extends GetxController {
  final int idVenda;
  final VendasRepository _repository;

  VendaDetalheController(this.idVenda, {VendasRepository? repository})
    : _repository = repository ?? VendasRepository();

  final Rxn<VendaDetalhe> detalhe = Rxn<VendaDetalhe>();
  final RxBool carregando = true.obs;
  final RxnString erro = RxnString();

  @override
  void onInit() {
    super.onInit();
    carregar();
  }

  Future<void> carregar() async {
    carregando.value = true;
    erro.value = null;
    try {
      final resultado = await _repository.buscarDetalhe(idVenda);
      if (resultado == null) {
        erro.value = 'Venda não encontrada.';
      } else {
        detalhe.value = resultado;
      }
    } catch (_) {
      erro.value = 'Não foi possível carregar a venda.';
    } finally {
      carregando.value = false;
    }
  }

  /// Abre o WhatsApp do cliente com o comprovante (mesmo texto da venda
  /// finalizada). Venda sem cliente: abre para escolher o contato.
  /// Chamado direto no toque: os dados já estão carregados, então o
  /// Safari não bloqueia a abertura.
  Future<void> reenviarComprovante() async {
    final d = detalhe.value;
    if (d == null) return;
    final abriu = await WhatsApp.abrir(
      telefone: d.venda.clienteTelefone,
      texto: ComprovanteWhatsApp.texto(d.paraComprovante()),
    );
    if (!abriu) {
      _aviso(
        'Não foi possível abrir o WhatsApp',
        'Confira se o WhatsApp está instalado e tente de novo.',
      );
    }
  }

  /// Abre o painel de receber. Se pagou: recarrega a venda (agora paga)
  /// e oferece enviar o comprovante.
  Future<void> marcarComoPago() async {
    final d = detalhe.value;
    if (d == null) return;
    final pagou = await MarcarPagoPainel.abrir(d.venda);
    if (!pagou) return;

    await carregar();
    final atualizado = detalhe.value;
    if (atualizado != null && atualizado.venda.pago) {
      await MarcarPagoPainel.oferecerComprovante(atualizado);
    }
  }

  /// Abre a confirmação de cancelamento. Se cancelou: recarrega a
  /// venda (agora cancelada, com data e motivo) e avisa.
  Future<void> cancelarVenda() async {
    final d = detalhe.value;
    if (d == null) return;
    final cancelou = await CancelarVendaDialogo.abrir(d);
    if (!cancelou) return;

    await carregar();
    _aviso('Venda cancelada', 'O estoque e os pontos já foram acertados.');
  }

  void _aviso(String titulo, String mensagem) => Get.snackbar(
    titulo,
    mensagem,
    snackPosition: SnackPosition.BOTTOM,
    margin: const EdgeInsets.all(16),
  );
}
