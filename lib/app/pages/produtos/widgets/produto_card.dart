import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/models/produto_model.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/pages/produtos/produtos_controller.dart';
import 'package:trufapp/app/utils/moeda.dart';

/// Card da vitrine de produtos (2 por linha no celular):
///
///   ┌──────────────┐
///   │ [zerado]     │  ← aviso de estoque sobre a foto
///   │    (foto)    │
///   ├──────────────┤
///   │ Trufa Maracujá   ← sempre 2 linhas; maior termina em "..."
///   │ (Trufas) (⭐ brinde)
///   │ R$ 5,00   🏪 12 · ✋ 3
///   └──────────────┘
///
/// Estoque pelo total (Estabelecimento + mão), com o número de
/// Configurações › Negócio › Estoque. Inativo: apagado, "Inativo" no
/// lugar do preço e do estoque.
class ProdutoCard extends StatelessWidget {
  final Produto produto;
  final VoidCallback onTap;

  const ProdutoCard({super.key, required this.produto, required this.onTap});

  static const _vermelhoFundo = Color(0xFFFBDADA);
  static const _vermelhoTexto = Color(0xFF8E2222);
  static const _laranjaFundo = Color(0xFFFFE5BD);
  static const _laranjaTexto = Color(0xFFC76105);

  @override
  Widget build(BuildContext context) {
    final p = produto;
    final total = ProdutosController.totalDe(p);
    final zerado = total <= 0;
    final baixo = !zerado && total <= ProdutosController.estoqueBaixo;
    final corEstoque = !p.ativo
        ? null
        : zerado
            ? _vermelhoTexto
            : (baixo ? _laranjaTexto : null);

    return Opacity(
      opacity: p.ativo ? 1 : 0.5,
      child: Material(
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.darkMocha420),
        ),
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              // FOTO + aviso de estoque
              AspectRatio(
                aspectRatio: 1.5,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _Foto(url: p.imagemUrl),
                    if (p.ativo && (zerado || baixo))
                      Positioned(
                        top: 6,
                        left: 6,
                        child: _Pilula(
                          texto: zerado ? 'zerado' : 'baixo',
                          fundo: zerado ? _vermelhoFundo : _laranjaFundo,
                          cor: zerado ? _vermelhoTexto : _laranjaTexto,
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(9, 8, 9, 9),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Espaço sempre de 2 linhas para o nome (todos os cards do
                    // mesmo tamanho). Quebra a linha; passou de 2, termina
                    // em "...". O texto invisível "A\nA" guarda a altura
                    // exata de 2 linhas na fonte do app.
                    Stack(
                      children: [
                        Opacity(
                          opacity: 0,
                          child: AppText(
                            text: 'A\nA',
                            fontSize: 14,
                            maxLines: 2,
                            fontWeight: AppFontsWeight.semiBold,
                            color: AppColors.darkMocha240,
                          ),
                        ),
                        AppText(
                          text: p.nomeCompleto,
                          fontSize: 14,
                          maxLines: 2,
                          fontWeight: AppFontsWeight.semiBold,
                          color: AppColors.darkMocha240,
                        ),
                      ],
                    ),
                    // Etiquetas numa linha só (também com altura fixa).
                    SizedBox(
                      height: 26,
                      child: Align(
                        alignment: Alignment.bottomLeft,
                        child: Row(
                          spacing: 4,
                          children: [
                            // Medida: "25 g", "200 ml"
                            if (p.medidaTexto case final medida?)
                              AppText(
                                text: medida,
                                fontSize: 11,
                                fontWeight: AppFontsWeight.semiBold,
                                color: AppColors.darkMocha150,
                              ),
                            if (p.categoriaNome case final categoria?)
                              Flexible(
                                child: _Pilula(
                                  texto: categoria,
                                  borda: AppColors.darkMocha420,
                                  encolher: true,
                                ),
                              ),
                            // Vale como brinde (tem meta de pontos).
                            if (p.pontosResgate != null)
                              const _Pilula(
                                texto: 'brinde',
                                icone: LucideIcons.star,
                                fundo: AppColors.darkMocha460,
                                cor: AppColors.lightMocha10,
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 7),
                    if (!p.ativo)
                      AppText(
                        text: 'Inativo',
                        fontSize: 13,
                        fontWeight: AppFontsWeight.semiBold,
                        color: AppColors.darkMocha150,
                      )
                    else
                      Row(
                        children: [
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: AppText(
                                text: Moeda.formatar(p.preco),
                                fontSize: 15,
                                fontWeight: AppFontsWeight.bold,
                                color: AppColors.darkMocha460,
                              ),
                            ),
                          ),
                          _Estoque(casa: p.estoqueCasa, mao: p.estoqueRua, cor: corEstoque),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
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
    final semFoto = Container(
      color: AppColors.darkMocha450,
      alignment: Alignment.center,
      child: const Icon(LucideIcons.image, size: 26, color: AppColors.lightMocha10),
    );
    final u = url;
    if (u == null) return semFoto;
    return Image.network(
      u,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => semFoto,
      loadingBuilder: (_, filho, progresso) => progresso == null ? filho : semFoto,
    );
  }
}

/// Etiqueta pequena em formato de pílula.
class _Pilula extends StatelessWidget {
  final String texto;
  final IconData? icone;
  final Color? fundo;
  final Color? borda;
  final Color cor;

  /// Pode encolher (com "...")? Só quando estiver dentro de um Flexible.
  final bool encolher;

  const _Pilula({
    required this.texto,
    this.icone,
    this.fundo,
    this.borda,
    this.cor = AppColors.darkMocha420,
    this.encolher = false,
  });

  @override
  Widget build(BuildContext context) {
    final textoWidget = AppText(
      text: texto,
      fontSize: 11,
      maxLines: 1,
      fontWeight: AppFontsWeight.semiBold,
      color: cor,
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: fundo,
        borderRadius: BorderRadius.circular(8),
        border: borda != null ? Border.all(color: borda!) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 3,
        children: [
          if (icone case final i?) Icon(i, size: 11, color: cor),
          if (encolher) Flexible(child: textoWidget) else textoWidget,
        ],
      ),
    );
  }
}

/// "🏪 12 · ✋ 3"
class _Estoque extends StatelessWidget {
  final int casa;
  final int mao;
  final Color? cor;

  const _Estoque({required this.casa, required this.mao, this.cor});

  @override
  Widget build(BuildContext context) {
    final c = cor ?? AppColors.darkMocha150;
    final peso = cor != null ? AppFontsWeight.bold : AppFontsWeight.regular;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 2,
      children: [
        Icon(LucideIcons.store, size: 13, color: c),
        AppText(text: '$casa', fontSize: 12, fontWeight: peso, color: c),
        AppText(text: ' · ', fontSize: 12, color: c),
        Icon(LucideIcons.hand_helping, size: 13, color: c),
        AppText(text: '$mao', fontSize: 12, fontWeight: peso, color: c),
      ],
    );
  }
}
