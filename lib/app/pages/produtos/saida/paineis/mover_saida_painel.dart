import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trufapp/app/core/components/_dialogs/bottomsheets/novo_produto/produto_service.dart';
import 'package:trufapp/app/core/components/app_estado_lista.dart';
import 'package:trufapp/app/core/components/app_segmentos.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/components/botao_primario.dart';
import 'package:trufapp/app/core/models/produto_model.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/pages/produtos/saida/models/saida_models.dart';
import 'package:trufapp/app/pages/produtos/saida/widgets/linha_produto_quantidade.dart';
import 'package:trufapp/app/services/saida_service.dart';

enum DirecaoSaida { buscar, devolver }

/// Tela D · Buscar mais / Devolver parte (painel):
///
///   [ Buscar mais | Devolver parte ]
///   Do Estabelecimento para a sua mão
///   Trufa Maracujá   Estab. 6 · Mão 2   [−] 4 [+]
///   [ Confirmar · 4 itens ]
///
/// Devolve true se moveu algo.
class MoverSaidaPainel extends StatefulWidget {
  final List<ItemSaida> naMao;
  final DirecaoSaida inicial;

  const MoverSaidaPainel({
    super.key,
    required this.naMao,
    this.inicial = DirecaoSaida.buscar,
  });

  static Future<bool> abrir(List<ItemSaida> naMao, {DirecaoSaida inicial = DirecaoSaida.buscar}) async {
    final r = await Get.bottomSheet<bool>(
      MoverSaidaPainel(naMao: naMao, inicial: inicial),
      isScrollControlled: true,
      backgroundColor: AppColors.lightMocha10,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    );
    return r ?? false;
  }

  @override
  State<MoverSaidaPainel> createState() => _MoverSaidaPainelState();
}

class _MoverSaidaPainelState extends State<MoverSaidaPainel> {
  final _saidaService = SaidaService();
  final _produtoService = ProdutoService();

  late DirecaoSaida _direcao = widget.inicial;
  List<Produto> _produtos = [];
  final Map<int, int> _qtd = {};
  bool _carregando = true;
  bool _salvando = false;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      final lista = await _produtoService.listarProdutos(incluirInativos: false);
      setState(() => _produtos = lista);
    } catch (_) {
      // a lista fica vazia; o usuário pode fechar e tentar de novo
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  int _naMao(int idProduto) {
    for (final i in widget.naMao) {
      if (i.idProduto == idProduto) return i.naMao;
    }
    return 0;
  }

  List<Produto> get _lista {
    if (_direcao == DirecaoSaida.buscar) {
      return _produtos.where((p) => p.estoqueCasa > 0).toList();
    }
    return _produtos.where((p) => _naMao(p.id) > 0).toList();
  }

  int get _total => _qtd.values.fold(0, (a, b) => a + b);

  void _trocar(DirecaoSaida d) => setState(() {
        _direcao = d;
        _qtd.clear();
      });

  Future<void> _confirmar() async {
    if (_total == 0) return;
    setState(() => _salvando = true);
    try {
      if (_direcao == DirecaoSaida.buscar) {
        await _saidaService.buscarMais(_qtd);
      } else {
        await _saidaService.devolverParte(_qtd);
      }
      final msg = _direcao == DirecaoSaida.buscar
          ? '$_total ${_total == 1 ? 'item foi' : 'itens foram'} para a sua mão'
          : '$_total ${_total == 1 ? 'item voltou' : 'itens voltaram'} para o Estabelecimento';
      Get.back(result: true);
      Get.snackbar('Pronto', msg);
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
    final lista = _lista;
    final buscar = _direcao == DirecaoSaida.buscar;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 10,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.darkMocha450,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                AppSegmentos<DirecaoSaida>(
                  opcoes: const [
                    Segmento(DirecaoSaida.buscar, 'Buscar mais'),
                    Segmento(DirecaoSaida.devolver, 'Devolver parte'),
                  ],
                  atual: _direcao,
                  onSelecionar: _trocar,
                ),
                AppText(
                  text: buscar
                      ? 'Do Estabelecimento para a sua mão'
                      : 'Da sua mão para o Estabelecimento',
                  fontSize: 13,
                  color: AppColors.darkMocha150,
                ),
                Flexible(
                  child: _carregando
                      ? const AppEstadoLista.carregando()
                      : lista.isEmpty
                          ? AppEstadoLista.vazio(
                              mensagem: buscar
                                  ? 'Nada no Estabelecimento para levar'
                                  : 'Nada na mão para devolver',
                            )
                          : ListView(
                              shrinkWrap: true,
                              children: [
                                for (final p in lista)
                                  LinhaProdutoQuantidade(
                                    titulo: p.nomeCompleto,
                                    subtitulo: 'Estab. ${p.estoqueCasa} · Mão ${_naMao(p.id)}',
                                    valor: _qtd[p.id] ?? 0,
                                    maximo: buscar ? p.estoqueCasa : _naMao(p.id),
                                    onChanged: (v) => setState(() => _qtd[p.id] = v),
                                  ),
                              ],
                            ),
                ),
                BotaoPrimario(
                  texto: _total == 0
                      ? 'Confirmar'
                      : 'Confirmar · $_total ${_total == 1 ? 'item' : 'itens'}',
                  expandir: true,
                  carregando: _salvando,
                  onPressed: (_total > 0 && !_salvando) ? _confirmar : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
