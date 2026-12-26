import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/core/components/_dialogs/_defaults/cards/card_bottom_sheet.dart';
import 'package:trufapp/app/core/components/_dialogs/_defaults/cards/card_modal.dart';
import 'package:trufapp/app/core/components/_dialogs/bottomsheets/bts_informacoes_cliente.dart';
import 'package:trufapp/app/core/components/_dialogs/bottomsheets/novo_cliente/novo_cliente_controller.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/components/botao_primario.dart';
import 'package:trufapp/app/core/components/campo_telefone.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/services/settings/configuracao_cliente.dart';

/// Painel "Novo cliente" (redesenhado em 26/12), usado em Clientes e na
/// Nova venda:
///
///   Novo cliente                                   ✕
///   Nome
///   Telefone        [🇧🇷 +55 ⌄] [(11) 9 9999-8888]
///   Apartamento · opcional   Apelido · opcional
///   MAIS INFORMAÇÕES · opcional  ┌ Endereço · Observação ┐
///   [ Cadastrar cliente ]
///
/// Ao cadastrar, fecha devolvendo o Cliente criado:
///   final cliente = await Get.bottomSheet(... BtsNovoCliente() ...);
///
/// [abrirInformacoesAoSalvar]: depois de salvar, abre "Informações do
/// cliente". A nova venda passa falso (só quer o cliente de volta).
/// [permitirUsarExistente]: telefone já cadastrado mostra "Usar Fulano",
/// que fecha devolvendo esse cliente. A nova venda passa verdadeiro.
/// [editarCliente]: mantido por compatibilidade (a edição de verdade fica
/// em Clientes → detalhe → Editar).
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
      _fecharEAbrirInformacoes();
      return;
    }

    final cliente = await controller.salvar();
    if (cliente == null) return; // erro já aparece na tela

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
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // CABEÇALHO
          Row(
            children: [
              Expanded(
                child: AppText(
                  text: _editando ? 'Editar cliente' : 'Novo cliente',
                  fontSize: 20,
                  fontWeight: AppFontsWeight.bold,
                  color: AppColors.darkMocha240,
                ),
              ),
              IconButton(
                onPressed: () => Get.back(),
                icon: const Icon(LucideIcons.x, color: AppColors.darkMocha240),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // NOME
          Obx(
            () => _Campo(
              rotulo: 'Nome',
              dica: 'Nome do cliente',
              controller: controller.nomeController,
              onChanged: controller.limparErroNome,
              autofocus: true,
              capitalizacao: TextCapitalization.words,
              erro: controller.erroNome.value,
            ),
          ),

          // TELEFONE COM PAÍS
          Obx(
            () => CampoTelefone(
              controller: controller.telefoneController,
              pais: controller.pais.value,
              onPaisMudou: controller.aoMudarPais,
              onChanged: controller.aoMudarTelefone,
              textInputAction: TextInputAction.next,
              erro: controller.clienteExistente.value == null ? controller.erroTelefone.value : null,
            ),
          ),

          // TELEFONE JÁ CADASTRADO
          Obx(() {
            final existente = controller.clienteExistente.value;
            if (existente == null) return const SizedBox.shrink();
            final ap = ConfiguracaoCliente.to.textoUnidade(existente.unidade);
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: [
                  Row(
                    spacing: 10,
                    children: [
                      _Iniciais(existente.nome),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText(
                              text: 'Esse telefone já é de ${existente.nome}',
                              fontSize: 14,
                              fontWeight: AppFontsWeight.semiBold,
                              color: Colors.brown.shade800,
                            ),
                            if (ap != null) AppText(text: ap, fontSize: 12, color: Colors.brown.shade600),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (widget.permitirUsarExistente)
                    OutlinedButton(
                      onPressed: () => Get.back(result: existente),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.darkMocha420,
                        backgroundColor: AppColors.lightMocha10,
                        side: const BorderSide(color: AppColors.darkMocha420),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text('Usar ${existente.nome}', style: const TextStyle(fontWeight: FontWeight.w600)),
                    ),
                ],
              ),
            );
          }),

          // APARTAMENTO + APELIDO
          Obx(() {
            final config = ConfiguracaoCliente.to;
            final apelido = _Campo(
              rotulo: 'Apelido',
              opcional: true,
              dica: 'Ex.: Maria do 302',
              controller: controller.apelidoController,
              capitalizacao: TextCapitalization.words,
            );
            if (!config.unidadeAtiva.value) return apelido;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                Expanded(
                  flex: 2,
                  child: _Campo(
                    rotulo: config.unidadeNome.value,
                    opcional: true,
                    dica: '302',
                    controller: controller.unidadeController,
                    capitalizacao: TextCapitalization.characters,
                  ),
                ),
                Expanded(flex: 3, child: apelido),
              ],
            );
          }),

          // MAIS INFORMAÇÕES
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 4, 2, 6),
            child: Row(
              children: [
                AppText(
                  text: 'MAIS INFORMAÇÕES',
                  fontSize: 12,
                  fontWeight: AppFontsWeight.semiBold,
                  color: AppColors.darkMocha150,
                ),
                AppText(text: ' · opcional', fontSize: 12, color: AppColors.darkMocha450),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            decoration: BoxDecoration(
              color: AppColors.lightMocha30,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                _Campo(
                  rotulo: 'Endereço',
                  dica: 'Rua, número, bloco...',
                  controller: controller.enderecoController,
                  capitalizacao: TextCapitalization.sentences,
                ),
                _Campo(
                  rotulo: 'Observação',
                  dica: 'Alergia, preferências...',
                  controller: controller.observacaoController,
                  capitalizacao: TextCapitalization.sentences,
                  linhas: 2,
                  acaoTeclado: TextInputAction.done,
                  onSubmitted: (_) => _aoTocarNoBotao(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          Obx(() {
            final erro = controller.erroGeral.value;
            if (erro == null) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AppText(text: erro, fontSize: 13, color: Colors.red.shade700),
            );
          }),
          Obx(() {
            final bloqueado = controller.salvando.value || controller.clienteExistente.value != null;
            return BotaoPrimario(
              texto: _editando ? 'Salvar' : 'Cadastrar cliente',
              expandir: true,
              carregando: controller.salvando.value,
              onPressed: bloqueado ? null : _aoTocarNoBotao,
            );
          }),
        ],
      ),
    );
  }
}

/// Campo com rótulo pequeno em cima (mesmo estilo das Configurações).
class _Campo extends StatelessWidget {
  final String rotulo;
  final String? dica;
  final bool opcional;
  final TextEditingController controller;
  final VoidCallback? onChanged;
  final bool autofocus;
  final TextCapitalization capitalizacao;
  final TextInputAction acaoTeclado;
  final ValueChanged<String>? onSubmitted;
  final String? erro;
  final int linhas;

  const _Campo({
    required this.rotulo,
    required this.controller,
    this.dica,
    this.opcional = false,
    this.onChanged,
    this.autofocus = false,
    this.capitalizacao = TextCapitalization.none,
    this.acaoTeclado = TextInputAction.next,
    this.onSubmitted,
    this.erro,
    this.linhas = 1,
  });

  @override
  Widget build(BuildContext context) {
    final corBorda = erro != null ? Colors.red.shade700 : AppColors.darkMocha450;
    OutlineInputBorder borda(Color c, [double w = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: c, width: w),
        );

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Row(
            children: [
              AppText(text: rotulo, fontSize: 12, color: AppColors.darkMocha150),
              if (opcional) AppText(text: ' · opcional', fontSize: 12, color: AppColors.darkMocha450),
            ],
          ),
          TextField(
            controller: controller,
            autofocus: autofocus,
            textCapitalization: capitalizacao,
            textInputAction: linhas > 1 ? TextInputAction.newline : acaoTeclado,
            onSubmitted: onSubmitted,
            onChanged: (_) => onChanged?.call(),
            minLines: linhas,
            maxLines: linhas,
            cursorColor: AppColors.darkMocha410,
            style: const TextStyle(fontSize: 15, color: AppColors.darkMocha240),
            decoration: InputDecoration(
              hintText: dica,
              hintStyle: const TextStyle(color: AppColors.darkMocha450),
              isDense: true,
              filled: true,
              fillColor: AppColors.lightMocha10,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
              enabledBorder: borda(corBorda),
              focusedBorder: borda(erro != null ? Colors.red.shade700 : AppColors.darkMocha420, 1.5),
            ),
          ),
          if (erro != null) AppText(text: erro!, fontSize: 12, color: Colors.red.shade700),
        ],
      ),
    );
  }
}

class _Iniciais extends StatelessWidget {
  final String nome;
  const _Iniciais(this.nome);

  @override
  Widget build(BuildContext context) {
    final partes = nome.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    final ini = partes.isEmpty
        ? '?'
        : partes.length == 1
            ? partes.first[0].toUpperCase()
            : (partes.first[0] + partes.last[0]).toUpperCase();
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.darkMocha410),
      child: AppText(text: ini, fontSize: 13, fontWeight: AppFontsWeight.semiBold, color: AppColors.lightMocha10),
    );
  }
}
