import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/core/models/perfil_usuario.dart';

// Peças visuais das telas de Configurações (modelo aprovado em 26/12):
// cartões creme, itens com ícone em quadradinho marrom, campos com rótulo
// pequeno em cima, chaves e campos numéricos pequenos.

/// Tela padrão: seta de voltar + título, fundo claro, conteúdo rolável.
class ConfigScaffold extends StatelessWidget {
  final String titulo;
  final List<Widget> children;
  final Widget? rodape;
  final List<Widget>? acoes;

  const ConfigScaffold({
    super.key,
    required this.titulo,
    required this.children,
    this.rodape,
    this.acoes,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightMocha10,
      appBar: AppBar(
        backgroundColor: AppColors.lightMocha10,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: AppColors.darkMocha240,
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(LucideIcons.arrow_left),
        ),
        titleSpacing: 0,
        title: AppText(
          text: titulo,
          fontSize: 20,
          fontWeight: AppFontsWeight.bold,
          color: AppColors.darkMocha240,
        ),
        actions: acoes,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    children: children,
                  ),
                ),
              ),
            ),
            if (rodape != null)
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    child: rodape!,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Título pequeno de seção: "NEGÓCIO", "PERMISSÕES"...
class ConfigSecao extends StatelessWidget {
  final String texto;
  const ConfigSecao(this.texto, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 16, 4, 6),
    child: AppText(
      text: texto.toUpperCase(),
      fontSize: 12,
      fontWeight: AppFontsWeight.semiBold,
      color: AppColors.darkMocha150,
    ),
  );
}

/// Cartão creme que agrupa itens (com divisórias entre eles).
class ConfigCartao extends StatelessWidget {
  final List<Widget> children;
  final bool claro;
  final EdgeInsets padding;

  const ConfigCartao({
    super.key,
    required this.children,
    this.claro = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 12),
  });

  @override
  Widget build(BuildContext context) {
    final itens = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      itens.add(children[i]);
      if (i < children.length - 1) {
        itens.add(const Divider(height: 1, color: AppColors.lightMocha40));
      }
    }
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: claro ? AppColors.lightMocha10 : AppColors.lightMocha30,
        borderRadius: BorderRadius.circular(14),
        border: claro ? Border.all(color: AppColors.lightMocha40) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: itens,
      ),
    );
  }
}

/// Item de menu: [ícone] Texto ........ apoio (badge) ›
class ConfigItem extends StatelessWidget {
  final IconData icone;
  final String texto;
  final String? apoio;
  final int? badge;
  final VoidCallback? onTap;
  final Color? cor;

  const ConfigItem({
    super.key,
    required this.icone,
    required this.texto,
    this.apoio,
    this.badge,
    this.onTap,
    this.cor,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          spacing: 12,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: cor ?? AppColors.darkMocha420,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icone, size: 17, color: AppColors.lightMocha30),
            ),
            Expanded(
              child: AppText(
                text: texto,
                fontSize: 15,
                color: AppColors.darkMocha240,
              ),
            ),
            if (apoio != null)
              AppText(
                text: apoio!,
                fontSize: 13,
                color: AppColors.darkMocha150,
              ),
            if (badge != null && badge! > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.orange.shade800,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: AppText(
                  text: '$badge',
                  fontSize: 12,
                  fontWeight: AppFontsWeight.bold,
                  color: Colors.white,
                ),
              ),
            if (onTap != null)
              const Icon(
                LucideIcons.chevron_right,
                size: 18,
                color: AppColors.darkMocha150,
              ),
          ],
        ),
      ),
    );
  }
}

/// Linha com uma chave liga/desliga e, opcionalmente, uma explicação.
class ConfigChave extends StatelessWidget {
  final String texto;
  final String? apoio;
  final bool valor;
  final ValueChanged<bool>? onChanged;

  const ConfigChave({
    super.key,
    required this.texto,
    required this.valor,
    required this.onChanged,
    this.apoio,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              AppText(text: texto, fontSize: 15, color: AppColors.darkMocha240),
              if (apoio != null)
                AppText(
                  text: apoio!,
                  fontSize: 12,
                  color: AppColors.darkMocha150,
                ),
            ],
          ),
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
    ),
  );
}

/// Campo com rótulo pequeno em cima. [senha] = true mostra o olho.
class ConfigCampo extends StatefulWidget {
  final String rotulo;
  final TextEditingController controller;
  final String? dica;
  final TextInputType? teclado;
  final bool senha;
  final bool habilitado;
  final List<TextInputFormatter>? formatadores;
  final TextCapitalization capitalizacao;
  final ValueChanged<String>? onChanged;

  const ConfigCampo({
    super.key,
    required this.rotulo,
    required this.controller,
    this.dica,
    this.teclado,
    this.senha = false,
    this.habilitado = true,
    this.formatadores,
    this.capitalizacao = TextCapitalization.none,
    this.onChanged,
  });

  @override
  State<ConfigCampo> createState() => _ConfigCampoState();
}

class _ConfigCampoState extends State<ConfigCampo> {
  bool _ver = false;

  @override
  Widget build(BuildContext context) {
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
          AppText(
            text: widget.rotulo,
            fontSize: 12,
            color: AppColors.darkMocha150,
          ),
          TextField(
            controller: widget.controller,
            enabled: widget.habilitado,
            keyboardType: widget.teclado,
            obscureText: widget.senha && !_ver,
            inputFormatters: widget.formatadores,
            textCapitalization: widget.capitalizacao,
            onChanged: widget.onChanged,
            cursorColor: AppColors.darkMocha410,
            style: const TextStyle(fontSize: 15, color: AppColors.darkMocha240),
            decoration: InputDecoration(
              hintText: widget.dica,
              hintStyle: const TextStyle(color: AppColors.darkMocha140),
              isDense: true,
              filled: true,
              fillColor: AppColors.lightMocha10,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 13,
              ),
              enabledBorder: borda(AppColors.darkMocha450),
              disabledBorder: borda(AppColors.lightMocha40),
              focusedBorder: borda(AppColors.darkMocha420, 1.5),
              suffixIcon: widget.senha
                  ? IconButton(
                      onPressed: () => setState(() => _ver = !_ver),
                      icon: Icon(
                        _ver ? LucideIcons.eye_off : LucideIcons.eye,
                        size: 20,
                        color: AppColors.darkMocha150,
                      ),
                    )
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}

/// Campo numérico pequeno à direita de um texto: "Taxa do crédito [3,5] %".
class ConfigNumero extends StatelessWidget {
  final String texto;
  final String? apoio;
  final TextEditingController controller;
  final String? sufixo;
  final bool decimal;

  const ConfigNumero({
    super.key,
    required this.texto,
    required this.controller,
    this.apoio,
    this.sufixo,
    this.decimal = false,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      spacing: 8,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              AppText(text: texto, fontSize: 15, color: AppColors.darkMocha240),
              if (apoio != null)
                AppText(
                  text: apoio!,
                  fontSize: 12,
                  color: AppColors.darkMocha150,
                ),
            ],
          ),
        ),
        SizedBox(
          width: 64,
          child: TextField(
            controller: controller,
            textAlign: TextAlign.center,
            keyboardType: TextInputType.numberWithOptions(decimal: decimal),
            inputFormatters: [
              FilteringTextInputFormatter.allow(
                RegExp(decimal ? r'[0-9,\.]' : r'[0-9]'),
              ),
              LengthLimitingTextInputFormatter(5),
            ],
            cursorColor: AppColors.darkMocha410,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.darkMocha240,
            ),
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: AppColors.lightMocha10,
              contentPadding: const EdgeInsets.symmetric(vertical: 9),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.darkMocha420),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(
                  color: AppColors.darkMocha420,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ),
        if (sufixo != null)
          SizedBox(
            width: 16,
            child: AppText(
              text: sufixo!,
              fontSize: 14,
              color: AppColors.darkMocha150,
            ),
          ),
      ],
    ),
  );
}

/// Aviso amarelado: "Ao trocar o e-mail, enviamos um link..."
class ConfigAviso extends StatelessWidget {
  final String texto;
  const ConfigAviso(this.texto, {super.key});

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: Colors.amber.shade50,
      borderRadius: BorderRadius.circular(10),
    ),
    child: AppText(text: texto, fontSize: 12, color: Colors.brown.shade700),
  );
}

/// Foto da pessoa, ou as iniciais num círculo. [aoTocar] mostra a câmera.
class AvatarUsuario extends StatelessWidget {
  final String nome;
  final String? fotoUrl;
  final double tamanho;
  final VoidCallback? aoTocar;
  final Color? corFundo;

  const AvatarUsuario({
    super.key,
    required this.nome,
    this.fotoUrl,
    this.tamanho = 40,
    this.aoTocar,
    this.corFundo,
  });

  @override
  Widget build(BuildContext context) {
    final temFoto = fotoUrl != null && fotoUrl!.isNotEmpty;
    final circulo = Container(
      width: tamanho,
      height: tamanho,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: corFundo ?? AppColors.darkMocha450,
        image: temFoto
            ? DecorationImage(image: NetworkImage(fotoUrl!), fit: BoxFit.cover)
            : null,
      ),
      child: temFoto
          ? null
          : AppText(
              text: PerfilUsuario.iniciaisDe(nome),
              fontSize: tamanho * 0.36,
              fontWeight: AppFontsWeight.semiBold,
              color: AppColors.lightMocha10,
            ),
    );
    if (aoTocar == null) return circulo;
    return GestureDetector(
      onTap: aoTocar,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          circulo,
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              width: tamanho * 0.34,
              height: tamanho * 0.34,
              decoration: BoxDecoration(
                color: AppColors.darkMocha420,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.lightMocha10, width: 2),
              ),
              child: Icon(
                LucideIcons.camera,
                size: tamanho * 0.17,
                color: AppColors.lightMocha10,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Confirmação simples: "Bloquear o acesso de teste?" → true/false.
Future<bool> confirmarAcao({
  required String titulo,
  required String mensagem,
  String confirmar = 'Confirmar',
  bool perigosa = false,
}) async {
  final r = await Get.dialog<bool>(
    AlertDialog(
      backgroundColor: AppColors.lightMocha10,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: AppText(
        text: titulo,
        fontSize: 18,
        fontWeight: AppFontsWeight.bold,
        color: AppColors.darkMocha240,
      ),
      content: AppText(
        text: mensagem,
        fontSize: 14,
        color: AppColors.darkMocha240,
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(result: false),
          child: const Text(
            'Cancelar',
            style: TextStyle(color: AppColors.darkMocha150),
          ),
        ),
        TextButton(
          onPressed: () => Get.back(result: true),
          child: Text(
            confirmar,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: perigosa ? Colors.red.shade700 : AppColors.darkMocha420,
            ),
          ),
        ),
      ],
    ),
  );
  return r ?? false;
}

/// Converte "3,5" → 3.5.
double numeroDe(String texto) =>
    double.tryParse(texto.trim().replaceAll(',', '.')) ?? 0;

/// 3.5 → "3,5"; 3.0 → "3".
String textoNumero(double v) {
  final t = v == v.roundToDouble() ? v.toInt().toString() : v.toString();
  return t.replaceAll('.', ',');
}
