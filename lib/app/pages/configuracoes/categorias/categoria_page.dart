import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/components/botao_primario.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/pages/configuracoes/configuracoes_service.dart';
import 'package:trufapp/app/pages/configuracoes/models/config_models.dart';
import 'package:trufapp/app/pages/configuracoes/widgets/config_widgets.dart';
import 'package:trufapp/app/utils/moeda.dart';

/// Tela 5b · Manutenção da categoria (nova ou editar):
///   Nome · Ativa (•) · PRODUTOS NESTA CATEGORIA (até 5 + "Ver todos")
///
/// Devolve true ao salvar.
class CategoriaPage extends StatefulWidget {
  final CategoriaResumo? categoria;
  const CategoriaPage({super.key, this.categoria});

  @override
  State<CategoriaPage> createState() => _CategoriaPageState();
}

class _CategoriaPageState extends State<CategoriaPage> {
  final _repo = ConfiguracoesRepository();
  late final _nome = TextEditingController(text: widget.categoria?.nome ?? '');
  late bool _ativa = widget.categoria?.ativo ?? true;
  List<Map<String, dynamic>> _produtos = [];
  bool _todos = false;
  bool _salvando = false;

  bool get _nova => widget.categoria == null;

  @override
  void initState() {
    super.initState();
    final c = widget.categoria;
    if (c != null) {
      _repo
          .produtosDaCategoria(c.id)
          .then((l) {
            if (mounted) setState(() => _produtos = l);
          })
          .catchError((_) {});
    }
  }

  @override
  void dispose() {
    _nome.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    final nome = _nome.text.trim();
    if (nome.isEmpty) {
      Get.snackbar('Confira', 'Informe o nome da categoria');
      return;
    }
    setState(() => _salvando = true);
    try {
      await _repo.salvarCategoria(
        id: widget.categoria?.id,
        nome: nome,
        ativo: _ativa,
      );
      Get.back(result: true);
      Get.snackbar('Pronto', _nova ? 'Categoria criada' : 'Categoria salva');
    } on PostgrestException catch (e) {
      Get.snackbar('Não foi possível salvar', e.message);
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mostrar = _todos ? _produtos : _produtos.take(5).toList();

    return ConfigScaffold(
      titulo: _nova ? 'Nova categoria' : 'Editar categoria',
      rodape: BotaoPrimario(
        texto: _nova ? 'Criar categoria' : 'Salvar',
        expandir: true,
        carregando: _salvando,
        onPressed: _salvando ? null : _salvar,
      ),
      children: [
        const SizedBox(height: 8),
        ConfigCampo(
          rotulo: 'Nome',
          controller: _nome,
          dica: 'Trufas, Empadas, Bebidas...',
          capitalizacao: TextCapitalization.sentences,
        ),
        ConfigCartao(
          children: [
            ConfigChave(
              texto: 'Ativa',
              apoio: 'Inativa some da lista do cadastro de produtos',
              valor: _ativa,
              onChanged: (v) => setState(() => _ativa = v),
            ),
          ],
        ),
        if (!_nova) ...[
          ConfigSecao('Produtos nesta categoria · ${_produtos.length}'),
          if (_produtos.isEmpty)
            AppText(
              text: 'Nenhum produto nesta categoria',
              fontSize: 13,
              color: AppColors.darkMocha150,
            )
          else
            ConfigCartao(
              children: [
                for (final p in mostrar)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: AppText(
                            text: [p['nome'], p['sabor']]
                                .whereType<String>()
                                .where((t) => t.trim().isNotEmpty)
                                .join(' '),
                            fontSize: 14,
                            color: AppColors.darkMocha240,
                          ),
                        ),
                        AppText(
                          text: p['ativo'] == true
                              ? Moeda.formatar((p['preco'] as num).toDouble())
                              : 'Inativo',
                          fontSize: 13,
                          color: AppColors.darkMocha150,
                        ),
                      ],
                    ),
                  ),
                if (!_todos && _produtos.length > 5)
                  TextButton(
                    onPressed: () => setState(() => _todos = true),
                    child: Text(
                      'Ver todos (${_produtos.length})',
                      style: const TextStyle(
                        color: AppColors.darkMocha420,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ],
    );
  }
}
