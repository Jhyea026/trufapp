import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trufapp/app/core/components/app_estado_lista.dart';
import 'package:trufapp/app/core/components/apptext.dart';
import 'package:trufapp/app/core/theme/app_colors.dart';
import 'package:trufapp/app/pages/configuracoes/configuracoes_service.dart';
import 'package:trufapp/app/pages/configuracoes/models/config_models.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:trufapp/app/pages/configuracoes/usuarios/novo_usuario_page.dart';
import 'package:trufapp/app/pages/configuracoes/usuarios/usuario_detalhe_page.dart';
import 'package:trufapp/app/pages/configuracoes/widgets/config_widgets.dart';

/// Tela 3 · Usuários (só admin). Só o admin cria contas, pelo (+):
///   ATIVOS      (toque → detalhe)
///   BLOQUEADOS  (toque → detalhe, com Desbloquear)
class UsuariosPage extends StatefulWidget {
  const UsuariosPage({super.key});

  @override
  State<UsuariosPage> createState() => _UsuariosPageState();
}

class _UsuariosPageState extends State<UsuariosPage> {
  final _repo = ConfiguracoesRepository();
  List<UsuarioResumo> _usuarios = [];
  bool _carregando = true;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });
    try {
      final lista = await _repo.usuarios();
      setState(() => _usuarios = lista);
    } catch (_) {
      setState(() => _erro = 'Não foi possível carregar os usuários');
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  Future<void> _novo() async {
    await Get.to(() => const NovoUsuarioPage());
    _carregar(); // recarrega sempre: a tela de sucesso substitui a do cadastro
  }

  Future<void> _abrir(UsuarioResumo u) async {
    final mudou = await Get.to<bool>(() => UsuarioDetalhePage(usuario: u));
    if (mudou == true) _carregar();
  }

  List<UsuarioResumo> _de(SituacaoUsuario s) =>
      _usuarios.where((u) => u.situacao == s).toList();

  @override
  Widget build(BuildContext context) {
    if (_carregando && _usuarios.isEmpty) {
      return const ConfigScaffold(
        titulo: 'Usuários',
        children: [SizedBox(height: 200, child: AppEstadoLista.carregando())],
      );
    }
    if (_erro != null) {
      return ConfigScaffold(
        titulo: 'Usuários',
        children: [
          AppEstadoLista.erro(mensagem: _erro!, onTentarDeNovo: _carregar),
        ],
      );
    }

    final ativos = _de(SituacaoUsuario.ativo);
    final bloqueados = _de(SituacaoUsuario.bloqueado);

    return ConfigScaffold(
      titulo: 'Usuários',
      acoes: [
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: IconButton.filled(
            onPressed: _novo,
            tooltip: 'Novo usuário',
            style: IconButton.styleFrom(
              backgroundColor: AppColors.darkMocha420,
            ),
            icon: const Icon(
              LucideIcons.plus,
              color: AppColors.lightMocha10,
              size: 20,
            ),
          ),
        ),
      ],
      children: [
        const ConfigSecao('Ativos'),
        ConfigCartao(
          children: [
            for (final u in ativos)
              _LinhaUsuario(usuario: u, onTap: () => _abrir(u)),
          ],
        ),
        if (bloqueados.isNotEmpty) ...[
          const ConfigSecao('Bloqueados'),
          ConfigCartao(
            children: [
              for (final u in bloqueados)
                _LinhaUsuario(usuario: u, onTap: () => _abrir(u)),
            ],
          ),
        ],
      ],
    );
  }
}

class _LinhaUsuario extends StatelessWidget {
  final UsuarioResumo usuario;
  final VoidCallback? onTap;
  final Widget? acao;

  const _LinhaUsuario({required this.usuario, this.onTap, this.acao});

  @override
  Widget build(BuildContext context) {
    final u = usuario;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          spacing: 10,
          children: [
            AvatarUsuario(nome: u.nome, fotoUrl: u.fotoUrl, tamanho: 36),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    text: u.nome,
                    fontSize: 15,
                    color: AppColors.darkMocha240,
                  ),
                  AppText(
                    text: u.situacao == SituacaoUsuario.ativo
                        ? u.papel
                        : u.email,
                    fontSize: 12,
                    color: AppColors.darkMocha150,
                  ),
                ],
              ),
            ),
            if (acao != null) acao!,
            if (onTap != null)
              const Icon(
                Icons.chevron_right,
                size: 20,
                color: AppColors.darkMocha150,
              ),
          ],
        ),
      ),
    );
  }
}
