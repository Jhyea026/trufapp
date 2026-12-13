import 'package:flutter/material.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';

/// Tipo de status, que define as cores da etiqueta.
enum StatusTipo { sucesso, alerta, erro, neutro }

/// Etiqueta de status em formato de pílula:
///
///   [ ✓ Pago · Pix ]   sucesso (verde)
///   [ Pendente ]       alerta (laranja)
///   [ Cancelada ]      erro (vermelho)
///
/// Serve para a venda finalizada e, depois, para a lista de Vendas.
class AppStatusEtiqueta extends StatelessWidget {
  final String texto;
  final StatusTipo tipo;
  final IconData? icone;

  const AppStatusEtiqueta({
    super.key,
    required this.texto,
    required this.tipo,
    this.icone,
  });

  // Verde, laranja e vermelho claros do Figma. Se forem usados em outras
  // telas, vale criar essas cores no AppColors.
  ({Color fundo, Color texto}) get _cores => switch (tipo) {
        StatusTipo.sucesso => (
            fundo: const Color(0xFFDBF5E3),
            texto: const Color(0xFF218C4D),
          ),
        StatusTipo.alerta => (
            fundo: const Color(0xFFFFE5BD),
            texto: const Color(0xFFC76105),
          ),
        StatusTipo.erro => (
            fundo: const Color(0xFFFCE4E8),
            texto: AppColors.secondary500,
          ),
        StatusTipo.neutro => (
            fundo: AppColors.lightMocha40,
            texto: AppColors.darkMocha420,
          ),
      };

  @override
  Widget build(BuildContext context) {
    final cores = _cores;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: cores.fundo,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 5,
        children: [
          if (icone != null) Icon(icone, size: 14, color: cores.texto),
          AppText(
            text: texto,
            fontSize: 13,
            fontWeight: AppFontsWeight.semiBold,
            color: cores.texto,
          ),
        ],
      ),
    );
  }
}
