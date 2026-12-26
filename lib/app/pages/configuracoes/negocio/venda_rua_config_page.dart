import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trufapp/app/core/components/app_estado_lista.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/pages/configuracoes/configuracoes_service.dart';
import 'package:trufapp/app/pages/configuracoes/models/config_models.dart';
import 'package:trufapp/app/pages/configuracoes/widgets/config_widgets.dart';
import 'package:trufapp/app/pages/produtos/saida/models/saida_models.dart';
import 'package:trufapp/app/pages/produtos/saida/saida_andamento_page.dart';
import 'package:trufapp/app/utils/data_hora.dart';

/// Tela 4 · Venda na rua (admin):
///   SAÍDAS ABERTAS            teste · desde 13:40 · 7 na mão   [Ver / fechar]
///   QUEM PODE VENDER NA RUA   João (•) · teste (•) · Maria ( )
class VendaRuaConfigPage extends StatefulWidget {
  const VendaRuaConfigPage({super.key});

  @override
  State<VendaRuaConfigPage> createState() => _VendaRuaConfigPageState();
}

class _VendaRuaConfigPageState extends State<VendaRuaConfigPage> {
  final _repo = ConfiguracoesRepository();
  List<SaidaAberta> _saidas = [];
  List<UsuarioResumo> _pessoas = [];
  bool _carregando = true;
  String? _erro;
  final Set<String> _ocupados = {};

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
      final r = await Future.wait<dynamic>([
        _repo.saidasAbertas(),
        _repo.usuarios(),
      ]);
      setState(() {
        _saidas = r[0] as List<SaidaAberta>;
        _pessoas = (r[1] as List<UsuarioResumo>)
            .where((u) => u.situacao == SituacaoUsuario.ativo)
            .toList();
      });
    } catch (_) {
      setState(() => _erro = 'Não foi possível carregar');
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  Future<void> _liberar(UsuarioResumo u, bool v) async {
    setState(() => _ocupados.add(u.id));
    try {
      await _repo.liberarVendaRua(u.id, v);
      await _carregar();
    } on PostgrestException catch (e) {
      Get.snackbar('Não foi possível', e.message);
    } finally {
      if (mounted) setState(() => _ocupados.remove(u.id));
    }
  }

  Future<void> _abrirSaida(SaidaAberta s) async {
    // Saída de outra pessoa: o admin só vê e fecha (buscar mais e devolver
    // são da própria pessoa).
    await Get.to(() => SaidaAndamentoPage(saida: s, somenteFechar: !s.minha));
    _carregar();
  }

  @override
  Widget build(BuildContext context) {
    if (_carregando && _pessoas.isEmpty) {
      return const ConfigScaffold(
        titulo: 'Venda na rua',
        children: [SizedBox(height: 200, child: AppEstadoLista.carregando())],
      );
    }
    if (_erro != null) {
      return ConfigScaffold(
        titulo: 'Venda na rua',
        children: [
          AppEstadoLista.erro(mensagem: _erro!, onTentarDeNovo: _carregar),
        ],
      );
    }

    return ConfigScaffold(
      titulo: 'Venda na rua',
      children: [
        const ConfigSecao('Saídas abertas'),
        if (_saidas.isEmpty)
          ConfigCartao(
            padding: const EdgeInsets.all(14),
            children: [
              AppText(
                text: 'Ninguém está na rua agora',
                fontSize: 14,
                color: AppColors.darkMocha150,
              ),
            ],
          )
        else
          ConfigCartao(
            children: [
              for (final s in _saidas)
                InkWell(
                  onTap: () => _abrirSaida(s),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppText(
                                text: s.minha ? '${s.pessoa} (você)' : s.pessoa,
                                fontSize: 15,
                                fontWeight: AppFontsWeight.semiBold,
                                color: AppColors.darkMocha240,
                              ),
                              AppText(
                                text:
                                    'desde ${DataHora.hora(s.abertaEm)} · ${s.itensNaMao} na mão',
                                fontSize: 12,
                                color: AppColors.darkMocha150,
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.darkMocha420),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: AppText(
                            text: 'Ver / fechar',
                            fontSize: 12,
                            fontWeight: AppFontsWeight.semiBold,
                            color: AppColors.darkMocha420,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        const ConfigSecao('Quem pode vender na rua'),
        ConfigCartao(
          children: [
            for (final u in _pessoas)
              ConfigChave(
                texto: u.nome,
                apoio: u.naRua ? 'Na rua agora' : null,
                valor: u.podeVenderRua,
                onChanged: _ocupados.contains(u.id)
                    ? null
                    : (v) => _liberar(u, v),
              ),
          ],
        ),
        const SizedBox(height: 8),
        AppText(
          text:
              'Quem está na rua só pode ser bloqueado depois que a saída for fechada.',
          fontSize: 12,
          color: AppColors.darkMocha150,
        ),
      ],
    );
  }
}
