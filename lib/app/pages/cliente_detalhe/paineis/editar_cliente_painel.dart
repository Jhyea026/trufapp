import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/components/botao_primario.dart';
import 'package:trufapp/app/core/components/custom_text_field.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/pages/clientes/models/cliente_resumo.dart';
import 'package:trufapp/app/services/clientes_service.dart';
import 'package:trufapp/app/services/settings/configuracao_cliente.dart';
import 'package:trufapp/app/utils/moeda.dart';
import 'package:trufapp/app/core/components/campo_telefone.dart';
import 'package:trufapp/app/utils/paises.dart';
import 'package:trufapp/app/utils/telefone.dart';

/// O que aconteceu no painel de edição.
enum ResultadoEdicao { salvo, desativado }

/// Painel "Editar cliente" (aberto pelo lápis do detalhe):
///
///   Editar cliente
///   Nome *          [ João Henrique ]
///   Apartamento     [ 302 ]          ← só com a configuração ligada
///   Telefone *      [ (11) 98765-4321 ]
///   Apelido / Endereço / Observação
///   [ Salvar ]
///   Desativar cliente   (vermelho)
///
/// Desativar: o cliente some das listas e o telefone fica livre; vendas,
/// pontos e brindes continuam guardados. Não deixa desativar quem ainda
/// tem valores a receber.
///
/// Fecha devolvendo o que aconteceu, ou nulo se o usuário desistir.
class EditarClientePainel extends StatefulWidget {
  final ClienteResumo cliente;

  const EditarClientePainel({super.key, required this.cliente});

  static Future<ResultadoEdicao?> abrir(ClienteResumo cliente) {
    return Get.bottomSheet<ResultadoEdicao>(
      EditarClientePainel(cliente: cliente),
      isScrollControlled: true,
      backgroundColor: AppColors.lightMocha10,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    );
  }

  @override
  State<EditarClientePainel> createState() => _EditarClientePainelState();
}

class _EditarClientePainelState extends State<EditarClientePainel> {
  static const _vermelho = Color(0xFFB3261E);

  final _repository = ClientesRepository();

  late final _nome = TextEditingController(text: widget.cliente.nome);
  late final _unidade = TextEditingController(
    text: widget.cliente.unidade ?? '',
  );
  late Pais _pais = Paises.porDdi(widget.cliente.ddi);
  late final _telefone = TextEditingController(
    text: _pais.brasil
        ? Telefone.formatar(widget.cliente.telefone)
        : (widget.cliente.telefone ?? ''),
  );
  late final _apelido = TextEditingController(
    text: widget.cliente.apelido ?? '',
  );
  late final _endereco = TextEditingController(
    text: widget.cliente.endereco ?? '',
  );
  late final _observacao = TextEditingController(
    text: widget.cliente.observacao ?? '',
  );

  bool _salvando = false;
  String? _erroNome;
  String? _erroTelefone;
  String? _erroGeral;

  @override
  void dispose() {
    for (final c in [
      _nome,
      _unidade,
      _telefone,
      _apelido,
      _endereco,
      _observacao,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _salvar() async {
    if (_salvando) return;
    final nome = _nome.text.trim();
    final telefone = Telefone.apenasDigitos(_telefone.text);

    setState(() {
      _erroNome = nome.length < 2 ? 'Digite o nome do cliente' : null;
      _erroTelefone = telefone.isEmpty
          ? 'Digite o telefone do cliente'
          : Telefone.erro(_pais, telefone);
      _erroGeral = null;
    });
    if (_erroNome != null || _erroTelefone != null) return;

    setState(() => _salvando = true);
    try {
      final dono = await _repository.telefoneEmUso(
        telefone,
        exceto: widget.cliente.id,
        ddi: _pais.ddi,
      );
      if (dono != null) {
        setState(() => _erroTelefone = 'Esse telefone já é do cliente $dono');
        return;
      }
      await _repository.atualizarCliente(
        id: widget.cliente.id,
        nome: nome,
        telefone: telefone,
        ddi: _pais.ddi,
        unidade: _unidade.text,
        apelido: _apelido.text,
        endereco: _endereco.text,
        observacao: _observacao.text,
      );
      Get.back(result: ResultadoEdicao.salvo);
    } on PostgrestException catch (e) {
      setState(
        () => e.code == '23505'
            ? _erroTelefone = 'Esse telefone já está cadastrado'
            : _erroGeral = 'Não foi possível salvar. Tente de novo.',
      );
    } catch (_) {
      setState(
        () => _erroGeral = 'Não foi possível salvar. Confira a internet.',
      );
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  Future<void> _desativar() async {
    final c = widget.cliente;
    if (c.temFiado) {
      setState(
        () => _erroGeral =
            'Este cliente ainda tem ${Moeda.formatar(c.fiadoTotal)} a receber. '
            'Receba antes de desativar.',
      );
      return;
    }

    final confirmou = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: AppColors.lightMocha10,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const AppText(
          text: 'Desativar cliente?',
          fontSize: 19,
          fontWeight: AppFontsWeight.bold,
          color: AppColors.darkMocha240,
        ),
        content: AppText(
          text:
              '${c.nome} vai sumir das listas e o telefone fica livre para '
              'outro cadastro. As vendas, os pontos e os brindes continuam '
              'guardados.',
          fontSize: 15,
          color: AppColors.darkMocha150,
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const AppText(
              text: 'Voltar',
              fontSize: 15,
              fontWeight: AppFontsWeight.semiBold,
              color: AppColors.darkMocha420,
            ),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const AppText(
              text: 'Desativar',
              fontSize: 15,
              fontWeight: AppFontsWeight.semiBold,
              color: _vermelho,
            ),
          ),
        ],
      ),
    );
    if (confirmou != true) return;

    setState(() => _salvando = true);
    try {
      await _repository.desativarCliente(c.id);
      Get.back(result: ResultadoEdicao.desativado);
    } catch (_) {
      setState(() => _erroGeral = 'Não foi possível desativar. Tente de novo.');
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = ConfiguracaoCliente.to;

    return SafeArea(
      child: Padding(
        // Sobe junto com o teclado.
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.darkMocha140,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const AppText(
                text: 'Editar cliente',
                fontSize: 20,
                fontWeight: AppFontsWeight.bold,
                color: AppColors.darkMocha240,
              ),
              const SizedBox(height: 4),
              _rotulo('Nome'),
              _campo(
                _nome,
                'Fulano de tal...',
                maiusculas: TextCapitalization.words,
              ),
              if (_erroNome != null) _erro(_erroNome!),
              Obx(
                () => !config.unidadeAtiva.value
                    ? const SizedBox.shrink()
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 8,
                        children: [
                          _rotulo(config.unidadeNome.value, opcional: true),
                          _campo(
                            _unidade,
                            '302',
                            maiusculas: TextCapitalization.characters,
                          ),
                        ],
                      ),
              ),
              _rotulo('Telefone'),
              CampoTelefone(
                rotulo: null,
                controller: _telefone,
                pais: _pais,
                onPaisMudou: (p) => setState(() => _pais = p),
                onChanged: () => setState(() {
                  _erroTelefone = null;
                  _erroGeral = null;
                }),
                erro: _erroTelefone,
              ),
              _rotulo('Apelido', opcional: true),
              _campo(
                _apelido,
                'Como é conhecido',
                maiusculas: TextCapitalization.words,
              ),
              _rotulo('Endereço', opcional: true),
              _campo(
                _endereco,
                'Rua x, Nº 123',
                maiusculas: TextCapitalization.sentences,
              ),
              _rotulo('Observação', opcional: true),
              _campo(
                _observacao,
                'Adicione uma observação...',
                maiusculas: TextCapitalization.sentences,
              ),
              if (_erroGeral != null) ...[
                const SizedBox(height: 4),
                _erro(_erroGeral!),
              ],
              const SizedBox(height: 8),
              BotaoPrimario(
                texto: 'Salvar',
                expandir: true,
                carregando: _salvando,
                onPressed: _salvar,
              ),
              TextButton(
                onPressed: _salvando ? null : _desativar,
                child: const AppText(
                  text: 'Desativar cliente',
                  fontSize: 15,
                  fontWeight: AppFontsWeight.semiBold,
                  color: _vermelho,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _rotulo(String texto, {bool opcional = false}) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: AppText(
      text: opcional ? '$texto (opcional)' : texto,
      fontSize: 15,
      fontWeight: AppFontsWeight.semiBold,
      color: AppColors.darkMocha240,
    ),
  );

  Widget _erro(String texto) =>
      AppText(text: texto, fontSize: 13, color: _vermelho);

  Widget _campo(
    TextEditingController controller,
    String dica, {
    TextInputType? teclado,
    List<TextInputFormatter>? formatadores,
    TextCapitalization maiusculas = TextCapitalization.none,
  }) {
    return CustomTextField(
      hintText: dica,
      controller: controller,
      onChanged: () => setState(() {
        _erroNome = null;
        _erroTelefone = null;
        _erroGeral = null;
      }),
      keyboardType: teclado,
      inputFormatters: formatadores,
      textCapitalization: maiusculas,
      textInputAction: TextInputAction.next,
      height: 48,
      fillColor: Colors.white,
      fontSize: 15,
      fontWeight: AppFontsWeight.regular,
      borderRadius: BorderRadius.circular(12),
      borderColor: AppColors.darkMocha450,
      focusBorderColor: AppColors.darkMocha420,
      textColor: AppColors.darkMocha240,
      colorHint: AppColors.darkMocha150,
      cursorColor: AppColors.darkMocha420,
    );
  }
}
