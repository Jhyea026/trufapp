import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/core/components/app_resumo_card.dart';
import 'package:trufapp/app/core/components/app_status_etiqueta.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/components/botao_primario.dart';
import 'package:trufapp/app/core/components/botao_secundario.dart';
import 'package:trufapp/app/core/models/venda_registrada.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/pages/cliente_detalhe/widgets/atalho_resgate_brinde.dart';
import 'package:trufapp/app/pages/nova_venda/comprovante_whatsapp.dart';
import 'package:trufapp/app/pages/nova_venda/nova_venda.dart';
import 'package:trufapp/app/utils/data_hora.dart';
import 'package:trufapp/app/utils/moeda.dart';
import 'package:trufapp/app/utils/whatsapp.dart';

/// Tela mostrada logo depois de salvar a venda.
///
///            ( ✓ )
///       Venda finalizada
///           R$ 14,00
///        [ Pago · Pix ]
///   [ comprovante ]
///   [ Nova venda ]
///   [ Enviar comprovante ]
///      Voltar ao início
///
/// Não tem controller: só mostra a VendaRegistrada que recebe.
/// Ela substitui a nova venda (Get.off), então o "voltar" do celular
/// leva direto para o início.
class VendaFinalizadaPage extends StatelessWidget {
  final VendaRegistrada venda;

  const VendaFinalizadaPage({super.key, required this.venda});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightMocha10,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 40, 20, 24),
                child: Column(
                  spacing: 12,
                  children: [
                    _Selo(pago: venda.pago),
                    const SizedBox(height: 4),
                    AppText(
                      text: venda.pago ? 'Venda finalizada' : 'Venda pendente',
                      fontSize: 24,
                      fontWeight: AppFontsWeight.bold,
                      color: AppColors.darkMocha240,
                      textAlign: TextAlign.center,
                    ),
                    AppText(
                      text: Moeda.formatar(venda.total),
                      fontSize: 36,
                      fontWeight: AppFontsWeight.bold,
                      color: AppColors.darkMocha420,
                    ),
                    venda.pago
                        ? AppStatusEtiqueta(
                            texto: 'Pago · ${venda.formaPagamento}',
                            tipo: StatusTipo.sucesso,
                            icone: LucideIcons.check,
                          )
                        : AppStatusEtiqueta(
                            texto:
                                'Pendente · receber de ${venda.cliente ?? 'cliente'}',
                            tipo: StatusTipo.alerta,
                            icone: LucideIcons.clock,
                          ),
                    const SizedBox(height: 8),
                    AppResumoCard(secoes: _comprovante()),
                    const SizedBox(height: 12),
                    AtalhoResgateBrinde(
                      idCliente: venda.idCliente,
                      nomeCliente: venda.cliente,
                      telefoneCliente: venda.telefoneCliente,
                      ddiCliente: venda.ddiCliente,
                      saldo: venda.saldoPontos,
                      meta: venda.metaPontos,
                      idVenda: venda.id,
                    ),
                  ],
                ),
              ),
            ),
            _Acoes(venda: venda),
          ],
        ),
      ),
    );
  }

  /// Blocos do comprovante: dados da venda, itens e valores.
  List<List<ResumoLinha>> _comprovante() {
    final f = Moeda.formatar;

    return [
      [
        ResumoLinha('Venda nº', '${venda.numeroExibir}'),
        ResumoLinha('Data', DataHora.formatar(venda.data)),
        ResumoLinha('Cliente', venda.cliente ?? 'Sem cliente'),
        ResumoLinha('Saiu de', venda.local),
        ResumoLinha('Pagamento', venda.formaPagamento),
      ],
      [
        for (final item in venda.itens)
          ResumoLinha('${item.quantidade}x ${item.nome}', f(item.total)),
      ],
      [
        if (venda.desconto > 0) ...[
          ResumoLinha('Subtotal', f(venda.subtotal)),
          ResumoLinha('Desconto', '- ${f(venda.desconto)}'),
        ],
        ResumoLinha(
          venda.pago ? 'Total' : 'Total a receber',
          f(venda.total),
          destaque: true,
        ),
        if (venda.taxaValor > 0) ...[
          ResumoLinha(
            'Taxa do cartão',
            '- ${f(venda.taxaValor)}',
            corValor: AppColors.secondary500,
          ),
          ResumoLinha('Você recebe', f(venda.valorLiquido)),
        ],
      ],
    ];
  }
}

/// Círculo no topo: verde com "check" (paga) ou laranja com relógio (fiado).
class _Selo extends StatelessWidget {
  final bool pago;

  const _Selo({required this.pago});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 88,
      height: 88,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: pago ? const Color(0xFFDBF5E3) : const Color(0xFFFFE5BD),
      ),
      child: Icon(
        pago ? LucideIcons.check : LucideIcons.clock,
        size: 44,
        color: pago ? const Color(0xFF218C4D) : const Color(0xFFC76105),
      ),
    );
  }
}

/// Botões do rodapé.
class _Acoes extends StatelessWidget {
  final VendaRegistrada venda;

  const _Acoes({required this.venda});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [
          BotaoPrimario(
            texto: 'Nova venda',
            expandir: true,
            // Substitui esta tela por uma venda nova e vazia.
            onPressed: () => Get.off(() => const NovaVendaPage()),
          ),
          BotaoSecundario(
            texto: 'Enviar comprovante',
            icone: LucideIcons.send,
            expandir: true,
            onPressed: _enviarComprovante,
          ),
          TextButton(
            // Esta tela substituiu a nova venda: voltar leva ao início.
            onPressed: () => Get.back(),
            child: const AppText(
              text: 'Voltar ao início',
              fontSize: 16,
              fontWeight: AppFontsWeight.semiBold,
              color: AppColors.darkMocha420,
            ),
          ),
        ],
      ),
    );
  }

  /// Abre o WhatsApp do cliente com o comprovante escrito.
  /// Venda sem cliente: abre o WhatsApp para escolher o contato.
  Future<void> _enviarComprovante() async {
    final abriu = await WhatsApp.abrir(
      telefone: venda.telefoneCliente,
      ddi: venda.ddiCliente,
      texto: ComprovanteWhatsApp.texto(venda),
    );
    if (!abriu) {
      Get.snackbar(
        'Não foi possível abrir o WhatsApp',
        'Confira se o WhatsApp está instalado e tente de novo.',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    }
  }
}
