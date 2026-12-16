import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/core/components/app_estado_lista.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/pages/cliente_detalhe/models/brinde_retirado.dart';
import 'package:trufapp/app/pages/cliente_detalhe/paineis/cancelar_brinde_dialogo.dart';
import 'package:trufapp/app/pages/vendas/models/venda_resumo.dart';
import 'package:trufapp/app/services/clientes_service.dart';
import 'package:trufapp/app/utils/data_hora.dart';

/// Brindes retirados por um cliente (tela própria, aberta pelo "ver
/// todos" do bloco de Pontos), de 10 em 10, em linhas únicas:
///
///   02/12   1x Controle Pet                    -10 pts
///   10/11   2x Limpol Neutro  [Mão]            -20 pts
///   01/11   1x Controle Pet                  cancelado
///
/// Tocar num brinde abre o cancelamento (motivo + senha). Brinde da mão
/// com o modo mão desligado só mostra um aviso.
class ClienteBrindesPage extends StatefulWidget {
  final int idCliente;
  final String nomeCliente;

  const ClienteBrindesPage({
    super.key,
    required this.idCliente,
    required this.nomeCliente,
  });

  static Future<void> abrir({
    required int idCliente,
    required String nome,
  }) async {
    await Get.to(
      () => ClienteBrindesPage(idCliente: idCliente, nomeCliente: nome),
    );
  }

  @override
  State<ClienteBrindesPage> createState() => _ClienteBrindesPageState();
}

class _ClienteBrindesPageState extends State<ClienteBrindesPage> {
  final _repository = ClientesRepository();

  final List<BrindeRetirado> _brindes = [];
  bool _carregando = true;
  bool _carregandoMais = false;
  bool _temMais = false;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });
    try {
      final lista = await _repository.buscarBrindes(widget.idCliente);
      if (!mounted) return;
      setState(() {
        _brindes
          ..clear()
          ..addAll(lista);
        _temMais = lista.length == ClientesRepository.brindesPorPagina;
      });
    } catch (_) {
      if (mounted)
        setState(() => _erro = 'Não foi possível carregar os brindes.');
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  Future<void> _verMais() async {
    if (_carregandoMais) return;
    setState(() => _carregandoMais = true);
    try {
      final mais = await _repository.buscarBrindes(
        widget.idCliente,
        pular: _brindes.length,
      );
      if (!mounted) return;
      setState(() {
        _brindes.addAll(mais);
        _temMais = mais.length == ClientesRepository.brindesPorPagina;
      });
    } catch (_) {
      Get.snackbar(
        'Não foi possível carregar',
        'Confira a internet e tente de novo.',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    } finally {
      if (mounted) setState(() => _carregandoMais = false);
    }
  }

  /// Toque num brinde: abre o cancelamento (ou avisa, se não puder).
  Future<void> _tocar(BrindeRetirado b) async {
    if (b.cancelado) return;
    if (!b.podeAbrir) {
      Get.snackbar(
        'Brinde da mão',
        'Ligue o modo mão para cancelar.',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
      return;
    }
    final cancelou = await CancelarBrindeDialogo.abrir(b);
    if (!cancelou) return;
    Get.snackbar(
      'Brinde cancelado',
      'Os pontos e o estoque já voltaram.',
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
    );
    _carregar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightMocha10,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 16, 4),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: const Icon(
                      LucideIcons.chevron_left,
                      color: AppColors.darkMocha420,
                    ),
                  ),
                  Expanded(
                    child: AppText(
                      text: 'Brindes · ${widget.nomeCliente}',
                      fontSize: 20,
                      maxLines: 1,
                      fontWeight: AppFontsWeight.bold,
                      color: AppColors.darkMocha240,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(child: _corpo()),
          ],
        ),
      ),
    );
  }

  Widget _corpo() {
    if (_carregando && _brindes.isEmpty)
      return const AppEstadoLista.carregando();
    if (_erro != null && _brindes.isEmpty) {
      return AppEstadoLista.erro(mensagem: _erro!, onTentarDeNovo: _carregar);
    }
    if (_brindes.isEmpty) {
      return const AppEstadoLista.vazio(
        mensagem: 'Nenhum brinde retirado ainda',
      );
    }

    return RefreshIndicator(
      color: AppColors.darkMocha420,
      onRefresh: _carregar,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AppColors.lightMocha30,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.darkMocha450),
            ),
            child: Column(
              children: [
                for (var i = 0; i < _brindes.length; i++) ...[
                  if (i > 0)
                    const Divider(height: 1, color: AppColors.lightMocha40),
                  _LinhaBrinde(
                    brinde: _brindes[i],
                    onTap: () => _tocar(_brindes[i]),
                  ),
                ],
              ],
            ),
          ),
          if (_temMais)
            Center(
              child: _carregandoMais
                  ? const Padding(
                      padding: EdgeInsets.all(14),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: AppColors.darkMocha420,
                        ),
                      ),
                    )
                  : TextButton(
                      onPressed: _verMais,
                      child: const AppText(
                        text: 'Ver mais brindes',
                        fontSize: 15,
                        fontWeight: AppFontsWeight.semiBold,
                        color: AppColors.darkMocha420,
                      ),
                    ),
            ),
        ],
      ),
    );
  }
}

/// "02/12   1x Controle Pet  [Mão]     -10 pts"
class _LinhaBrinde extends StatelessWidget {
  final BrindeRetirado brinde;
  final VoidCallback onTap;

  const _LinhaBrinde({required this.brinde, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final b = brinde;
    final cor = b.cancelado ? AppColors.darkMocha150 : AppColors.darkMocha240;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            SizedBox(
              width: 40,
              child: AppText(
                text: DataHora.diaMes(b.criadoEm),
                fontSize: 13,
                color: AppColors.darkMocha150,
              ),
            ),
            Expanded(
              child: Text.rich(
                TextSpan(
                  text: b.itens,
                  style: TextStyle(
                    fontSize: 14,
                    color: cor,
                    decoration: b.cancelado ? TextDecoration.lineThrough : null,
                  ),
                  children: [
                    if (b.local == LocalVenda.mao)
                      const TextSpan(
                        text: '  · Mão',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.darkMocha150,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            AppText(
              text: b.cancelado ? 'cancelado' : '-${b.pontos} pts',
              fontSize: 13,
              color: AppColors.darkMocha150,
            ),
          ],
        ),
      ),
    );
  }
}
