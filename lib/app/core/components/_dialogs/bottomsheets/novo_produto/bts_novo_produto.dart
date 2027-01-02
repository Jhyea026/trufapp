import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/core/components/_dialogs/bottomsheets/novo_produto/novo_produto_controller.dart';
import 'package:trufapp/app/core/components/app_segmentos.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/components/botao_primario.dart';
import 'package:trufapp/app/core/components/image_picker_field.dart';
import 'package:trufapp/app/core/models/produto_model.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/utils/moeda.dart';

/// Cadastro / edição de produto (tela 4 do modelo aprovado):
///
///   Editar produto                         ✕
///   [foto]
///   Nome          [ Trufa              ]
///   Sabor         [ Maracujá           ]
///   Categoria     [ Trufas           ⌄ ]  → lista abre logo abaixo
///   Peso (g) [ 25 ]     Preço [ R$ 5,00 ]
///   Origem   [ Fabricado | Comprado ]
///   ┌ Custo (estrutura de custo)      — ┐
///   ┌ Conta pontos                  (•) ┐
///   │  Pontos por item           [ 1 ]  │
///   │ Vale como brinde              (•) │
///   │  Meta                      [ 10 ] │
///   └ Ativo                         (•) ┘
///   [            Salvar               ]
///
/// Categorias são criadas em Configurações → Categorias (tela futura).
/// O estoque não muda aqui: aba Estoque → Movimentar.
class BtsNovoProduto extends StatelessWidget {
  final bool? editaProduto;
  final int? idProdutoEdicao;

  const BtsNovoProduto({
    super.key,
    this.editaProduto = false,
    this.idProdutoEdicao,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<NovoProdutoController>(
      init: NovoProdutoController(idProdutoEdicao: idProdutoEdicao),
      builder: (c) {
        if (c.carregandoProduto.value) {
          return const Padding(
            padding: EdgeInsets.all(40),
            child: Center(
              child: CircularProgressIndicator(color: AppColors.darkMocha420),
            ),
          );
        }

        // ── blocos do formulário (os mesmos no celular e no desktop) ──
        final cabecalho = Row(
          children: [
            Expanded(
              child: AppText(
                text: editaProduto == true ? 'Editar produto' : 'Novo produto',
                color: AppColors.darkMocha240,
                fontSize: 20,
                fontWeight: AppFontsWeight.bold,
              ),
            ),
            IconButton(
              onPressed: () => Get.back(),
              icon: const Icon(LucideIcons.x, color: AppColors.darkMocha240),
            ),
          ],
        );

        // FOTO pequena com "Trocar foto" ao lado
        final foto = ImagePickerField(
          compacto: true,
          imagemUrlAtual: c.imagemUrlAtual,
          onImagemSelecionada: (bytes, nomeArquivo) {
            c.definirImagem(bytes, nomeArquivo);
          },
        );

        // NOME, DESCRIÇÃO, CATEGORIA, MEDIDA, PREÇO E CÓDIGO
        final dados = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _Rotulo('Nome'),
            _Campo(
              controller: c.nomeController,
              dica: 'Ex.: Trufa de maracujá, Camiseta básica',
            ),
            const SizedBox(height: 12),
            const _Rotulo('Descrição', opcional: true),
            _Campo(
              controller: c.descricaoController,
              dica: 'Ingredientes, material, detalhes...',
              linhas: 2,
            ),
            const SizedBox(height: 12),
            // CATEGORIA (dropdown que abre embaixo)
            const _Rotulo('Categoria'),
            Obx(() {
              // lê tudo que muda a lista, para o Obx redesenhar
              c.carregandoCategorias.value;
              c.categorias.length;
              return _Categoria(controller: c, aberta: c.categoriaAberta.value);
            }),
            const SizedBox(height: 12),
            Row(
              spacing: 12,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _Rotulo('Medida', opcional: true),
                      Row(
                        spacing: 6,
                        children: [
                          Expanded(
                            child: _Campo(
                              controller: c.medidaController,
                              dica: '0',
                              teclado: const TextInputType.numberWithOptions(decimal: true),
                            ),
                          ),
                          SizedBox(
                            width: 78,
                            child: Obx(() => _Unidade(
                                  valor: c.medidaUnidade.value,
                                  onChanged: (u) => c.medidaUnidade.value = u,
                                )),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _Rotulo('Preço'),
                      _Campo(
                        controller: c.precoController,
                        dica: '0,00',
                        prefixo: 'R\$ ',
                        teclado: const TextInputType.numberWithOptions(decimal: true),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const _Rotulo('Código', opcional: true),
            _Campo(controller: c.codigoController, dica: 'SKU ou código de barras'),
          ],
        );

        // ORIGEM, CUSTO, PONTOS, BRINDE E ATIVO
        final regras = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _Rotulo('Origem'),
            Obx(
              () => AppSegmentos<OrigemProduto>(
                opcoes: const [
                  Segmento(OrigemProduto.fabricado, 'Produção própria'),
                  Segmento(OrigemProduto.comprado, 'Revenda'),
                ],
                atual: c.origem.value,
                onSelecionar: (o) => c.origem.value = o,
              ),
            ),
            const SizedBox(height: 8),
            // CUSTO (só leitura)
            Obx(
              () => _Quadro(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: AppText(
                          text: c.origem.value == OrigemProduto.comprado
                              ? 'Custo médio das compras'
                              : 'Custo (ficha de custo)',
                          fontSize: 13,
                          color: AppColors.darkMocha150,
                        ),
                      ),
                      AppText(
                        text: c.custo == null ? '—' : Moeda.formatar(c.custo!),
                        fontSize: 15,
                        fontWeight: AppFontsWeight.semiBold,
                        color: AppColors.darkMocha240,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Obx(
              () => _Quadro(
                children: [
                  _Chave(
                    texto: 'Conta pontos',
                    valor: c.contaPontos.value,
                    onChanged: (v) => c.contaPontos.value = v,
                  ),
                  if (c.contaPontos.value)
                    _SubCampo(
                      titulo: 'Pontos por item',
                      dica: 'Vazio = padrão (1)',
                      placeholder: '1',
                      controller: c.pontosGanhosController,
                    ),
                  _Chave(
                    texto: 'Vale como brinde',
                    valor: c.valeBrinde.value,
                    onChanged: (v) => c.valeBrinde.value = v,
                  ),
                  if (c.valeBrinde.value)
                    _SubCampo(
                      titulo: 'Meta',
                      dica: 'Pontos para trocar',
                      placeholder: '10',
                      controller: c.metaBrindeController,
                    ),
                  _Chave(
                    texto: 'Ativo',
                    valor: c.ativo.value,
                    onChanged: (v) => c.ativo.value = v,
                  ),
                  if (!c.ativo.value)
                    AppText(
                      text: 'Inativo não aparece na Nova venda nem nos brindes',
                      fontSize: 12,
                      color: AppColors.darkMocha150,
                    ),
                ],
              ),
            ),
          ],
        );

        final salvar = Obx(
          () => BotaoPrimario(
            texto: 'Salvar',
            expandir: true,
            carregando: c.carregando.value,
            onPressed: c.carregando.value ? null : c.salvarComValidacao,
          ),
        );

        return LayoutBuilder(
          builder: (context, cx) {
            // Janela larga (desktop): duas colunas. Celular: uma coluna.
            final duasColunas = cx.maxWidth >= 700;

            if (duasColunas) {
              return Padding(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    cabecalho,
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 24,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [foto, const SizedBox(height: 12), dados],
                          ),
                        ),
                        Expanded(child: regras),
                      ],
                    ),
                    const SizedBox(height: 20),
                    salvar,
                  ],
                ),
              );
            }

            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  cabecalho,
                  const SizedBox(height: 8),
                  foto,
                  const SizedBox(height: 16),
                  dados,
                  const SizedBox(height: 16),
                  regras,
                  const SizedBox(height: 20),
                  salvar,
                ],
              ),
            );
          },
        );
      },
    );
  }
}

// ───────────────────────── peças da tela ─────────────────────────

const _corBorda = AppColors.darkMocha450;
const _raio = 10.0;

class _Rotulo extends StatelessWidget {
  final String texto;
  final bool opcional;
  const _Rotulo(this.texto, {this.opcional = false});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(
          children: [
            AppText(text: texto, fontSize: 12, color: AppColors.darkMocha150),
            if (opcional)
              AppText(text: ' · opcional', fontSize: 12, color: AppColors.darkMocha450),
          ],
        ),
      );
}

/// Dropdown da unidade da medida: uma unidade por linha.
class _Unidade extends StatelessWidget {
  final String? valor;
  final ValueChanged<String?> onChanged;
  const _Unidade({required this.valor, required this.onChanged});

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<String>(
        initialValue: valor,
        isExpanded: true,
        isDense: true,
        hint: const Text('un.', style: TextStyle(color: AppColors.darkMocha450, fontSize: 15)),
        icon: const Icon(LucideIcons.chevron_down, size: 16, color: AppColors.darkMocha240),
        dropdownColor: AppColors.lightMocha10,
        borderRadius: BorderRadius.circular(_raio),
        style: const TextStyle(fontSize: 15, color: AppColors.darkMocha240),
        decoration: _decoracao(dica: '').copyWith(
          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        ),
        items: [
          // Em branco: produto sem medida (não aparece nas telas).
          const DropdownMenuItem<String>(value: null, child: Text('—')),
          for (final u in UnidadeMedida.todas)
            DropdownMenuItem(value: u, child: Text(u)),
        ],
        onChanged: onChanged,
      );
}

/// Campo de texto do modelo: borda fina, cantos 10, sem rótulo interno.
class _Campo extends StatelessWidget {
  final TextEditingController controller;
  final String dica;
  final String? prefixo;
  final TextInputType? teclado;
  final int linhas;

  const _Campo({
    required this.controller,
    required this.dica,
    this.prefixo,
    this.teclado,
    this.linhas = 1,
  });

  @override
  Widget build(BuildContext context) => TextField(
        controller: controller,
        keyboardType: linhas > 1 ? TextInputType.multiline : teclado,
        minLines: linhas,
        maxLines: linhas,
        textCapitalization:
            teclado == null ? TextCapitalization.sentences : TextCapitalization.none,
        cursorColor: AppColors.darkMocha410,
        style: const TextStyle(fontSize: 15, color: AppColors.darkMocha240),
        decoration: _decoracao(dica: dica, prefixo: prefixo),
      );
}

InputDecoration _decoracao({required String dica, String? prefixo}) => InputDecoration(
      hintText: dica,
      hintStyle: const TextStyle(color: AppColors.darkMocha450),
      prefixText: prefixo,
      prefixStyle: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: AppColors.darkMocha240,
      ),
      isDense: true,
      filled: true,
      fillColor: AppColors.lightMocha10,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_raio),
        borderSide: const BorderSide(color: _corBorda),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_raio),
        borderSide: const BorderSide(color: AppColors.darkMocha420, width: 1.5),
      ),
    );

/// Campo de categoria: toca e a lista abre logo abaixo, com a escolhida
/// marcada. Sem categorias, mostra o aviso para cadastrar em Configurações.
class _Categoria extends StatelessWidget {
  final NovoProdutoController controller;
  final bool aberta;
  const _Categoria({required this.controller, required this.aberta});

  @override
  Widget build(BuildContext context) {
    final c = controller;

    if (c.carregandoCategorias.value) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 10),
        child: SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.darkMocha420),
        ),
      );
    }

    if (c.categorias.isEmpty) {
      return _Quadro(children: [
        AppText(
          text: 'Cadastre uma categoria em Configurações → Categorias',
          fontSize: 13,
          color: AppColors.darkMocha150,
        ),
      ]);
    }

    final nome = c.nomeCategoria;

    return Column(
      spacing: 6,
      children: [
        Material(
          color: AppColors.lightMocha10,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_raio),
            side: BorderSide(
              color: aberta ? AppColors.darkMocha420 : _corBorda,
              width: aberta ? 1.5 : 1,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(_raio),
            onTap: () => c.categoriaAberta.toggle(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: AppText(
                      text: nome ?? 'Escolha a categoria',
                      fontSize: 15,
                      color: nome == null ? AppColors.darkMocha450 : AppColors.darkMocha240,
                    ),
                  ),
                  Icon(
                    aberta ? LucideIcons.chevron_up : LucideIcons.chevron_down,
                    size: 18,
                    color: AppColors.darkMocha240,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (aberta)
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.lightMocha10,
              borderRadius: BorderRadius.circular(_raio),
              border: Border.all(color: AppColors.darkMocha420),
            ),
            child: Column(
              children: [
                for (var i = 0; i < c.categorias.length; i++)
                  _OpcaoCategoria(
                    nome: c.categorias[i].nome,
                    escolhida: c.categorias[i].id == c.categoriaSelecionada,
                    ultima: i == c.categorias.length - 1,
                    onTap: () => c.escolherCategoria(c.categorias[i].id),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _OpcaoCategoria extends StatelessWidget {
  final String nome;
  final bool escolhida;
  final bool ultima;
  final VoidCallback onTap;
  const _OpcaoCategoria({
    required this.nome,
    required this.escolhida,
    required this.ultima,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Material(
        color: escolhida ? AppColors.lightMocha30 : Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              border: ultima
                  ? null
                  : const Border(bottom: BorderSide(color: AppColors.lightMocha40)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: AppText(
                    text: nome,
                    fontSize: 15,
                    fontWeight: escolhida ? AppFontsWeight.semiBold : AppFontsWeight.regular,
                    color: AppColors.darkMocha240,
                  ),
                ),
                if (escolhida)
                  const Icon(LucideIcons.check, size: 18, color: AppColors.darkMocha420),
              ],
            ),
          ),
        ),
      );
}

/// Fundo creme arredondado que agrupa linhas.
class _Quadro extends StatelessWidget {
  final List<Widget> children;
  const _Quadro({required this.children});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.lightMocha30,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: children,
        ),
      );
}

class _Chave extends StatelessWidget {
  final String texto;
  final bool valor;
  final ValueChanged<bool> onChanged;
  const _Chave({required this.texto, required this.valor, required this.onChanged});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(
            child: AppText(text: texto, fontSize: 15, color: AppColors.darkMocha240),
          ),
          Transform.scale(
            scale: 0.85,
            child: Switch(
              value: valor,
              onChanged: onChanged,
              activeColor: AppColors.lightMocha10,
              activeTrackColor: AppColors.darkMocha420,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ],
      );
}

/// Linha recuada com um campo numérico pequeno (aparece ao ligar a chave).
class _SubCampo extends StatelessWidget {
  final String titulo;
  final String dica;
  final String placeholder;
  final TextEditingController controller;
  const _SubCampo({
    required this.titulo,
    required this.dica,
    required this.placeholder,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.only(left: 10, bottom: 2),
        decoration: const BoxDecoration(
          border: Border(left: BorderSide(color: _corBorda, width: 2)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(text: titulo, fontSize: 14, color: AppColors.darkMocha240),
                  AppText(text: dica, fontSize: 12, color: AppColors.darkMocha150),
                ],
              ),
            ),
            SizedBox(
              width: 56,
              child: TextField(
                controller: controller,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(3),
                ],
                cursorColor: AppColors.darkMocha410,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkMocha240,
                ),
                decoration: _decoracao(dica: placeholder).copyWith(
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                ),
              ),
            ),
          ],
        ),
      );
}
