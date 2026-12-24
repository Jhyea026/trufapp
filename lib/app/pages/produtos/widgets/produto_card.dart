import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:trufapp/app/core/components/appCard.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/components/etiqueta.dart';
import 'package:trufapp/app/core/models/produto_model.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/pages/produtos/produtos_controller.dart';
import 'package:trufapp/app/utils/moeda.dart';

/// Card da lista de produtos (tela 1 do modelo):
///
///   [foto]  Trufa Maracujá                R$ 5,00
///           (Trufas)                  🏪 12 · ✋ 3
///
/// Estoque do Estabelecimento: vermelho no 0, laranja até 3.
/// Produto inativo: apagado, com "Inativo" no lugar do preço.
class ProdutoCard extends StatelessWidget {
  final Produto produto;
  final VoidCallback onTap;

  const ProdutoCard({super.key, required this.produto, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = produto;
    return Opacity(
      opacity: p.ativo ? 1 : 0.5,
      child: Appcard(
        onTap: onTap,
        filho: Row(
          spacing: 12,
          children: [
            _Foto(url: p.imagemUrl),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: [
                  Row(
                    spacing: 8,
                    children: [
                      Expanded(
                        child: AppText(
                          text: p.nomeCompleto,
                          color: AppColors.darkMocha240,
                          fontSize: 16,
                          maxLines: 1,
                          fontWeight: AppFontsWeight.semiBold,
                        ),
                      ),
                      AppText(
                        text: p.ativo ? Moeda.formatar(p.preco) : 'Inativo',
                        color: p.ativo
                            ? AppColors.darkMocha240
                            : AppColors.darkMocha150,
                        fontSize: p.ativo ? 16 : 13,
                        fontWeight: AppFontsWeight.semiBold,
                      ),
                    ],
                  ),
                  if (p.ativo)
                    Row(
                      children: [
                        if (p.categoriaNome != null)
                          Etiqueta(texto: p.categoriaNome!),
                        const Spacer(),
                        _Numero(
                          icone: LucideIcons.store,
                          valor: p.estoqueCasa,
                          cor: ProdutosController.corEstoque(p.estoqueCasa),
                        ),
                        AppText(
                          text: '  ·  ',
                          fontSize: 13,
                          color: AppColors.darkMocha150,
                        ),
                        _Numero(
                          icone: LucideIcons.hand_helping,
                          valor: p.estoqueRua,
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Foto extends StatelessWidget {
  final String? url;
  const _Foto({this.url});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: AppColors.darkMocha450,
        borderRadius: BorderRadius.circular(10),
        image: url != null
            ? DecorationImage(image: NetworkImage(url!), fit: BoxFit.cover)
            : null,
      ),
      child: url == null
          ? const Icon(LucideIcons.image, size: 20, color: AppColors.lightMocha10)
          : null,
    );
  }
}

class _Numero extends StatelessWidget {
  final IconData icone;
  final int valor;
  final Color? cor;
  const _Numero({required this.icone, required this.valor, this.cor});

  @override
  Widget build(BuildContext context) {
    final c = cor ?? AppColors.darkMocha240;
    return Row(
      spacing: 3,
      children: [
        Icon(icone, size: 15, color: c),
        AppText(
          text: '$valor',
          fontSize: 14,
          fontWeight: cor != null ? AppFontsWeight.bold : AppFontsWeight.regular,
          color: c,
        ),
      ],
    );
  }
}
