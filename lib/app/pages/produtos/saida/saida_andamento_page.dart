import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/core/components/app_estado_lista.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/components/botao_primario.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/pages/produtos/saida/fechar_saida_page.dart';
import 'package:trufapp/app/pages/produtos/saida/models/saida_models.dart';
import 'package:trufapp/app/pages/produtos/saida/paineis/mover_saida_painel.dart';
import 'package:trufapp/app/pages/produtos/saida/widgets/tabela_saida.dart';
import 'package:trufapp/app/services/saida_service.dart';
import 'package:trufapp/app/utils/data_hora.dart';
import 'package:trufapp/app/utils/moeda.dart';

/// Tela C · Saída em andamento:
///
///   Na rua                         desde 14:05
///   [ Vendido R$ 38,00 ] [ A receber R$ 13,00 ]
///   Produto          Levou  Vendeu  Na mão
///   [ Buscar mais ] [ Devolver parte ]
///   [            Fechar saída             ]
///
/// Devolve true se algo mudou (para a aba Estoque recarregar).
class SaidaAndamentoPage extends StatefulWidget {
  final SaidaAberta saida;

  /// Admin vendo a saída de outra pessoa: só mostra e fecha (Buscar mais
  /// e Devolver parte são da própria pessoa).
  final bool somenteFechar;

  const SaidaAndamentoPage({super.key, required this.saida, this.somenteFechar = false});

  @override
  State<SaidaAndamentoPage> createState() => _SaidaAndamentoPageState();
}

class _SaidaAndamentoPageState extends State<SaidaAndamentoPage> {
  final _service = SaidaService();

  List<ItemSaida> _itens = [];
  AcertoSaida _acerto = const AcertoSaida();
  bool _carregando = true;
  String? _erro;
  bool _mudou = false;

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
      final r = await Future.wait([
        _service.itens(widget.saida.id),
        _service.acerto(widget.saida.id),
      ]);
      setState(() {
        _itens = r[0] as List<ItemSaida>;
        _acerto = r[1] as AcertoSaida;
      });
    } catch (_) {
      setState(() => _erro = 'Não foi possível carregar a saída');
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  Future<void> _mover(DirecaoSaida d) async {
    if (await MoverSaidaPainel.abrir(_itens, inicial: d)) {
      _mudou = true;
      _carregar();
    }
  }

  Future<void> _fechar() async {
    await Get.to<bool>(
      () => FecharSaidaPage(saida: widget.saida, itens: _itens, acerto: _acerto),
    );
    // Se fechou, esta tela já saiu da pilha; senão, atualiza os números.
    if (mounted) _carregar();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Get.back(result: _mudou);
      },
      child: Scaffold(
        backgroundColor: AppColors.lightMocha10,
        appBar: AppBar(
          backgroundColor: AppColors.lightMocha10,
          elevation: 0,
          foregroundColor: AppColors.darkMocha240,
          leading: IconButton(
            onPressed: () => Get.back(result: _mudou),
            icon: const Icon(LucideIcons.arrow_left),
          ),
          title: AppText(
            text: widget.somenteFechar ? 'Na rua · ${widget.saida.pessoa}' : 'Na rua',
            fontSize: 20,
            fontWeight: AppFontsWeight.bold,
            color: AppColors.darkMocha240,
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: AppText(
                  text: 'desde ${DataHora.hora(widget.saida.abertaEm)}',
                  fontSize: 13,
                  color: AppColors.darkMocha150,
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(child: _corpo()),
      ),
    );
  }

  Widget _corpo() {
    if (_carregando && _itens.isEmpty) return const AppEstadoLista.carregando();
    if (_erro != null) return AppEstadoLista.erro(mensagem: _erro!, onTentarDeNovo: _carregar);

    return RefreshIndicator(
      color: AppColors.darkMocha420,
      onRefresh: _carregar,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        children: [
          Row(
            spacing: 8,
            children: [
              _numero('Vendido', Moeda.formatar(_acerto.vendido)),
              _numero('A receber', Moeda.formatar(_acerto.aReceber), alerta: _acerto.aReceber > 0),
            ],
          ),
          const SizedBox(height: 16),
          AppText(text: 'Na mão agora', fontSize: 13, color: AppColors.darkMocha150),
          const SizedBox(height: 4),
          TabelaSaida(
            colunas: const ['Levou', 'Vendeu', 'Na mão'],
            linhas: [
              for (final i in _itens)
                (i.produto, ['${i.levouLiquido}', '${i.saiu}', '${i.naMao}']),
            ],
            destacarUltima: true,
          ),
          const SizedBox(height: 20),
          if (!widget.somenteFechar) ...[
            Row(
              spacing: 10,
              children: [
                Expanded(child: _secundario('Buscar mais', () => _mover(DirecaoSaida.buscar))),
                Expanded(child: _secundario('Devolver parte', () => _mover(DirecaoSaida.devolver))),
              ],
            ),
            const SizedBox(height: 10),
          ],
          BotaoPrimario(texto: 'Fechar saída', expandir: true, onPressed: _fechar),
        ],
      ),
    );
  }

  Widget _numero(String rotulo, String valor, {bool alerta = false}) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.lightMocha30,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              AppText(text: rotulo, fontSize: 12, color: AppColors.darkMocha150),
              AppText(
                text: valor,
                fontSize: 18,
                fontWeight: AppFontsWeight.bold,
                color: alerta ? Colors.orange.shade800 : AppColors.darkMocha240,
              ),
            ],
          ),
        ),
      );

  Widget _secundario(String texto, VoidCallback onTap) => OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.darkMocha420,
          side: const BorderSide(color: AppColors.darkMocha420),
          padding: const EdgeInsets.symmetric(vertical: 13),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: Text(texto, style: const TextStyle(fontWeight: FontWeight.w600)),
      );
}
