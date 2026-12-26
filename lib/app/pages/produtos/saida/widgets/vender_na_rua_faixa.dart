import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/pages/produtos/produtos_controller.dart';
import 'package:trufapp/app/pages/produtos/saida/abrir_saida_page.dart';
import 'package:trufapp/app/pages/produtos/saida/saida_andamento_page.dart';
import 'package:trufapp/app/utils/data_hora.dart';

/// Tela A · topo da aba Estoque:
///
///   Não liberado pelo admin e sem saída: nada aparece.
///   Sem saída:   [ 🚶 Vender na rua ]
///   Com saída:   ▓ Você está na rua                     › ▓
///                ▓ Desde 14:05 · 9 itens na mão           ▓
class VenderNaRuaFaixa extends StatelessWidget {
  final ProdutosController controller;
  const VenderNaRuaFaixa({super.key, required this.controller});

  Future<void> _abrir() async {
    final abriu = await Get.to<bool>(() => const AbrirSaidaPage());
    if (abriu == true) {
      await controller.carregarProdutos();
      final s = controller.minhaSaida.value;
      if (s != null) _andamento();
    }
  }

  Future<void> _andamento() async {
    final s = controller.minhaSaida.value;
    if (s == null) return;
    await Get.to<bool>(() => SaidaAndamentoPage(saida: s));
    // Recarrega sempre: a saída pode ter sido fechada.
    await controller.carregarProdutos();
  }

  @override
  Widget build(BuildContext context) {
    final s = controller.minhaSaida.value;

    // Só quem o admin liberou vê o botão. Com saída aberta, a faixa
    // aparece sempre (para conseguir fechar).
    if (s == null && !controller.podeVenderRua.value) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: s == null
          ? OutlinedButton.icon(
              onPressed: _abrir,
              icon: const Icon(LucideIcons.footprints, size: 18),
              label: const Text(
                'Vender na rua',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.darkMocha420,
                side: const BorderSide(color: AppColors.darkMocha420),
                padding: const EdgeInsets.symmetric(vertical: 13),
                minimumSize: const Size.fromHeight(46),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            )
          : Material(
              color: AppColors.darkMocha420,
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: _andamento,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 2,
                          children: [
                            AppText(
                              text: 'Você está na rua',
                              fontSize: 15,
                              fontWeight: AppFontsWeight.bold,
                              color: AppColors.lightMocha10,
                            ),
                            AppText(
                              text: 'Desde ${DataHora.hora(s.abertaEm)} · '
                                  '${s.itensNaMao} ${s.itensNaMao == 1 ? 'item' : 'itens'} na mão',
                              fontSize: 12,
                              color: AppColors.lightMocha30,
                            ),
                          ],
                        ),
                      ),
                      const Icon(LucideIcons.chevron_right, color: AppColors.lightMocha10),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
