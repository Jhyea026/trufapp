import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trufapp/app/core/components/app_estado_lista.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/components/botao_primario.dart';
import 'package:trufapp/app/core/components/campo_telefone.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/pages/configuracoes/configuracoes_service.dart';
import 'package:trufapp/app/pages/configuracoes/widgets/config_widgets.dart';
import 'package:trufapp/app/services/auth/auth_controller.dart';
import 'package:trufapp/app/services/settings/configuracao_cliente.dart';
import 'package:trufapp/app/utils/cep.dart';
import 'package:trufapp/app/utils/paises.dart';
import 'package:trufapp/app/utils/telefone.dart';

/// Configurações › Negócio › Dados da empresa (só admin):
///   Nome da empresa * · Telefone/WhatsApp (com DDI)
///   ENDEREÇO: CEP (preenche o resto sozinho) · Rua · Número · Complemento
///             Bairro · Cidade · UF
///   [Salvar]
class DadosEmpresaPage extends StatefulWidget {
  const DadosEmpresaPage({super.key});

  @override
  State<DadosEmpresaPage> createState() => _DadosEmpresaPageState();
}

class _DadosEmpresaPageState extends State<DadosEmpresaPage> {
  final _repo = ConfiguracoesRepository();

  final _nome = TextEditingController();
  final _telefone = TextEditingController();
  final _cep = TextEditingController();
  final _rua = TextEditingController();
  final _numero = TextEditingController();
  final _complemento = TextEditingController();
  final _bairro = TextEditingController();
  final _cidade = TextEditingController();
  final _uf = TextEditingController();

  Pais _pais = Paises.brasil;
  int? _id;
  bool _carregando = true;
  bool _salvando = false;
  bool _buscandoCep = false;
  String? _avisoCep;
  String? _erroTelefone;
  String? _erro;

  /// Último CEP buscado (para não buscar de novo o mesmo).
  String _cepBuscado = '';

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      final e = await _repo.dadosEmpresa();
      if (e != null) {
        _id = e.id;
        _nome.text = e.nome;
        _pais = Paises.porDdi(e.ddi);
        _telefone.text = _pais.brasil
            ? Telefone.formatar(e.telefone)
            : (e.telefone ?? '');
        _cep.text = Cep.formatar(e.cep);
        _cepBuscado = Cep.digitos(e.cep);
        _rua.text = e.rua ?? '';
        _numero.text = e.numero ?? '';
        _complemento.text = e.complemento ?? '';
        _bairro.text = e.bairro ?? '';
        _cidade.text = e.cidade ?? '';
        _uf.text = e.uf ?? '';
      } else {
        _erro = 'Não foi possível carregar os dados da empresa';
      }
    } catch (_) {
      _erro = 'Não foi possível carregar os dados da empresa';
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  @override
  void dispose() {
    for (final c in [
      _nome,
      _telefone,
      _cep,
      _rua,
      _numero,
      _complemento,
      _bairro,
      _cidade,
      _uf,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  /// A cada letra do CEP: com 8 números, busca e preenche o endereço.
  Future<void> _aoDigitarCep(String texto) async {
    final cep = Cep.digitos(texto);
    setState(() => _avisoCep = null);
    if (cep.length != 8 || cep == _cepBuscado) return;
    _cepBuscado = cep;

    setState(() => _buscandoCep = true);
    final e = await Cep.buscar(cep);
    if (!mounted) return;
    setState(() {
      _buscandoCep = false;
      if (e == null) {
        _avisoCep = 'CEP não encontrado. Preencha o endereço à mão.';
        return;
      }
      _rua.text = e.rua;
      _bairro.text = e.bairro;
      _cidade.text = e.cidade;
      _uf.text = e.uf;
    });
  }

  String? _validar() {
    if (_nome.text.trim().isEmpty) return 'Informe o nome da empresa';
    if (_nome.text.trim().length > 80) return 'Nome da empresa: até 80 letras';
    final cep = Cep.digitos(_cep.text);
    if (cep.isNotEmpty && cep.length != 8) return 'CEP: informe os 8 números';
    final uf = _uf.text.trim();
    if (uf.isNotEmpty && !RegExp(r'^[A-Za-z]{2}$').hasMatch(uf))
      return 'UF: use 2 letras (ex.: SP)';
    return null;
  }

  static String? _vazioNulo(String t) => t.trim().isEmpty ? null : t.trim();

  Future<void> _salvar() async {
    final erroTel = Telefone.erro(_pais, _telefone.text, obrigatorio: false);
    final erro = _validar();
    setState(() {
      _erroTelefone = erroTel;
      _erro = erro;
    });
    if (erro != null || erroTel != null || _id == null) return;

    setState(() => _salvando = true);
    try {
      await _repo.salvarEmpresa(_id!, {
        'nome': _nome.text.trim(),
        'ddi': _pais.ddi,
        'telefone': _vazioNulo(Telefone.apenasDigitos(_telefone.text)),
        'cep': _vazioNulo(Cep.digitos(_cep.text)),
        'rua': _vazioNulo(_rua.text),
        'numero': _vazioNulo(_numero.text),
        'complemento': _vazioNulo(_complemento.text),
        'bairro': _vazioNulo(_bairro.text),
        'cidade': _vazioNulo(_cidade.text),
        'uf': _vazioNulo(_uf.text.toUpperCase()),
      });
      // O nome aparece no cabeçalho e no comprovante: relê para valer já.
      await AuthController.to.carregarPerfil();
      await ConfiguracaoCliente.to.carregar();
      Get.back();
      Get.snackbar('Pronto', 'Dados da empresa salvos');
    } on PostgrestException catch (e) {
      setState(() => _erro = e.message);
    } catch (_) {
      setState(() => _erro = 'Confira a conexão e tente de novo.');
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ConfigScaffold(
      titulo: 'Dados da empresa',
      rodape: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          if (_erro != null)
            AppText(text: _erro!, fontSize: 13, color: Colors.red.shade700),
          BotaoPrimario(
            texto: 'Salvar',
            expandir: true,
            carregando: _salvando,
            onPressed: _salvando || _carregando || _id == null ? null : _salvar,
          ),
        ],
      ),
      children: _carregando
          ? const [SizedBox(height: 200, child: AppEstadoLista.carregando())]
          : [
              const SizedBox(height: 8),
              ConfigCampo(
                rotulo: 'Nome da empresa',
                controller: _nome,
                capitalizacao: TextCapitalization.words,
              ),
              CampoTelefone(
                controller: _telefone,
                pais: _pais,
                rotulo: 'Telefone / WhatsApp',
                onPaisMudou: (p) => setState(() => _pais = p),
                onChanged: () => setState(() => _erroTelefone = null),
                erro: _erroTelefone,
              ),
              const ConfigSecao('Endereço'),
              ConfigCampo(
                rotulo: 'CEP',
                controller: _cep,
                dica: '00000-000',
                teclado: TextInputType.number,
                formatadores: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(8),
                  _MascaraCep(),
                ],
                onChanged: _aoDigitarCep,
              ),
              if (_buscandoCep || _avisoCep != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: AppText(
                    text: _buscandoCep ? 'Buscando o endereço…' : _avisoCep!,
                    fontSize: 12,
                    color: _buscandoCep
                        ? AppColors.darkMocha150
                        : Colors.orange.shade800,
                  ),
                ),
              ConfigCampo(
                rotulo: 'Rua',
                controller: _rua,
                capitalizacao: TextCapitalization.words,
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10,
                children: [
                  Expanded(
                    child: ConfigCampo(rotulo: 'Número', controller: _numero),
                  ),
                  Expanded(
                    flex: 2,
                    child: ConfigCampo(
                      rotulo: 'Complemento',
                      controller: _complemento,
                    ),
                  ),
                ],
              ),
              ConfigCampo(
                rotulo: 'Bairro',
                controller: _bairro,
                capitalizacao: TextCapitalization.words,
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10,
                children: [
                  Expanded(
                    flex: 3,
                    child: ConfigCampo(
                      rotulo: 'Cidade',
                      controller: _cidade,
                      capitalizacao: TextCapitalization.words,
                    ),
                  ),
                  Expanded(
                    child: ConfigCampo(
                      rotulo: 'UF',
                      controller: _uf,
                      capitalizacao: TextCapitalization.characters,
                      formatadores: [
                        FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z]')),
                        LengthLimitingTextInputFormatter(2),
                      ],
                    ),
                  ),
                ],
              ),
            ],
    );
  }
}

/// "01310100" → "01310-100" enquanto digita.
class _MascaraCep extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue antes,
    TextEditingValue depois,
  ) {
    final d = depois.text.replaceAll(RegExp(r'\D'), '');
    final texto = d.length > 5 ? '${d.substring(0, 5)}-${d.substring(5)}' : d;
    return TextEditingValue(
      text: texto,
      selection: TextSelection.collapsed(offset: texto.length),
    );
  }
}
