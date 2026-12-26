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
import 'package:trufapp/app/utils/moeda.dart';

/// Tela 6a · Pagamento: taxas da maquininha (crédito e débito).
class PagamentoPage extends StatefulWidget {
  const PagamentoPage({super.key});

  @override
  State<PagamentoPage> createState() => _PagamentoPageState();
}

class _PagamentoPageState extends State<PagamentoPage> {
  final _repo = ConfiguracoesRepository();
  final _credito = TextEditingController();
  final _debito = TextEditingController();
  bool _carregando = true;
  bool _salvando = false;

  @override
  void initState() {
    super.initState();
    _credito.addListener(() => setState(() {}));
    _repo
        .configuracao()
        .then((c) {
          _credito.text = textoNumero(c.taxaCredito);
          _debito.text = textoNumero(c.taxaDebito);
        })
        .whenComplete(() {
          if (mounted) setState(() => _carregando = false);
        });
  }

  @override
  void dispose() {
    _credito.dispose();
    _debito.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    final c = numeroDe(_credito.text);
    final d = numeroDe(_debito.text);
    if (c < 0 || c > 20 || d < 0 || d > 20) {
      Get.snackbar('Confira', 'As taxas devem ficar entre 0% e 20%');
      return;
    }
    setState(() => _salvando = true);
    try {
      await _repo.salvarConfiguracao({
        'pagamento_taxa_credito': c,
        'pagamento_taxa_debito': d,
      });
      Get.back();
      Get.snackbar('Pronto', 'Taxas salvas');
    } on PostgrestException catch (e) {
      Get.snackbar('Não foi possível salvar', e.message);
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final taxa = numeroDe(_credito.text);
    final valorTaxa = 20 * taxa / 100;

    return ConfigScaffold(
      titulo: 'Pagamento',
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
                text: 'Taxas da maquininha descontadas de cada venda no cartão',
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
                        LucideIcons.credit_card,
                        size: 18,
                        color: AppColors.darkMocha420,
                      ),
                      Expanded(
                        child: ConfigNumero(
                          texto: 'Crédito',
                          controller: _credito,
                          sufixo: '%',
                          decimal: true,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    spacing: 10,
                    children: [
                      const Icon(
                        LucideIcons.credit_card,
                        size: 18,
                        color: AppColors.darkMocha420,
                      ),
                      Expanded(
                        child: ConfigNumero(
                          texto: 'Débito',
                          controller: _debito,
                          sufixo: '%',
                          decimal: true,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ConfigAviso(
                'Exemplo: venda de R\$ 20,00 no crédito → taxa ${Moeda.formatar(valorTaxa)} '
                '→ líquido ${Moeda.formatar(20 - valorTaxa)}',
              ),
              AppText(
                text:
                    'Vale para as vendas novas; as antigas ficam com a taxa da época.',
                fontSize: 12,
                color: AppColors.darkMocha150,
              ),
            ],
    );
  }
}
