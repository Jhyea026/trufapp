import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/core/components/_dialogs/_defaults/cards/card_bottom_sheet.dart';
import 'package:trufapp/app/core/components/_dialogs/_defaults/cards/card_modal.dart';
import 'package:trufapp/app/core/components/_dialogs/bottomsheets/bts_informacoes_cliente.dart';
import 'package:trufapp/app/core/components/_dialogs/bottomsheets/novo_cliente/novo_cliente_controller.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/services/settings/configuracao_cliente.dart';
import 'package:trufapp/app/core/components/custom_button.dart';
import 'package:trufapp/app/core/components/custom_text_field.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/utils/telefone.dart';

/// Painel "Novo cliente".
///
/// Ao cadastrar, fecha devolvendo o Cliente criado:
///   final cliente = await Get.bottomSheet(... BtsNovoCliente() ...);
///
/// [abrirInformacoesAoSalvar]: depois de salvar, abre "Informações do
/// cliente", como antes. A nova venda passa falso, porque só quer o
/// cliente de volta para selecioná-lo.
///
/// [permitirUsarExistente]: se o telefone já for de alguém, mostra o
/// botão "Usar Fulano", que fecha o painel devolvendo esse cliente.
/// A nova venda passa verdadeiro.
///
/// [editarCliente]: o modo de edição ainda não grava nada. Será ligado
/// quando a tela de Clientes for ajustada.
class BtsNovoCliente extends StatefulWidget {
  final bool? editarCliente;
  final bool abrirInformacoesAoSalvar;
  final bool permitirUsarExistente;

  const BtsNovoCliente({
    super.key,
    this.editarCliente = false,
    this.abrirInformacoesAoSalvar = true,
    this.permitirUsarExistente = false,
  });

  @override
  State<BtsNovoCliente> createState() => _BtsNovoClienteState();
}

class _BtsNovoClienteState extends State<BtsNovoCliente> {
  // Um controller por painel aberto: nasce com o painel e some com ele.
  final NovoClienteController controller = NovoClienteController();

  bool get _editando => widget.editarCliente == true;

  @override
  void dispose() {
    controller.onClose(); // libera os campos de texto
    super.dispose();
  }

  Future<void> _aoTocarNoBotao() async {
    if (_editando) {
      // Edição ainda não implementada: mantém o comportamento antigo.
      _fecharEAbrirInformacoes();
      return;
    }

    final cliente = await controller.salvar();
    if (cliente == null) return; // erro já aparece na tela

    // Fecha o painel devolvendo o cliente para quem abriu.
    Get.back(result: cliente);

    if (widget.abrirInformacoesAoSalvar) _abrirInformacoes();
  }

  void _fecharEAbrirInformacoes() {
    if (Get.isBottomSheetOpen ?? false) Get.back();
    _abrirInformacoes();
  }

  void _abrirInformacoes() {
    if (Get.width > 600) {
      Get.dialog(CardModal(filho: BtsInformacoesCliente()));
    } else {
      Get.bottomSheet(
        CardBottomSheet(filho: BtsInformacoesCliente()),
        isScrollControlled: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 40, left: 20, right: 20),
      child: Column(
        children: [
          AppText(
            text: _editando ? 'Editar cliente' : 'Novo cliente',
            color: AppColors.darkMocha240,
            fontSize: 28,
            fontWeight: AppFontsWeight.bold,
          ),
          const SizedBox(height: 24),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              const _Rotulo('Nome'),
              _Campo(
                hintText: 'Fulano de tal...',
                controller: controller.nomeController,
                onChanged: controller.limparErroNome,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
              ),
              Obx(() => _Erro(controller.erroNome.value)),

              // Apartamento: só com a configuração ligada; o nome do
              // campo também vem da configuração.
              Obx(() {
                final config = ConfiguracaoCliente.to;
                if (!config.unidadeAtiva.value) return const SizedBox.shrink();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8,
                  children: [
                    _Rotulo(config.unidadeNome.value, opcional: true),
                    _Campo(
                      hintText: '302',
                      controller: controller.unidadeController,
                      textCapitalization: TextCapitalization.characters,
                    ),
                  ],
                );
              }),

              const _Rotulo('Apelido', opcional: true),
              _Campo(
                hintText: 'Fulano de tal...',
                controller: controller.apelidoController,
                textCapitalization: TextCapitalization.words,
              ),

              const _Rotulo('Endereço', opcional: true),
              _Campo(
                hintText: 'Rua x, Nº 1232...',
                controller: controller.enderecoController,
                textCapitalization: TextCapitalization.sentences,
              ),

              const _Rotulo('Telefone'),
              _Campo(
                hintText: '(99) 9 9999-9999',
                controller: controller.telefoneController,
                onChanged: controller.aoMudarTelefone,
                keyboardType: TextInputType.phone,
                inputFormatters: [TelefoneInputFormatter()],
              ),
              Obx(() => _Erro(controller.erroTelefone.value)),
              Obx(() {
                final existente = controller.clienteExistente.value;
                if (existente == null || !widget.permitirUsarExistente) {
                  return const SizedBox.shrink();
                }
                return _BotaoUsarExistente(
                  nome: existente.nome,
                  onTap: () => Get.back(result: existente),
                );
              }),

              const _Rotulo('Observação', opcional: true),
              _Campo(
                hintText: 'Adicione uma observação...',
                controller: controller.observacaoController,
                textCapitalization: TextCapitalization.sentences,
                // Último campo: o botão do teclado vira "concluir" e salva.
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _aoTocarNoBotao(),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Obx(() => _Erro(controller.erroGeral.value)),
          const SizedBox(height: 8),
          Obx(
            () => CustomButton(
              texto: _editando ? 'Salvar' : 'Cadastrar cliente',
              altura: 47,
              carregando: controller.salvando.value,
              corFundo: AppColors.darkMocha420,
              corHover: AppColors.darkMocha430,
              corTexto: AppColors.lightMocha10,
              // Nulo enquanto salva: o botão não responde ao toque.
              acao: controller.salvando.value ? null : _aoTocarNoBotao,
            ),
          ),
        ],
      ),
    );
  }
}

/// Título de um campo, com "(Opcional)" quando for o caso.
class _Rotulo extends StatelessWidget {
  final String texto;
  final bool opcional;

  const _Rotulo(this.texto, {this.opcional = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AppText(
          text: texto,
          color: AppColors.darkMocha240,
          fontSize: 18,
          fontWeight: AppFontsWeight.semiBold,
          textAlign: TextAlign.start,
        ),
        if (opcional)
          AppText(
            text: ' (Opcional)',
            color: AppColors.darkMocha240,
            fontSize: 14,
            fontWeight: AppFontsWeight.regular,
            textAlign: TextAlign.start,
          ),
      ],
    );
  }
}

/// Campo de texto com o visual que o cadastro já usava.
/// Por padrão, o botão do teclado é "próximo" e pula para o campo seguinte.
class _Campo extends StatelessWidget {
  final String hintText;
  final TextEditingController controller;
  final VoidCallback? onChanged;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final bool autofocus;
  final TextCapitalization textCapitalization;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;

  const _Campo({
    required this.hintText,
    required this.controller,
    this.onChanged,
    this.keyboardType,
    this.inputFormatters,
    this.autofocus = false,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      hintText: hintText,
      controller: controller,
      onChanged: onChanged,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      autofocus: autofocus,
      textCapitalization: textCapitalization,
      textInputAction: textInputAction,
      onSubmitted: onSubmitted,
      borderColor: AppColors.darkMocha240,
      colorHint: AppColors.darkMocha150,
      focusBorderColor: AppColors.darkMocha420,
      cursorColor: AppColors.darkMocha410,
      textColor: AppColors.darkMocha420,
    );
  }
}

/// Mensagem de erro em vermelho. Some quando não há erro.
class _Erro extends StatelessWidget {
  final String? mensagem;

  const _Erro(this.mensagem);

  @override
  Widget build(BuildContext context) {
    if (mensagem == null) return const SizedBox.shrink();
    return AppText(
      text: mensagem!,
      fontSize: 14,
      color: AppColors.secondary500,
    );
  }
}

/// Atalho "Usar Fulano" quando o telefone já é de um cliente.
class _BotaoUsarExistente extends StatelessWidget {
  final String nome;
  final VoidCallback onTap;

  const _BotaoUsarExistente({required this.nome, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return CustomButton(
      texto: 'Usar $nome',
      altura: 40,
      corFundo: AppColors.lightMocha30,
      corHover: AppColors.lightMocha40,
      corTexto: AppColors.darkMocha420,
      corBorda: AppColors.darkMocha420,
      acao: onTap,
    );
  }
}
