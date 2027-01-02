import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trufapp/app/core/components/app_estado_lista.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/components/botao_primario.dart';
import 'package:trufapp/app/core/models/produto_model.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/pages/produtos/saida/widgets/linha_produto_quantidade.dart';
import 'package:trufapp/app/services/produto_service.dart';
import 'package:trufapp/app/services/saida_service.dart';
import 'package:trufapp/app/utils/moeda.dart';

/// Tela B · Abrir saída:
///
///   Vender na rua                              ✕
///   Escolha o que vai levar do Estabelecimento
///   Trufa Maracujá     Tem 12        [−] 6 [+]
///   Refri lata         Sem estoque   (apagado)
///   ┌ Levando              9 itens · R$ 69,00 ┐
///   [            Sair para vender             ]
///
/// Devolve true ao abrir a saída.
class AbrirSaidaPage extends StatefulWidget {
  const AbrirSaidaPage({super.key});

  @override
  State<AbrirSaidaPage> createState() => _AbrirSaidaPageState();
}

class _AbrirSaidaPageState extends State<AbrirSaidaPage> {
  final _produtoService = ProdutoService();
  final _saidaService = SaidaService();

  List<Produto> _produtos = [];
  final Map<int, int> _levar = {};
  bool _carregando = true;
  bool _salvando = false;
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
      final lista = await _produtoService.listarProdutos(
        incluirInativos: false,
      );
      // com estoque primeiro
      lista.sort((a, b) {
        final sa = a.estoqueCasa > 0 ? 0 : 1;
        final sb = b.estoqueCasa > 0 ? 0 : 1;
        return sa != sb ? sa - sb : a.nomeCompleto.compareTo(b.nomeCompleto);
      });
      setState(() => _produtos = lista);
    } catch (_) {
      setState(() => _erro = 'Não foi possível carregar os produtos');
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  int get _totalItens => _levar.values.fold(0, (a, b) => a + b);

  double get _totalValor =>
      _produtos.fold(0, (soma, p) => soma + (_levar[p.id] ?? 0) * p.preco);

  Future<void> _sair() async {
    if (_totalItens == 0) return;
    setState(() => _salvando = true);
    try {
      await _saidaService.abrir(_levar);
      Get.back(result: true);
      Get.snackbar(
        'Boas vendas!',
        'Saída aberta com $_totalItens itens na mão',
      );
    } on PostgrestException catch (e) {
      Get.snackbar('Não foi possível', e.message);
    } catch (e) {
      Get.snackbar('Erro', '$e');
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightMocha10,
      appBar: AppBar(
        backgroundColor: AppColors.lightMocha10,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: AppText(
          text: 'Vender na rua',
          fontSize: 20,
          fontWeight: AppFontsWeight.bold,
          color: AppColors.darkMocha240,
        ),
        actions: [
          IconButton(
            onPressed: () => Get.back(),
            icon: const Icon(LucideIcons.x, color: AppColors.darkMocha240),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: AppText(
                text: 'Escolha o que vai levar do Estabelecimento',
                fontSize: 13,
                color: AppColors.darkMocha150,
              ),
            ),
            Expanded(child: _lista()),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
              decoration: const BoxDecoration(
                color: AppColors.lightMocha10,
                border: Border(top: BorderSide(color: AppColors.lightMocha40)),
              ),
              child: Column(
                spacing: 10,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.lightMocha30,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: AppText(
                            text: 'Levando',
                            fontSize: 14,
                            color: AppColors.darkMocha240,
                          ),
                        ),
                        AppText(
                          text:
                              '$_totalItens ${_totalItens == 1 ? 'item' : 'itens'} · '
                              '${Moeda.formatar(_totalValor)}',
                          fontSize: 14,
                          fontWeight: AppFontsWeight.bold,
                          color: AppColors.darkMocha240,
                        ),
                      ],
                    ),
                  ),
                  BotaoPrimario(
                    texto: 'Sair para vender',
                    expandir: true,
                    carregando: _salvando,
                    onPressed: (_totalItens > 0 && !_salvando) ? _sair : null,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _lista() {
    if (_carregando) return const AppEstadoLista.carregando();
    if (_erro != null)
      return AppEstadoLista.erro(mensagem: _erro!, onTentarDeNovo: _carregar);
    if (_produtos.isEmpty)
      return const AppEstadoLista.vazio(mensagem: 'Nenhum produto ativo');

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: _produtos.length,
      itemBuilder: (_, i) {
        final p = _produtos[i];
        final tem = p.estoqueCasa;
        return LinhaProdutoQuantidade(
          titulo: p.nomeCompleto,
          subtitulo: tem > 0 ? 'Tem $tem' : 'Sem estoque',
          subtituloAlerta: tem <= 0,
          valor: _levar[p.id] ?? 0,
          maximo: tem < 0 ? 0 : tem,
          onChanged: (v) => setState(() => _levar[p.id] = v),
        );
      },
    );
  }
}
