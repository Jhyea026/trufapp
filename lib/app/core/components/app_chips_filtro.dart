import 'package:flutter/material.dart';
import 'package:trufapp/app/core/components/app_chip.dart';

class AppChipsFiltro<T> extends StatelessWidget {
  /// Itens que viram chips, na ordem em que aparecem.
  final List<T> itens;

  /// Item selecionado no momento.
  final T? selecionado;

  /// Texto mostrado em cada chip.
  final String Function(T item) rotulo;

  /// Chamado quando o usuário toca em um chip.
  final ValueChanged<T> onSelecionar;

  /// Espaço nas laterais, para a rolagem começar alinhada com o resto da tela.
  final EdgeInsetsGeometry padding;

  const AppChipsFiltro({
    super.key,
    required this.itens,
    required this.selecionado,
    required this.rotulo,
    required this.onSelecionar,
    this.padding = const EdgeInsets.symmetric(horizontal: 20),
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(
        spacing: 8,
        children: itens.map((item) {
          return AppChip(
            texto: rotulo(item),
            selecionado: item == selecionado,
            onTap: () => onSelecionar(item),
          );
        }).toList(),
      ),
    );
  }
}
