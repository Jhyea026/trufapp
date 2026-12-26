import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/pages/cliente_detalhe/cliente_brinde/resgatar_brinde_page.dart';

/// Atalho "🎁 Resgatar brinde agora" para a tela de venda finalizada.
///
/// Só aparece quando a venda tem cliente e o saldo dele (já com os
/// pontos desta venda) alcança a meta do brinde. Abre a mesma tela de
/// resgate do detalhe do cliente, ligada a esta venda. Depois de
/// resgatar, vira "Brinde resgatado ✓".
///
///   AtalhoResgateBrinde(
///     idCliente: venda.idCliente,
///     nomeCliente: venda.cliente,
///     telefoneCliente: venda.telefoneCliente,
///     saldo: venda.saldoPontos,
///     meta: venda.metaPontos,
///     idVenda: venda.id,
///   )
class AtalhoResgateBrinde extends StatefulWidget {
  final int? idCliente;
  final String? nomeCliente;
  final String? telefoneCliente;

  /// País do telefone do cliente (ex.: "55").
  final String? ddiCliente;

  /// Nulos = fidelidade desligada ou venda sem cliente (o atalho some).
  final int? saldo;
  final int? meta;
  final int idVenda;

  const AtalhoResgateBrinde({
    super.key,
    required this.idCliente,
    required this.nomeCliente,
    required this.saldo,
    required this.meta,
    required this.idVenda,
    this.telefoneCliente,
    this.ddiCliente,
  });

  @override
  State<AtalhoResgateBrinde> createState() => _AtalhoResgateBrindeState();
}

class _AtalhoResgateBrindeState extends State<AtalhoResgateBrinde> {
  bool _resgatado = false;

  static const _verdeFundo = Color(0xFFE3F2E8);
  static const _verdeBorda = Color(0xFF1D9E75);
  static const _verdeTexto = Color(0xFF1D6B3C);

  bool get _mostrar {
    final w = widget;
    return w.idCliente != null &&
        w.nomeCliente != null &&
        w.saldo != null &&
        w.meta != null &&
        w.saldo! >= w.meta!;
  }

  Future<void> _abrir() async {
    final resgatou = await ResgatarBrindePage.abrir(
      idCliente: widget.idCliente!,
      nomeCliente: widget.nomeCliente!,
      saldo: widget.saldo!,
      telefoneCliente: widget.telefoneCliente,
      ddiCliente: widget.ddiCliente,
      idVenda: widget.idVenda,
    );
    if (resgatou && mounted) setState(() => _resgatado = true);
  }

  @override
  Widget build(BuildContext context) {
    if (!_mostrar) return const SizedBox.shrink();

    return Material(
      color: _verdeFundo,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: _verdeBorda, width: 1.5),
      ),
      child: InkWell(
        onTap: _resgatado ? null : _abrir,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            spacing: 10,
            children: [
              Icon(
                _resgatado ? LucideIcons.check : LucideIcons.gift,
                color: _verdeTexto,
                size: 22,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 1,
                  children: [
                    AppText(
                      text: _resgatado
                          ? 'Brinde resgatado'
                          : 'Resgatar brinde agora',
                      fontSize: 15,
                      fontWeight: AppFontsWeight.semiBold,
                      color: _verdeTexto,
                    ),
                    if (!_resgatado)
                      AppText(
                        text:
                            '${widget.nomeCliente} tem ${widget.saldo} pontos',
                        fontSize: 12,
                        color: _verdeTexto,
                      ),
                  ],
                ),
              ),
              if (!_resgatado)
                const Icon(
                  LucideIcons.chevron_right,
                  color: _verdeTexto,
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
