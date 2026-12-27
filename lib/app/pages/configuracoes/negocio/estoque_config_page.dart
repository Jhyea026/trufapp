import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trufapp/app/core/components/app_estado_lista.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/components/botao_primario.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/pages/configuracoes/configuracoes_service.dart';
import 'package:trufapp/app/pages/configuracoes/widgets/config_widgets.dart';
import 'package:trufapp/app/services/settings/configuracao_cliente.dart';

/// Configurações › Negócio › Estoque (só admin): até quantas unidades o
/// produto aparece como "estoque baixo" no Início.
class EstoqueConfigPage extends StatefulWidget {
  const EstoqueConfigPage({super.key});

  @override
  State<EstoqueConfigPage> createState() => _EstoqueConfigPageState();
}

class _EstoqueConfigPageState extends State<EstoqueConfigPage> {
  final _repo = ConfiguracoesRepository();
  final _alerta = TextEditingController();
  bool _carregando = true;
  bool _salvando = false;

  @override
  void initState() {
    super.initState();
    _repo
        .configuracao()
        .then((c) {
          _alerta.text = '${c.estoqueAlerta}';
        })
        .whenComplete(() {
          if (mounted) setState(() => _carregando = false);
        });
  }

  @override
  void dispose() {
    _alerta.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    final valor = int.tryParse(_alerta.text.trim());
    if (valor == null || valor < 0 || valor > 999) {
      Get.snackbar('Confira', 'Use um número de 0 a 999');
      return;
    }
    setState(() => _salvando = true);
    try {
      await _repo.salvarConfiguracao({'estoque_alerta': valor});
      await ConfiguracaoCliente.to.carregar(); // a aba Estoque já usa o novo
      Get.back();
      Get.snackbar('Pronto', 'Alerta de estoque salvo');
    } on PostgrestException catch (e) {
      Get.snackbar('Não foi possível salvar', e.message);
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ConfigScaffold(
      titulo: 'Estoque',
      rodape: BotaoPrimario(
        texto: 'Salvar',
        expandir: true,
        carregando: _salvando,
        onPressed: _salvando || _carregando ? null : _salvar,
      ),
      children: _carregando
          ? const [SizedBox(height: 200, child: AppEstadoLista.carregando())]
          : [
              AppText(
                text: 'Alerta de estoque baixo na tela Início',
                fontSize: 13,
                color: AppColors.darkMocha150,
              ),
              const SizedBox(height: 10),
              ConfigCartao(
                children: [
                  Row(
                    spacing: 10,
                    children: [
                      const Icon(
                        LucideIcons.package,
                        size: 18,
                        color: AppColors.darkMocha420,
                      ),
                      Expanded(
                        child: ConfigNumero(
                          texto: 'Avisar com até',
                          apoio: 'unidades, somando Estabelecimento e mãos',
                          controller: _alerta,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const ConfigAviso(
                'Produto zerado sempre aparece em vermelho. Use 0 para avisar só quando zerar.',
              ),
            ],
    );
  }
}
