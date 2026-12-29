import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/pages/cliente_detalhe/models/compras_do_cliente.dart';
import 'package:trufapp/app/utils/data_hora.dart';
import 'package:trufapp/app/utils/moeda.dart';

/// Uma compra em linha única (histórico do cliente):
///
///   ● 15/12 · 14:02   #41 🔒               R$ 14,00
///
/// Pontinho: verde = paga, laranja = pendente, cinza = cancelada.
/// Cadeado: venda da mão com o modo mão desligado (não abre).
class CompraLinha extends StatelessWidget {
  final CompraCliente compra;
  final VoidCallback? onTap;

  const CompraLinha({super.key, required this.compra, this.onTap});

  static const corPaga = Color(0xFF1D9E75);
  static const corPendente = Color(0xFFC76105);
  static const corCancelada = Color(0xFFB3B3B3);

  @override
  Widget build(BuildContext context) {
    final c = compra;
    final cor = c.cancelada
        ? corCancelada
        : c.pendente
        ? corPendente
        : corPaga;
    final corTexto = c.cancelada
        ? AppColors.darkMocha150
        : AppColors.darkMocha240;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          spacing: 10,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: cor, shape: BoxShape.circle),
            ),
            AppText(
              text:
                  '${DataHora.diaMes(c.criadoEm)} · ${DataHora.hora(c.criadoEm)}',
              fontSize: 13,
              color: AppColors.darkMocha150,
            ),
            AppText(
              text: '#${c.numeroExibir}',
              fontSize: 14,
              fontWeight: AppFontsWeight.semiBold,
              color: corTexto,
            ),
            if (!c.podeAbrir)
              const Icon(
                LucideIcons.lock,
                size: 13,
                color: AppColors.darkMocha150,
              ),
            const Spacer(),
            Text(
              Moeda.formatar(c.total),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: corTexto,
                decoration: c.cancelada ? TextDecoration.lineThrough : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
