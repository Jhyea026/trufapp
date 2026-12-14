import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:trufapp/app/core/components/app_chips_filtro.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/components/forma_pagamento_card.dart';
import 'package:trufapp/app/core/models/forma_pagamento.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';

/// Escolha da forma de pagamento, igual em todas as telas:
///
///   [Pix]       [Dinheiro]
///   [Cartão]    [Pendente]      ← "Pendente" só com [mostrarPendente]
///   Tipo do cartão (Crédito) (Débito)   ← só com "Cartão" marcado
///
/// Não guarda a escolha: só mostra o que recebe e avisa os toques.
/// Usado na nova venda (passo Pagamento) e ao receber um fiado.
class SeletorFormaPagamento extends StatelessWidget {
  final FormaPagamento? selecionada;
  final TipoCartao? tipoCartao;
  final ValueChanged<FormaPagamento> onSelecionarForma;
  final ValueChanged<TipoCartao> onSelecionarTipoCartao;

  /// Mostra o cartão "Pendente". Falso ao receber um fiado (não faz
  /// sentido pagar com "pendente"); aí o "Cartão" ocupa a linha toda.
  final bool mostrarPendente;

  /// Falso deixa o "Pendente" apagado, com [textoPendenteBloqueado].
  final bool pendentePermitido;
  final String textoPendenteBloqueado;

  const SeletorFormaPagamento({
    super.key,
    required this.selecionada,
    required this.tipoCartao,
    required this.onSelecionarForma,
    required this.onSelecionarTipoCartao,
    this.mostrarPendente = true,
    this.pendentePermitido = true,
    this.textoPendenteBloqueado = 'Escolha um cliente',
  });

  @override
  Widget build(BuildContext context) {
    Widget card(FormaPagamento forma, IconData icone, String subtitulo,
        {bool habilitado = true}) {
      return Expanded(
        child: FormaPagamentoCard(
          icone: icone,
          titulo: forma.titulo,
          subtitulo: subtitulo,
          selecionado: selecionada == forma,
          habilitado: habilitado,
          onTap: () => onSelecionarForma(forma),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Column(
          spacing: 10,
          children: [
            Row(
              spacing: 10,
              children: [
                card(FormaPagamento.pix, LucideIcons.qr_code, 'Recebe na hora'),
                card(FormaPagamento.dinheiro, LucideIcons.banknote, 'Em espécie'),
              ],
            ),
            Row(
              spacing: 10,
              children: [
                card(FormaPagamento.cartao, LucideIcons.credit_card,
                    'Crédito ou débito'),
                if (mostrarPendente)
                  card(
                    FormaPagamento.pendente,
                    LucideIcons.clock,
                    pendentePermitido ? 'Receber depois' : textoPendenteBloqueado,
                    habilitado: pendentePermitido,
                  ),
              ],
            ),
          ],
        ),
        if (selecionada == FormaPagamento.cartao)
          Row(
            spacing: 12,
            children: [
              const AppText(
                text: 'Tipo do cartão',
                fontSize: 14,
                fontWeight: AppFontsWeight.semiBold,
                color: AppColors.darkMocha240,
              ),
              Expanded(
                child: AppChipsFiltro<TipoCartao>(
                  itens: TipoCartao.values,
                  selecionado: tipoCartao,
                  rotulo: (tipo) => tipo.titulo,
                  onSelecionar: onSelecionarTipoCartao,
                  padding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
      ],
    );
  }
}
