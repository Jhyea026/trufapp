import 'package:easy_rich_text/easy_rich_text.dart';
import 'package:flutter/material.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/utils/text_style.dart';

class AppText extends StatelessWidget {
  final String text;
  final double fontSize;
  final String fontWeight;
  final Color color;
  final double? letterSpacing;
  final int? maxLines;
  final TextAlign? textAlign;
  final double? height;
  final TextDecoration? decoration;
  final Color? decorationColor;
  final TextOverflow? overflow;

  const AppText({
    super.key,
    required this.text,
    this.fontSize = 16,
    this.fontWeight = "regular",
    this.color = AppColors.lightMocha10,
    this.letterSpacing,
    this.textAlign,
    this.height,
    this.maxLines,
    this.decoration,
    this.overflow,
    this.decorationColor,
  });

  @override
  Widget build(BuildContext context) {
    final fonteResponsiva = FonteResponsiva(tamanhoFonte: fontSize);
    return Container(
      color: Colors.transparent,
      child: EasyRichText(
        text,
        textAlign: textAlign ?? TextAlign.start,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
        defaultStyle: textStyle(
          color: color,
          height: height,
          fontSize: fonteResponsiva.get(context),
          fontWeight: fontWeight,
          decoration: decoration,
          decorationColor: decorationColor,
          letterSpacing: letterSpacing,
        ),
        patternList: [
          //
          //#gfdgfgfgfgfgg#dsdsds
          //#gfdgdfgdfg#
          //dsdsdsd{Afttdfgdf65656dfdf}}fhgh{frgfgfg}dfd
          EasyRichTextPattern(
            targetString: '(\\*)(.*?)(\\*)',
            matchBuilder: (BuildContext? context, RegExpMatch? match) {
              return TextSpan(
                text: match![0]!.replaceAll('*', ''),
                style: textStyle(
                  fontWeight: "bold",
                  decorationColor: decorationColor,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Tamanho da fonte conforme a largura da tela.
/// Celular: 0.9 (como sempre foi). Tablet e desktop: tamanho normal (1.0).
/// Antes o desktop multiplicava por 1.5 e o tablet por 1.2, o que deixava
/// tudo gigante no computador.
class FonteResponsiva {
  final double tamanhoFonte;

  const FonteResponsiva({required this.tamanhoFonte});

  double get(BuildContext context) {
    final largura = MediaQuery.sizeOf(context).width;

    if (largura >= 768) {
      // tablet e desktop
      return tamanhoFonte;
    }

    return (tamanhoFonte * 0.9);
  }
}
