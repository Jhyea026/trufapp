import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trufapp/app/core/components/app_estado_lista.dart';
import 'package:trufapp/app/core/components/app_quantidade_seletor.dart';
import 'package:trufapp/app/core/components/app_resumo_card.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/components/botao_primario.dart';
import 'package:trufapp/app/core/components/botao_secundario.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/pages/cliente_detalhe/cliente_brinde/mensagens_brinde.dart';
import 'package:trufapp/app/pages/cliente_detalhe/models/brinde_disponivel.dart';
import 'package:trufapp/app/pages/vendas/models/venda_resumo.dart';
import 'package:trufapp/app/services/clientes_service.dart';
import 'package:trufapp/app/utils/whatsapp.dart';

/// Tela "Resgatar brinde" de um cliente:
///
///   <  Resgatar brinde
///   João Henrique · 34 pontos
///   Sai do estoque [Estabelecimento | Na mão]   ← só com o modo mão
///   BRINDES
///   Controle Pet   10 pts · 6 no estoque      (−) 2 (+)
///   Limpa patas    15 pts · sem estoque        indisponível
///   Usando 30 pts · Sobram 4 pts
///   [ Confirmar resgate · 3 brindes ]
///
/// O "+" trava quando os pontos que sobram não pagam mais um, ou quando
/// o estoque acaba. Sem o modo mão, o brinde sai sempre do Estabelecimento.
/// Ao confirmar, oferece o aviso no WhatsApp e fecha devolvendo true.
///
/// [idVenda]: quando aberto pelo atalho da venda finalizada (Passo 7).
class ResgatarBrindePage extends StatefulWidget {
  final int idCliente;
  final String nomeCliente;
  final String? telefoneCliente;

  /// País do telefone do cliente (ex.: "55").
  final String? ddiCliente;
  final int saldo;
  final int? idVenda;

  const ResgatarBrindePage({
    super.key,
    required this.idCliente,
    required this.nomeCliente,
    required this.saldo,
    this.telefoneCliente,
    this.ddiCliente,
    this.idVenda,
  });

  /// Abre a tela. Devolve true se algum brinde foi resgatado.
  static Future<bool> abrir({
    required int idCliente,
    required String nomeCliente,
    required int saldo,
    String? telefoneCliente,
    String? ddiCliente,
    int? idVenda,
  }) async {
    final r = await Get.to<bool>(
      () => ResgatarBrindePage(
        idCliente: idCliente,
        nomeCliente: nomeCliente,
        saldo: saldo,
        telefoneCliente: telefoneCliente,
        ddiCliente: ddiCliente,
        idVenda: idVenda,
      ),
    );
    return r ?? false;
  }

  @override
  State<ResgatarBrindePage> createState() => _ResgatarBrindePageState();
}

class _ResgatarBrindePageState extends State<ResgatarBrindePage> {
  final _repository = ClientesRepository();

  bool _modoMao = false;
  LocalVenda _local = LocalVenda.estabelecimento;
  final Map<LocalVenda, int> _idsLocal = {};

  List<BrindeDisponivel> _brindes = [];

  /// id do produto → quantidade escolhida.
  final Map<int, int> _quantidades = {};

  bool _carregando = true;
  bool _salvando = false;
  String? _erro;

  int get _usados => _brindes.fold(
    0,
    (s, b) => s + (_quantidades[b.idProduto] ?? 0) * b.pontos,
  );
  int get _sobram => widget.saldo - _usados;
  int get _qtdTotal => _quantidades.values.fold(0, (s, q) => s + q);

  @override
  void initState() {
    super.initState();
    _iniciar();
  }

  /// Descobre o modo mão e os ids dos locais, e carrega os brindes.
  Future<void> _iniciar() async {
    try {
      final r = await Future.wait<dynamic>([
        _repository.emModoMao(),
        _repository.idLocal(LocalVenda.estabelecimento),
        _repository.idLocal(LocalVenda.mao),
      ]);
      final idMao = r[2] as int?;
      // Sem mão própria (não liberado), só o Estabelecimento.
      _modoMao = (r[0] as bool) && idMao != null;
      _idsLocal[LocalVenda.estabelecimento] = r[1] as int;
      if (idMao != null) _idsLocal[LocalVenda.mao] = idMao;
      await _carregarBrindes();
    } catch (_) {
      if (mounted) {
        setState(() {
          _erro = 'Não foi possível carregar os brindes.';
          _carregando = false;
        });
      }
    }
  }

  Future<void> _carregarBrindes() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });
    try {
      final lista = await _repository.brindesDisponiveis(
        widget.idCliente,
        _idsLocal[_local]!,
      );
      if (!mounted) return;
      setState(() {
        _brindes = lista;
        _quantidades.clear();
      });
    } catch (_) {
      if (mounted)
        setState(() => _erro = 'Não foi possível carregar os brindes.');
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  void _trocarLocal(LocalVenda local) {
    if (local == _local) return;
    setState(() => _local = local);
    _carregarBrindes();
  }

  bool _podeAdicionar(BrindeDisponivel b) {
    final q = _quantidades[b.idProduto] ?? 0;
    return q < b.estoque && _sobram >= b.pontos;
  }

  Future<void> _confirmar() async {
    if (_qtdTotal == 0 || _salvando) return;
    setState(() {
      _salvando = true;
      _erro = null;
    });
    try {
      await _repository.resgatarBrinde(
        idCliente: widget.idCliente,
        idAmbiente: _idsLocal[_local]!,
        itens: Map.of(_quantidades),
        idVenda: widget.idVenda,
      );
      final itens = [
        for (final b in _brindes)
          if ((_quantidades[b.idProduto] ?? 0) > 0)
            '${_quantidades[b.idProduto]}x ${b.nome}',
      ];
      final usados = _usados;
      final saldo = _sobram;
      await _oferecerAviso(itens: itens, usados: usados, saldo: saldo);
      Get.back(result: true);
    } on PostgrestException catch (e) {
      setState(() => _erro = _mensagemErro(e.message));
    } catch (_) {
      setState(
        () => _erro =
            'Não foi possível resgatar. Confira a internet e tente de novo.',
      );
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  String _mensagemErro(String m) {
    if (m.contains('Saldo insuficiente'))
      return 'O cliente não tem pontos suficientes.';
    if (m.contains('Estoque insuficiente'))
      return 'Um dos brindes acabou no estoque.';
    if (m.contains('permissão'))
      return 'Ligue o modo mão para tirar brinde da mão.';
    if (m.contains('desativado')) return 'O programa de pontos está desligado.';
    return 'Não foi possível resgatar o brinde.';
  }

  /// "Brinde registrado — enviar aviso?" (WhatsApp abre direto no toque).
  Future<void> _oferecerAviso({
    required List<String> itens,
    required int usados,
    required int saldo,
  }) {
    final telefone = widget.telefoneCliente;
    return Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.lightMocha10,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const AppText(
          text: 'Brinde registrado 🎁',
          fontSize: 19,
          fontWeight: AppFontsWeight.bold,
          color: AppColors.darkMocha240,
        ),
        content: AppText(
          text: 'Quer avisar ${widget.nomeCliente} pelo WhatsApp?',
          fontSize: 15,
          color: AppColors.darkMocha150,
        ),
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        actions: [
          Column(
            spacing: 6,
            children: [
              BotaoSecundario(
                texto: 'Enviar aviso',
                icone: LucideIcons.message_circle,
                expandir: true,
                onPressed: () {
                  Get.back();
                  WhatsApp.abrir(
                    telefone: telefone,
                    ddi: widget.ddiCliente,
                    texto: MensagensCliente.brinde(
                      nomeCliente: widget.nomeCliente,
                      itens: itens,
                      pontosUsados: usados,
                      saldo: saldo,
                    ),
                  );
                },
              ),
              TextButton(
                onPressed: () => Get.back(),
                child: const AppText(
                  text: 'Agora não',
                  fontSize: 15,
                  fontWeight: AppFontsWeight.semiBold,
                  color: AppColors.darkMocha420,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightMocha10,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 16, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Get.back(result: false),
                    icon: const Icon(
                      LucideIcons.chevron_left,
                      color: AppColors.darkMocha420,
                    ),
                  ),
                  const Expanded(
                    child: AppText(
                      text: 'Resgatar brinde',
                      fontSize: 20,
                      fontWeight: AppFontsWeight.bold,
                      color: AppColors.darkMocha240,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: AppText(
                  text: '${widget.nomeCliente} · ${widget.saldo} pontos',
                  fontSize: 14,
                  color: AppColors.darkMocha150,
                ),
              ),
            ),
            Expanded(child: _corpo()),
            _Rodape(
              usados: _usados,
              sobram: _sobram,
              qtd: _qtdTotal,
              salvando: _salvando,
              erro: _erro,
              onConfirmar: _qtdTotal == 0 ? null : _confirmar,
            ),
          ],
        ),
      ),
    );
  }

  Widget _corpo() {
    if (_carregando && _brindes.isEmpty)
      return const AppEstadoLista.carregando();
    if (_brindes.isEmpty) {
      return AppEstadoLista.vazio(
        mensagem: _erro ?? 'Nenhum produto vale brinde ainda',
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        // Escolha do estoque: só com o modo mão ligado.
        if (_modoMao) ...[
          const AppText(
            text: 'Sai do estoque',
            fontSize: 13,
            color: AppColors.darkMocha150,
          ),
          const SizedBox(height: 6),
          _SeletorEstoque(atual: _local, onTrocar: _trocarLocal),
          const SizedBox(height: 14),
        ],
        const AppText(
          text: 'BRINDES',
          fontSize: 12,
          fontWeight: AppFontsWeight.semiBold,
          color: AppColors.darkMocha150,
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: AppColors.lightMocha30,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.darkMocha450),
          ),
          child: Column(
            children: [
              for (var i = 0; i < _brindes.length; i++) ...[
                if (i > 0)
                  const Divider(height: 1, color: AppColors.lightMocha40),
                _linha(_brindes[i]),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _linha(BrindeDisponivel b) {
    final q = _quantidades[b.idProduto] ?? 0;
    final disponivel = b.temEstoque;

    return Opacity(
      opacity: disponivel ? 1 : 0.5,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          spacing: 10,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  AppText(
                    text: b.nome,
                    fontSize: 15,
                    maxLines: 1,
                    fontWeight: AppFontsWeight.semiBold,
                    color: AppColors.darkMocha240,
                  ),
                  AppText(
                    text:
                        '${b.pontos} pts · '
                        '${disponivel ? '${b.estoque} no estoque' : 'sem estoque'}',
                    fontSize: 12,
                    color: AppColors.darkMocha150,
                  ),
                ],
              ),
            ),
            if (disponivel)
              AppQuantidadeSeletor(
                quantidade: q,
                onAdicionar: _podeAdicionar(b)
                    ? () => setState(() => _quantidades[b.idProduto] = q + 1)
                    : null,
                onRemover: q > 0
                    ? () => setState(() => _quantidades[b.idProduto] = q - 1)
                    : null,
              )
            else
              const AppText(
                text: 'indisponível',
                fontSize: 12,
                color: AppColors.darkMocha150,
              ),
          ],
        ),
      ),
    );
  }
}

/// [ Estabelecimento | Na mão ]
class _SeletorEstoque extends StatelessWidget {
  final LocalVenda atual;
  final ValueChanged<LocalVenda> onTrocar;

  const _SeletorEstoque({required this.atual, required this.onTrocar});

  @override
  Widget build(BuildContext context) {
    Widget opcao(String texto, LocalVenda valor) {
      final ativo = atual == valor;
      return Expanded(
        child: GestureDetector(
          onTap: () => onTrocar(valor),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 9),
            decoration: BoxDecoration(
              color: ativo ? AppColors.darkMocha420 : Colors.transparent,
              borderRadius: BorderRadius.circular(9),
            ),
            child: AppText(
              text: texto,
              fontSize: 14,
              textAlign: TextAlign.center,
              fontWeight: AppFontsWeight.semiBold,
              color: ativo ? AppColors.lightMocha10 : AppColors.darkMocha420,
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.lightMocha30,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        spacing: 3,
        children: [
          opcao('Estabelecimento', LocalVenda.estabelecimento),
          opcao('Na mão', LocalVenda.mao),
        ],
      ),
    );
  }
}

/// "Usando 30 pts · Sobram 4 pts" + [ Confirmar resgate · 3 brindes ]
class _Rodape extends StatelessWidget {
  final int usados;
  final int sobram;
  final int qtd;
  final bool salvando;
  final String? erro;
  final VoidCallback? onConfirmar;

  const _Rodape({
    required this.usados,
    required this.sobram,
    required this.qtd,
    required this.salvando,
    required this.erro,
    required this.onConfirmar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      decoration: const BoxDecoration(
        color: AppColors.lightMocha10,
        border: Border(top: BorderSide(color: AppColors.lightMocha40)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          AppResumoCard(
            secoes: [
              [
                ResumoLinha('Usando', '$usados pts'),
                ResumoLinha('Sobram', '$sobram pts'),
              ],
            ],
          ),
          if (erro != null)
            AppText(text: erro!, fontSize: 14, color: const Color(0xFFB3261E)),
          BotaoPrimario(
            texto: qtd == 0
                ? 'Escolha os brindes'
                : 'Confirmar resgate · ${qtd == 1 ? '1 brinde' : '$qtd brindes'}',
            expandir: true,
            carregando: salvando,
            onPressed: onConfirmar,
          ),
        ],
      ),
    );
  }
}
