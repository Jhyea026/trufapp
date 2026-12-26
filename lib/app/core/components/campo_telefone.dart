import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/utils/paises.dart';
import 'package:trufapp/app/utils/telefone.dart';

/// Campo de telefone com o país (DDI) à esquerda:
///
///   Telefone
///   [🇧🇷 +55 ⌄] [ (11) 9 9999-8888 ]
///   Telefone incompleto
///
/// - Brasil: máscara "(11) 9 9999-8888".
/// - Outros países: só números, até o máximo de dígitos do país.
/// - Trocar o país apaga o número digitado.
/// Para gravar: Telefone.apenasDigitos(controller.text) e pais.ddi.
class CampoTelefone extends StatelessWidget {
  /// Nulo = sem rótulo (a tela desenha o dela).
  final String? rotulo;
  final TextEditingController controller;
  final Pais pais;
  final ValueChanged<Pais> onPaisMudou;
  final String? erro;
  final VoidCallback? onChanged;
  final TextInputAction? textInputAction;
  final bool habilitado;

  const CampoTelefone({
    super.key,
    required this.controller,
    required this.pais,
    required this.onPaisMudou,
    this.rotulo = 'Telefone',
    this.erro,
    this.onChanged,
    this.textInputAction,
    this.habilitado = true,
  });

  Future<void> _escolherPais() async {
    final novo = await SeletorPais.abrir(pais);
    if (novo == null || novo.sigla == pais.sigla) return;
    controller.clear();
    onPaisMudou(novo);
    onChanged?.call();
  }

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
          if (rotulo != null) AppText(text: rotulo!, fontSize: 12, color: AppColors.darkMocha150),
          Row(
            spacing: 6,
            children: [
              Material(
                color: AppColors.lightMocha30,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: BorderSide(color: corBorda),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: habilitado ? _escolherPais : null,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 4,
                      children: [
                        Text(pais.bandeira, style: const TextStyle(fontSize: 16)),
                        AppText(
                          text: '+${pais.ddi}',
                          fontSize: 15,
                          fontWeight: AppFontsWeight.semiBold,
                          color: AppColors.darkMocha240,
                        ),
                        const Icon(LucideIcons.chevron_down, size: 16, color: AppColors.darkMocha240),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: TextField(
                  // Chave por país: troca a máscara junto com o país.
                  key: ValueKey(pais.sigla),
                  controller: controller,
                  enabled: habilitado,
                  keyboardType: TextInputType.phone,
                  textInputAction: textInputAction,
                  onChanged: (_) => onChanged?.call(),
                  inputFormatters: pais.brasil
                      ? [TelefoneInputFormatter()]
                      : [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(pais.maxDigitos),
                        ],
                  cursorColor: AppColors.darkMocha410,
                  style: const TextStyle(fontSize: 15, color: AppColors.darkMocha240),
                  decoration: InputDecoration(
                    hintText: pais.brasil ? '(11) 9 9999-8888' : 'Só números',
                    hintStyle: const TextStyle(color: AppColors.darkMocha450),
                    isDense: true,
                    filled: true,
                    fillColor: AppColors.lightMocha10,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
                    enabledBorder: borda(corBorda),
                    disabledBorder: borda(AppColors.lightMocha40),
                    focusedBorder: borda(erro != null ? Colors.red.shade700 : AppColors.darkMocha420, 1.5),
                  ),
                ),
              ),
            ],
          ),
          if (erro != null) AppText(text: erro!, fontSize: 12, color: Colors.red.shade700),
        ],
      ),
    );
  }
}

/// Lista de países com busca (Brasil no topo). Devolve o país escolhido.
class SeletorPais extends StatefulWidget {
  final Pais atual;
  const SeletorPais({super.key, required this.atual});

  static Future<Pais?> abrir(Pais atual) => Get.bottomSheet<Pais>(
        SeletorPais(atual: atual),
        isScrollControlled: true,
        backgroundColor: AppColors.lightMocha10,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      );

  @override
  State<SeletorPais> createState() => _SeletorPaisState();
}

class _SeletorPaisState extends State<SeletorPais> {
  String _termo = '';

  @override
  Widget build(BuildContext context) {
    final lista = Paises.buscar(_termo);
    final altura = MediaQuery.sizeOf(context).height * 0.8;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: altura,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.darkMocha450,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              AppText(
                text: 'País do telefone',
                fontSize: 18,
                fontWeight: AppFontsWeight.bold,
                color: AppColors.darkMocha240,
              ),
              TextField(
                autofocus: true,
                onChanged: (t) => setState(() => _termo = t),
                cursorColor: AppColors.darkMocha410,
                decoration: InputDecoration(
                  hintText: 'Buscar país ou código',
                  hintStyle: const TextStyle(color: AppColors.darkMocha450),
                  prefixIcon: const Icon(LucideIcons.search, size: 18, color: AppColors.darkMocha150),
                  isDense: true,
                  filled: true,
                  fillColor: AppColors.lightMocha10,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.darkMocha450),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.darkMocha420, width: 1.5),
                  ),
                ),
              ),
              Expanded(
                child: lista.isEmpty
                    ? Center(
                        child: AppText(text: 'Nenhum país encontrado', fontSize: 14, color: AppColors.darkMocha150),
                      )
                    : ListView.builder(
                        itemCount: lista.length,
                        itemBuilder: (_, i) {
                          final p = lista[i];
                          final escolhido = p.sigla == widget.atual.sigla;
                          return Material(
                            color: escolhido ? AppColors.lightMocha30 : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: () => Get.back(result: p),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 11),
                                child: Row(
                                  spacing: 10,
                                  children: [
                                    Text(p.bandeira, style: const TextStyle(fontSize: 18)),
                                    Expanded(
                                      child: AppText(
                                        text: p.nome,
                                        fontSize: 15,
                                        color: AppColors.darkMocha240,
                                      ),
                                    ),
                                    AppText(text: '+${p.ddi}', fontSize: 14, color: AppColors.darkMocha150),
                                    if (escolhido)
                                      const Icon(LucideIcons.check, size: 18, color: AppColors.darkMocha420),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
