import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/core/components/app_estado_lista.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/pages/configuracoes/categorias/categoria_page.dart';
import 'package:trufapp/app/pages/configuracoes/configuracoes_service.dart';
import 'package:trufapp/app/pages/configuracoes/models/config_models.dart';
import 'package:trufapp/app/pages/configuracoes/widgets/config_widgets.dart';

/// Tela 5 · Categorias: ativas primeiro, inativas apagadas no fim.
/// (+) cria; toque edita (nome, ativa e produtos dela).
class CategoriasPage extends StatefulWidget {
  const CategoriasPage({super.key});

  @override
  State<CategoriasPage> createState() => _CategoriasPageState();
}

class _CategoriasPageState extends State<CategoriasPage> {
  final _repo = ConfiguracoesRepository();
  List<CategoriaResumo> _categorias = [];
  bool _carregando = true;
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
      final lista = await _repo.categorias();
      setState(() => _categorias = lista);
    } catch (_) {
      setState(() => _erro = 'Não foi possível carregar as categorias');
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  Future<void> _abrir([CategoriaResumo? c]) async {
    final mudou = await Get.to<bool>(() => CategoriaPage(categoria: c));
    if (mudou == true) _carregar();
  }

  @override
  Widget build(BuildContext context) {
    return ConfigScaffold(
      titulo: 'Categorias',
      acoes: [
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: IconButton.filled(
            onPressed: () => _abrir(),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.darkMocha420,
            ),
            icon: const Icon(
              LucideIcons.plus,
              color: AppColors.lightMocha10,
              size: 20,
            ),
          ),
        ),
      ],
      children: [
        if (_carregando && _categorias.isEmpty)
          const SizedBox(height: 200, child: AppEstadoLista.carregando())
        else if (_erro != null)
          AppEstadoLista.erro(mensagem: _erro!, onTentarDeNovo: _carregar)
        else if (_categorias.isEmpty)
          const SizedBox(
            height: 200,
            child: AppEstadoLista.vazio(
              mensagem: 'Nenhuma categoria ainda. Toque no + para criar.',
            ),
          )
        else ...[
          ConfigCartao(
            children: [
              for (final c in _categorias)
                Opacity(
                  opacity: c.ativo ? 1 : 0.5,
                  child: InkWell(
                    onTap: () => _abrir(c),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AppText(
                                  text: c.nome,
                                  fontSize: 15,
                                  color: AppColors.darkMocha240,
                                ),
                                AppText(
                                  text: c.ativo
                                      ? '${c.qtdProdutos} ${c.qtdProdutos == 1 ? 'produto' : 'produtos'}'
                                      : 'Inativa',
                                  fontSize: 12,
                                  color: AppColors.darkMocha150,
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            LucideIcons.pencil,
                            size: 17,
                            color: AppColors.darkMocha150,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          AppText(
            text:
                'Categorias não são apagadas: desative para tirar da lista do cadastro de produtos.',
            fontSize: 12,
            color: AppColors.darkMocha150,
          ),
        ],
      ],
    );
  }
}
