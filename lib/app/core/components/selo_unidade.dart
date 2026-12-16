import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/core/components/app_selo.dart';
import 'package:trufapp/app/services/settings/configuracao_cliente.dart';

/// Selo do apartamento do cliente, ao lado do nome: [Ap 302] João.
///
/// Some sozinho (sem ocupar espaço) quando a configuração está desligada
/// ou o cliente não tem unidade. Por isso o espaço até o nome vem aqui
/// dentro ([margem]), e não do Row de quem usa.
///
///   Row(children: [SeloUnidade(unidade: c.unidade), Flexible(child: nome)])
///   Row(children: [Flexible(child: nome), SeloUnidade(unidade: u, curto: true, margem: EdgeInsets.only(left: 6))])
class SeloUnidade extends StatelessWidget {
  final String? unidade;

  /// Só o número ("302"), sem a sigla.
  final bool curto;
  final bool apagado;
  final EdgeInsetsGeometry margem;

  const SeloUnidade({
    super.key,
    required this.unidade,
    this.curto = false,
    this.apagado = false,
    this.margem = const EdgeInsets.only(right: 6),
  });

  @override
  Widget build(BuildContext context) {
    final config = ConfiguracaoCliente.to;
    return Obx(() {
      final texto = config.textoUnidade(unidade, curto: curto);
      if (texto == null) return const SizedBox.shrink();
      return Padding(
        padding: margem,
        child: AppSelo(texto: texto, apagado: apagado),
      );
    });
  }
}
