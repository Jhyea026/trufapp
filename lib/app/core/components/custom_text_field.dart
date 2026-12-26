import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/utils/text_style.dart';

class CustomTextField extends StatefulWidget {
  final String hintText;
  final TextEditingController controller;
  final VoidCallback? onChanged;
  final double? width, height;
  final BorderRadius? borderRadius;
  final Widget Function(bool hasFocus)? prefixBuilder; // <-- mudou aqui
  final Color? borderColor, colorHint, textColor, focusBorderColor, cursorColor;
  final bool obscure;

  // Parâmetros opcionais. Sem eles, o campo fica igual ao de antes.

  /// Cor de fundo do campo. Nulo = transparente.
  final Color? fillColor;

  /// Tamanho da fonte do texto e da dica. Nulo = texto em 18 e dica no padrão.
  final double? fontSize;

  /// Peso da fonte do texto digitado. Nulo = light.
  final String? fontWeight;

  /// Tipo de teclado (busca, número, telefone...). Nulo = teclado normal.
  final TextInputType? keyboardType;

  /// Mostra um "x" à direita para apagar o texto. Padrão = não mostra.
  final bool mostrarLimpar;

  /// Máscaras aplicadas enquanto digita (ex.: MoedaInputFormatter).
  /// Nulo = sem máscara.
  final List<TextInputFormatter>? inputFormatters;

  /// Espessura da borda quando o campo não está em foco. Nulo = 1.
  final double? borderWidth;

  /// Abre já com o cursor no campo. Padrão = não.
  final bool autofocus;

  /// Maiúsculas automáticas (ex.: TextCapitalization.words para nomes).
  final TextCapitalization textCapitalization;

  /// Botão de ação do teclado (ex.: next = pula para o próximo campo).
  final TextInputAction? textInputAction;

  /// Chamado quando a pessoa toca no botão de ação do teclado.
  final ValueChanged<String>? onSubmitted;

  /// Em campos de senha ([obscure] = true), mostra o olho à direita para
  /// ver ou esconder o que foi digitado. Padrão = mostra. Passe false para
  /// um campo de senha sem o olho.
  final bool mostrarVerSenha;

  const CustomTextField({
    super.key,
    required this.hintText,
    required this.controller,
    this.onChanged,
    this.width,
    this.height,
    this.prefixBuilder, // <-- mudou aqui
    this.borderColor,
    this.obscure = false,
    this.colorHint,
    this.borderRadius,
    this.textColor,
    this.focusBorderColor,
    this.cursorColor,
    this.fillColor,
    this.fontSize,
    this.fontWeight,
    this.keyboardType,
    this.mostrarLimpar = false,
    this.inputFormatters,
    this.borderWidth,
    this.autofocus = false,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction,
    this.onSubmitted,
    this.mostrarVerSenha = true,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  late final FocusNode _focusNode;

  /// Senha visível? Começa escondida.
  bool _verSenha = false;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    setState(() {}); // rebuild pra repintar o prefix quando o foco mudar
  }

  void _limpar() {
    widget.controller.clear();
    widget.onChanged?.call();
    setState(() {}); // esconde o "x" depois de limpar
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final temTexto = widget.controller.text.isNotEmpty;

    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      width: widget.width,
      height: widget.height ?? 56,
      child: TextField(
        controller: widget.controller,
        focusNode: _focusNode, // <-- conecta o FocusNode
        onChanged: (value) {
          widget.onChanged?.call();
          // Só redesenha se precisar mostrar ou esconder o "x".
          if (widget.mostrarLimpar) setState(() {});
        },
        cursorColor: widget.cursorColor ?? AppColors.lightMocha10,
        obscureText: widget.obscure && !_verSenha,
        keyboardType: widget.keyboardType,
        inputFormatters: widget.inputFormatters,
        autofocus: widget.autofocus,
        textCapitalization: widget.textCapitalization,
        textInputAction: widget.textInputAction,
        onSubmitted: widget.onSubmitted,
        style: textStyle(
          color: widget.textColor ?? AppColors.lightMocha10,
          fontSize: widget.fontSize ?? 18,
          fontWeight: widget.fontWeight ?? AppFontsWeight.light,
        ),
        decoration: InputDecoration(
          filled: widget.fillColor != null,
          fillColor: widget.fillColor,
          hintStyle: widget.fontSize == null
              ? textStyle(color: widget.colorHint ?? AppColors.lightMocha10)
              : textStyle(
                  color: widget.colorHint ?? AppColors.lightMocha10,
                  fontSize: widget.fontSize!,
                ),
          enabledBorder: OutlineInputBorder(
            borderRadius: widget.borderRadius ?? BorderRadius.circular(10),
            borderSide: BorderSide(
              color: widget.borderColor ?? AppColors.lightMocha10,
              width: widget.borderWidth ?? 1,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: widget.borderRadius ?? BorderRadius.circular(10),
            borderSide: BorderSide(
              color: widget.focusBorderColor ?? AppColors.lightMocha10,
              width: 2,
            ),
          ),
          prefixIcon: widget.prefixBuilder == null
              ? null
              : Padding(
                  padding: const EdgeInsets.only(left: 12, right: 4),
                  child: Center(
                    widthFactor: 1,
                    child: widget.prefixBuilder!(_focusNode.hasFocus),
                  ),
                ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 0,
            minHeight: 0,
          ),
          suffixIcon: widget.obscure && widget.mostrarVerSenha
              ? IconButton(
                  onPressed: () => setState(() => _verSenha = !_verSenha),
                  tooltip: _verSenha ? 'Esconder senha' : 'Ver senha',
                  icon: Icon(
                    _verSenha ? LucideIcons.eye_off : LucideIcons.eye,
                    size: 20,
                    color: _focusNode.hasFocus
                        ? (widget.focusBorderColor ?? AppColors.lightMocha10)
                        : (widget.colorHint ?? AppColors.lightMocha10),
                  ),
                )
              : widget.mostrarLimpar && temTexto
              ? IconButton(
                  onPressed: _limpar,
                  icon: Icon(
                    LucideIcons.x,
                    size: 18,
                    color: widget.colorHint ?? AppColors.lightMocha10,
                  ),
                )
              : null,
          hintText: widget.hintText,
        ),
      ),
    );
  }
}
