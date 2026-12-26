import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:trufapp/app/core/components/app_avatar_iniciais.dart';
import 'package:trufapp/app/core/components/app_status_etiqueta.dart';
import 'package:trufapp/app/core/components/selo_unidade.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/core/theme/app_fonts_weight.dart';
import 'package:trufapp/app/pages/clientes/models/cliente_resumo.dart';
import 'package:trufapp/app/pages/clientes/widgets/selo_pontos.dart';
import 'package:trufapp/app/utils/moeda.dart';
import 'package:trufapp/app/utils/telefone.dart';

/// Card de um cliente na lista (mesmas cores do card de venda):
///
///   (JH)  [Ap 302] João Henrique        ( ⭐ 9/10 )
///         (11) 98765-4321
///         [⏱ A receber R$ 24,00]      ← só com valor em aberto
///
/// [mostrarUltimaCompra]: troca o telefone por "Última compra há 42
/// dias" (usado no filtro Sumidos).
class ClienteCard extends StatelessWidget {
  final ClienteResumo cliente;
  final VoidCallback? onTap;
  final bool mostrarUltimaCompra;

  const ClienteCard({
    super.key,
    required this.cliente,
    this.onTap,
    this.mostrarUltimaCompra = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = cliente;
    final dias = c.diasSemComprar;
    final linhaSecundaria = mostrarUltimaCompra && dias != null
        ? 'Última compra há $dias ${dias == 1 ? 'dia' : 'dias'}'
        : Telefone.exibir(c.ddi, c.telefone);

    return Material(
      color: AppColors.lightMocha30,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.darkMocha450),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          child: Row(
            spacing: 12,
            children: [
              AppAvatarIniciais(iniciais: c.iniciais),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Row(
                      children: [
                        SeloUnidade(unidade: c.unidade),
                        Flexible(
                          child: AppText(
                            text: c.nome,
                            fontSize: 16,
                            maxLines: 1,
                            fontWeight: AppFontsWeight.semiBold,
                            color: AppColors.darkMocha240,
                          ),
                        ),
                      ],
                    ),
                    AppText(
                      text: linhaSecundaria,
                      fontSize: 13,
                      maxLines: 1,
                      color: AppColors.darkMocha150,
                    ),
                    if (c.temFiado)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: AppStatusEtiqueta(
                          texto: 'A receber ${Moeda.formatar(c.fiadoTotal)}',
                          tipo: StatusTipo.alerta,
                          icone: LucideIcons.clock,
                        ),
                      ),
                  ],
                ),
              ),
              SeloPontos(texto: c.pontosTexto, temBrinde: c.temBrinde),
            ],
          ),
        ),
      ),
    );
  }
}
