// ignore_for_file: deprecated_member_use

import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';

/// Campo de foto.
///
/// Padrão (como sempre foi): quadrado de 120 centralizado.
///
/// [compacto] = true (cadastro de produto):
///   [foto 64]  Trocar foto
///              Remover foto
///
/// Tocar no X / "Remover foto" chama [onImagemSelecionada] com (null, null):
/// quem usa decide o que fazer (o cadastro de produto salva sem foto).
class ImagePickerField extends StatefulWidget {
  final void Function(Uint8List? bytes, String? nomeArquivo)?
  onImagemSelecionada;
  final String? imagemUrlAtual;

  /// Opcional: foto pequena com os textos ao lado.
  final bool compacto;

  const ImagePickerField({
    super.key,
    this.onImagemSelecionada,
    this.imagemUrlAtual,
    this.compacto = false,
  });

  @override
  State<ImagePickerField> createState() => _ImagePickerFieldState();
}

class _ImagePickerFieldState extends State<ImagePickerField> {
  Uint8List? _imagemBytes;

  /// Tocou no X: esconde também a foto que veio do banco.
  bool _removida = false;

  bool get _temImagem =>
      _imagemBytes != null || (widget.imagemUrlAtual != null && !_removida);

  Future<void> _selecionarImagem() async {
    final picker = ImagePicker();

    final XFile? imagem = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 1024,
    );

    if (imagem == null) return;

    final bytes = await imagem.readAsBytes();

    setState(() {
      _imagemBytes = bytes;
      _removida = false;
    });

    widget.onImagemSelecionada?.call(bytes, imagem.name);
  }

  void _removerImagem() {
    setState(() {
      _imagemBytes = null;
      _removida = true;
    });

    widget.onImagemSelecionada?.call(null, null);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.compacto) return _buildCompacto();

    return Center(
      child: SizedBox(
        width: 120,
        height: 120,
        child: _temImagem ? _buildImagem(120) : _buildAdicionarImagem(120),
      ),
    );
  }

  /// Modo compacto: foto 64 à esquerda, ações em texto à direita.
  Widget _buildCompacto() {
    const tamanho = 64.0;
    return Row(
      spacing: 12,
      children: [
        SizedBox(
          width: tamanho,
          height: tamanho,
          child: _temImagem
              ? _buildImagem(tamanho, comX: false)
              : _buildAdicionarImagem(tamanho, comTexto: false),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            _acao(
              _temImagem ? 'Trocar foto' : 'Adicionar foto',
              _selecionarImagem,
              AppColors.darkMocha420,
            ),
            if (_temImagem)
              _acao('Remover foto', _removerImagem, AppColors.darkMocha150),
          ],
        ),
      ],
    );
  }

  Widget _acao(String texto, VoidCallback onTap, Color cor) => GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AppText(
          text: texto,
          color: cor,
          fontSize: 14,
          fontWeight: AppFontsWeight.semiBold,
        ),
      );

  /// Área exibida quando NÃO existe imagem
  Widget _buildAdicionarImagem(double tamanho, {bool comTexto = true}) {
    return GestureDetector(
      onTap: _selecionarImagem,
      child: Container(
        width: tamanho,
        height: tamanho,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.darkMocha240, width: 1.2),
          color: AppColors.lightMocha10,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_a_photo_outlined,
              color: AppColors.darkMocha240,
              size: comTexto ? 28 : 22,
            ),
            if (comTexto) ...[
              const SizedBox(height: 6),
              AppText(
                text: 'Adicionar foto',
                color: AppColors.darkMocha240,
                fontSize: 12,
                fontWeight: AppFontsWeight.semiBold,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildImagem(double tamanho, {bool comX = true}) {
    return Container(
      width: tamanho,
      height: tamanho,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: comX
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.25),
                  blurRadius: 10,
                  spreadRadius: 1,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          fit: StackFit.expand,
          children: [
            GestureDetector(
              onTap: _selecionarImagem,
              child: _imagemBytes != null
                  ? Image.memory(_imagemBytes!, fit: BoxFit.cover)
                  : Image.network(widget.imagemUrlAtual!, fit: BoxFit.cover),
            ),
            if (comX)
              Positioned(
                top: 4,
                right: 4,
                child: GestureDetector(
                  onTap: _removerImagem,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close, size: 16, color: Colors.white),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
