import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trufapp/app/core/components/app_estado_lista.dart';
import 'package:trufapp/app/core/components/botao_primario.dart';
import 'package:trufapp/app/pages/configuracoes/configuracoes_service.dart';
import 'package:trufapp/app/pages/configuracoes/widgets/config_widgets.dart';
import 'package:trufapp/app/services/settings/configuracao_cliente.dart';

/// Tela 7 · Cliente e comprovante:
///   CADASTRO DO CLIENTE   Campo de unidade (•) · Nome do campo · Sigla
///   COMPROVANTE           Mostrar nome · Mostrar unidade · Mostrar pontos*
///   (*) só aparece com a fidelidade ligada.
class ClienteComprovantePage extends StatefulWidget {
  const ClienteComprovantePage({super.key});

  @override
  State<ClienteComprovantePage> createState() => _ClienteComprovantePageState();
}

class _ClienteComprovantePageState extends State<ClienteComprovantePage> {
  final _repo = ConfiguracoesRepository();
  final _nome = TextEditingController();
  final _sigla = TextEditingController();
  bool _unidade = true;
  bool _mostrarCliente = true;
  bool _mostrarUnidade = true;
  bool _mostrarPontos = true;
  bool _fidelidade = true;
  bool _carregando = true;
  bool _salvando = false;

  @override
  void initState() {
    super.initState();
    _repo
        .configuracao()
        .then((c) {
          _unidade = c.unidadeAtiva;
          _nome.text = c.unidadeNome;
          _sigla.text = c.unidadeSigla;
          _mostrarCliente = c.mostrarCliente;
          _mostrarUnidade = c.mostrarUnidade;
          _mostrarPontos = c.mostrarPontos;
          _fidelidade = c.fidelidadeAtiva;
        })
        .whenComplete(() {
          if (mounted) setState(() => _carregando = false);
        });
  }

  @override
  void dispose() {
    _nome.dispose();
    _sigla.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (_unidade && (_nome.text.trim().isEmpty || _sigla.text.trim().isEmpty)) {
      Get.snackbar('Confira', 'Informe o nome do campo e a sigla');
      return;
    }
    setState(() => _salvando = true);
    try {
      await _repo.salvarConfiguracao({
        'cliente_unidade_ativa': _unidade,
        if (_nome.text.trim().isNotEmpty)
          'cliente_unidade_nome': _nome.text.trim(),
        if (_sigla.text.trim().isNotEmpty)
          'cliente_unidade_sigla': _sigla.text.trim(),
        'comprovante_mostrar_cliente': _mostrarCliente,
        'comprovante_mostrar_unidade': _mostrarUnidade,
        'comprovante_mostrar_pontos': _mostrarPontos,
      });
      // O app guarda essas opções na memória: relê para valer já.
      await ConfiguracaoCliente.to.carregar();
      Get.back();
      Get.snackbar('Pronto', 'Configurações salvas');
    } on PostgrestException catch (e) {
      Get.snackbar('Não foi possível salvar', e.message);
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ConfigScaffold(
      titulo: 'Cliente e comprovante',
      rodape: BotaoPrimario(
        texto: 'Salvar',
        expandir: true,
        carregando: _salvando,
        onPressed: _salvando || _carregando ? null : _salvar,
      ),
      children: _carregando
          ? const [SizedBox(height: 200, child: AppEstadoLista.carregando())]
          : [
              const ConfigSecao('Cadastro do cliente'),
              ConfigCartao(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
                children: [
                  ConfigChave(
                    texto: 'Campo de unidade',
                    apoio: 'Ex.: o apartamento do cliente no prédio',
                    valor: _unidade,
                    onChanged: (v) => setState(() => _unidade = v),
                  ),
                  if (_unidade)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Column(
                        children: [
                          ConfigCampo(
                            rotulo: 'Nome do campo',
                            controller: _nome,
                            dica: 'Apartamento',
                          ),
                          ConfigCampo(
                            rotulo: 'Sigla no selo',
                            controller: _sigla,
                            dica: 'Ap',
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const ConfigSecao('Comprovante do WhatsApp'),
              ConfigCartao(
                children: [
                  ConfigChave(
                    texto: 'Mostrar nome do cliente',
                    valor: _mostrarCliente,
                    onChanged: (v) => setState(() => _mostrarCliente = v),
                  ),
                  if (_unidade)
                    ConfigChave(
                      texto: 'Mostrar unidade',
                      valor: _mostrarUnidade,
                      onChanged: (v) => setState(() => _mostrarUnidade = v),
                    ),
                  if (_fidelidade)
                    ConfigChave(
                      texto: 'Mostrar pontos',
                      apoio: 'Saldo do cliente e quanto falta para o brinde',
                      valor: _mostrarPontos,
                      onChanged: (v) => setState(() => _mostrarPontos = v),
                    ),
                ],
              ),
            ],
    );
  }
}
