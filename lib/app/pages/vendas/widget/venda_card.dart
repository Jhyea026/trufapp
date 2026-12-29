import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:trufapp/app/core/components/app_selo.dart';
import 'package:trufapp/app/core/components/app_status_etiqueta.dart';
import 'package:trufapp/app/core/components/selo_unidade.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/components/botao_primario.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/pages/vendas/models/venda_resumo.dart';
import 'package:trufapp/app/pages/vendas/widget/etiqueta_local.dart';
import 'package:trufapp/app/utils/data_hora.dart';
import 'package:trufapp/app/utils/moeda.dart';

/// Card de uma venda na lista:
///
///   [#37] João Henrique [302]        R$ 14,00
///   17:31 · 2 itens [Estab.]       [✓ Pix]
///   [ Marcar como pago ]          ← só pendente, se onMarcarPago existir
///
/// Cancelada: fica apagada, com o valor riscado.
class VendaCard extends StatelessWidget {
  final VendaResumo venda;

  /// Toque no card (abre o detalhe no Passo 5). Nulo = sem ação.
  final VoidCallback? onTap;

  /// Botão "Marcar como pago" (Passo 6). Nulo = botão escondido.
  final VoidCallback? onMarcarPago;

  const VendaCard({
    super.key,
    required this.venda,
    this.onTap,
    this.onMarcarPago,
  });

  @override
  Widget build(BuildContext context) {
    final cancelada = venda.cancelada;
    final corTexto = cancelada
        ? AppColors.darkMocha150
        : AppColors.darkMocha240;

    return Material(
      color: cancelada ? AppColors.darkMocha130 : AppColors.lightMocha30,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: cancelada ? AppColors.darkMocha140 : AppColors.darkMocha450,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 6,
            children: [
              Row(
                spacing: 8,
                children: [
                  AppSelo(texto: '#${venda.numeroExibir}', apagado: cancelada),
                  Expanded(
                    child: Row(
                      children: [
                        Flexible(
                          child: AppText(
                            text: venda.titulo,
                            fontSize: 16,
                            maxLines: 1,
                            fontWeight: AppFontsWeight.semiBold,
                            color: corTexto,
                          ),
                        ),
                        // Apartamento só com o número: o #37 já vem antes.
                        SeloUnidade(
                          unidade: venda.clienteUnidade,
                          curto: true,
                          apagado: cancelada,
                          margem: const EdgeInsets.only(left: 6),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    Moeda.formatar(venda.total),
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: corTexto,
                      decoration: cancelada ? TextDecoration.lineThrough : null,
                    ),
                  ),
                ],
              ),
              Row(
                spacing: 6,
                children: [
                  AppText(
                    text:
                        '${DataHora.hora(venda.criadoEm)} · ${venda.itensTexto}',
                    fontSize: 13,
                    color: AppColors.darkMocha150,
                  ),
                  EtiquetaLocal(local: venda.local, apagada: cancelada),
                  const Spacer(),
                  _status(),
                ],
              ),
              if (venda.pendente && onMarcarPago != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: SizedBox(
                    height: 40,
                    child: BotaoPrimario(
                      texto: 'Marcar como pago',
                      expandir: true,
                      onPressed: onMarcarPago,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _status() {
    if (venda.cancelada) {
      return const AppStatusEtiqueta(
        texto: 'Cancelada',
        tipo: StatusTipo.neutro,
        icone: LucideIcons.x,
      );
    }
    if (venda.pendente) {
      return const AppStatusEtiqueta(
        texto: 'Pendente',
        tipo: StatusTipo.alerta,
        icone: LucideIcons.clock,
      );
    }
    return AppStatusEtiqueta(
      texto: venda.metodoTexto,
      tipo: StatusTipo.sucesso,
      icone: LucideIcons.check,
    );
  }
}
