import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/core/components/app_estado_lista.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/pages/cliente_detalhe/models/compras_do_cliente.dart';
import 'package:trufapp/app/pages/cliente_detalhe/widgets/compra_linha.dart';
import 'package:trufapp/app/pages/vendas_detalhes/venda_detalhe_page.dart';
import 'package:trufapp/app/services/clientes_service.dart';
import 'package:trufapp/app/utils/moeda.dart';

/// Histórico de compras de um cliente (tela própria, aberta pelo botão
/// "Ver histórico de compras" do detalhe):
///
///   <  Compras · João Henrique
///   DEZEMBRO 2026                         R$ 63,00
///   ┌ ● 15/12 · 14:02   #41          R$ 14,00 ┐
///   │ ● 14/12 · 19:20   #39 🔒        R$ 7,00  │
///   └──────────────────────────────────────────┘
///   [ Ver mais compras ]   (de 10 em 10)
///   ● paga  ● pendente  ● cancelada
class ClienteHistoricoPage extends StatefulWidget {
  final int idCliente;
  final String nomeCliente;

  const ClienteHistoricoPage({
    super.key,
    required this.idCliente,
    required this.nomeCliente,
  });

  /// Abre o histórico. Termina quando o usuário volta.
  static Future<void> abrir({
    required int idCliente,
    required String nome,
  }) async {
    await Get.to(
      () => ClienteHistoricoPage(idCliente: idCliente, nomeCliente: nome),
    );
  }

  @override
  State<ClienteHistoricoPage> createState() => _ClienteHistoricoPageState();
}

class _ClienteHistoricoPageState extends State<ClienteHistoricoPage> {
  final _repository = ClientesRepository();

  final List<CompraCliente> _compras = [];
  bool _carregando = true;
  bool _carregandoMais = false;
  bool _temMais = false;
  String? _erro;

  static const _meses = [
    'JANEIRO',
    'FEVEREIRO',
    'MARÇO',
    'ABRIL',
    'MAIO',
    'JUNHO',
    'JULHO',
    'AGOSTO',
    'SETEMBRO',
    'OUTUBRO',
    'NOVEMBRO',
    'DEZEMBRO',
  ];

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
      final lista = await _repository.buscarCompras(widget.idCliente);
      if (!mounted) return;
      setState(() {
        _compras
          ..clear()
          ..addAll(lista);
        _temMais = lista.length == ClientesRepository.comprasPorPagina;
      });
    } catch (_) {
      if (mounted)
        setState(() => _erro = 'Não foi possível carregar as compras.');
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  Future<void> _verMais() async {
    if (_carregandoMais) return;
    setState(() => _carregandoMais = true);
    try {
      final mais = await _repository.buscarCompras(
        widget.idCliente,
        pular: _compras.length,
      );
      if (!mounted) return;
      setState(() {
        _compras.addAll(mais);
        _temMais = mais.length == ClientesRepository.comprasPorPagina;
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

  Future<void> _abrir(CompraCliente compra) async {
    if (!compra.podeAbrir) {
      Get.snackbar(
        'Venda da mão',
        'Ligue o modo mão para abrir.',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
      return;
    }
    await VendaDetalhePage.abrir(compra.id);
    _carregar(); // a venda pode ter sido paga ou cancelada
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
                      text: 'Compras · ${widget.nomeCliente}',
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
    if (_carregando && _compras.isEmpty)
      return const AppEstadoLista.carregando();
    if (_erro != null && _compras.isEmpty) {
      return AppEstadoLista.erro(mensagem: _erro!, onTentarDeNovo: _carregar);
    }
    if (_compras.isEmpty) {
      return const AppEstadoLista.vazio(mensagem: 'Nenhuma compra ainda');
    }

    // Agrupa por mês: cada mês vira um título + uma caixa com as linhas.
    final grupos = <DateTime, List<CompraCliente>>{};
    for (final c in _compras) {
      grupos.putIfAbsent(c.mes, () => []).add(c);
    }

    return RefreshIndicator(
      color: AppColors.darkMocha420,
      onRefresh: _carregar,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          for (final entrada in grupos.entries) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(2, 14, 2, 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AppText(
                    text:
                        '${_meses[entrada.key.month - 1]} ${entrada.key.year}',
                    fontSize: 12,
                    fontWeight: AppFontsWeight.semiBold,
                    color: AppColors.darkMocha150,
                  ),
                  AppText(
                    text: Moeda.formatar(entrada.value.first.totalMes),
                    fontSize: 13,
                    fontWeight: AppFontsWeight.semiBold,
                    color: AppColors.darkMocha240,
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: AppColors.lightMocha30,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.darkMocha450),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < entrada.value.length; i++) ...[
                    if (i > 0)
                      const Divider(height: 1, color: AppColors.lightMocha40),
                    CompraLinha(
                      compra: entrada.value[i],
                      onTap: () => _abrir(entrada.value[i]),
                    ),
                  ],
                ],
              ),
            ),
          ],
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
                        text: 'Ver mais compras',
                        fontSize: 15,
                        fontWeight: AppFontsWeight.semiBold,
                        color: AppColors.darkMocha420,
                      ),
                    ),
            ),
          const SizedBox(height: 12),
          const _Legenda(),
        ],
      ),
    );
  }
}

/// "● paga  ● pendente  ● cancelada  🔒 da mão"
class _Legenda extends StatelessWidget {
  const _Legenda();

  @override
  Widget build(BuildContext context) {
    Widget item(Color cor, String texto) => Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: cor, shape: BoxShape.circle),
        ),
        AppText(text: texto, fontSize: 12, color: AppColors.darkMocha150),
      ],
    );

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 14,
      runSpacing: 6,
      children: [
        item(CompraLinha.corPaga, 'paga'),
        item(CompraLinha.corPendente, 'pendente'),
        item(CompraLinha.corCancelada, 'cancelada'),
        const Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            Icon(LucideIcons.lock, size: 12, color: AppColors.darkMocha150),
            AppText(
              text: 'da mão (ligue o modo mão)',
              fontSize: 12,
              color: AppColors.darkMocha150,
            ),
          ],
        ),
      ],
    );
  }
}
