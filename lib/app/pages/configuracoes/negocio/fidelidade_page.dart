import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trufapp/app/core/components/app_estado_lista.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/components/botao_primario.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/pages/configuracoes/configuracoes_service.dart';
import 'package:trufapp/app/pages/configuracoes/widgets/config_widgets.dart';

/// Tela 6b · Fidelidade: liga/desliga o programa e o padrão de pontos.
class FidelidadePage extends StatefulWidget {
  const FidelidadePage({super.key});

  @override
  State<FidelidadePage> createState() => _FidelidadePageState();
}

class _FidelidadePageState extends State<FidelidadePage> {
  final _repo = ConfiguracoesRepository();
  final _pontos = TextEditingController();
  bool _ativa = true;
  bool _carregando = true;
  bool _salvando = false;

  @override
  void initState() {
    super.initState();
    _repo
        .configuracao()
        .then((c) {
          _ativa = c.fidelidadeAtiva;
          _pontos.text = '${c.pontosPorItem}';
        })
        .whenComplete(() {
          if (mounted) setState(() => _carregando = false);
        });
  }

  @override
  void dispose() {
    _pontos.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    final p = int.tryParse(_pontos.text.trim()) ?? 0;
    if (_ativa && p <= 0) {
      Get.snackbar(
        'Confira',
        'Os pontos por item precisam ser maiores que zero',
      );
      return;
    }
    setState(() => _salvando = true);
    try {
      await _repo.salvarConfiguracao({
        'fidelidade_ativa': _ativa,
        if (p > 0) 'fidelidade_pontos_por_item': p,
      });
      Get.back();
      Get.snackbar(
        'Pronto',
        _ativa ? 'Fidelidade salva' : 'Programa de pontos desligado',
      );
    } on PostgrestException catch (e) {
      Get.snackbar('Não foi possível salvar', e.message);
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ConfigScaffold(
      titulo: 'Fidelidade',
      rodape: BotaoPrimario(
        texto: 'Salvar',
        expandir: true,
        carregando: _salvando,
        onPressed: _salvando || _carregando ? null : _salvar,
      ),
      children: _carregando
          ? const [SizedBox(height: 200, child: AppEstadoLista.carregando())]
          : [
              ConfigCartao(
                children: [
                  ConfigChave(
                    texto: 'Programa de pontos',
                    apoio: 'Clientes ganham pontos e trocam por brindes',
                    valor: _ativa,
                    onChanged: (v) => setState(() => _ativa = v),
                  ),
                ],
              ),
              if (_ativa) ...[
                const SizedBox(height: 10),
                ConfigCartao(
                  children: [
                    ConfigNumero(
                      texto: 'Pontos por item (padrão)',
                      apoio: 'Cada produto pode ter os seus no cadastro',
                      controller: _pontos,
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              AppText(
                text:
                    'As metas de brinde ficam em cada produto ("Vale como brinde").',
                fontSize: 12,
                color: AppColors.darkMocha150,
              ),
            ],
    );
  }
}
