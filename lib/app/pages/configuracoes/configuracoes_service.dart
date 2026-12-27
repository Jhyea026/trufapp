import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trufapp/app/pages/configuracoes/models/config_models.dart';
import 'package:trufapp/app/pages/produtos/saida/models/saida_models.dart';
import 'package:trufapp/app/services/auth/auth_controller.dart';

/// Tudo o que as telas de Configurações leem ou gravam no Supabase.
/// Os erros do banco chegam como PostgrestException (mensagem já em
/// português); os da Edge Function viram Exception com a mensagem.
class ConfiguracoesRepository {
  final SupabaseClient _db = Supabase.instance.client;

  static const _bucketFotos = 'perfis';

  // ───────────────────────── MINHA CONTA ─────────────────────────

  /// Salva o meu nome, telefone e foto.
  Future<void> salvarMeusDados({
    required String nome,
    String? telefone,
    String ddi = '55',
    String? fotoUrl,
    bool removerFoto = false,
  }) async {
    final id = _db.auth.currentUser!.id;
    await _db.from('perfil').update({
      'nome': nome.trim(),
      'telefone': _vazioNulo(telefone),
      'ddi': ddi,
      if (fotoUrl != null || removerFoto) 'foto_url': removerFoto ? null : fotoUrl,
      'atualizado_em': DateTime.now().toUtc().toIso8601String(),
    }).eq('id', id);
  }

  /// Padrão do olho do Início: abrir com os valores escondidos?
  Future<void> salvarEsconderValores(bool esconder) async {
    final id = _db.auth.currentUser!.id;
    await _db.from('perfil').update({'esconder_valores': esconder}).eq('id', id);
  }

  /// Troca o meu e-mail de login: o Supabase manda um link de confirmação
  /// para o novo endereço. O perfil acompanha quando a pessoa confirmar.
  Future<void> trocarMeuEmail(String email) async {
    await _db.auth.updateUser(UserAttributes(email: email.trim().toLowerCase()));
  }

  /// Troca a minha senha (a senha atual é conferida antes, na tela).
  Future<void> trocarMinhaSenha(String nova) async {
    await _db.auth.updateUser(UserAttributes(password: nova));
  }

  // ───────────────────────── FOTOS ─────────────────────────

  /// Envia a foto para a pasta "<empresa>/<usuário>" e devolve o link.
  /// (O banco só aceita fotos na pasta da própria empresa.)
  Future<String> enviarFoto(String idUsuario, Uint8List bytes, String nomeArquivo) async {
    final idEmpresa = AuthController.to.perfil.value?.idEmpresa;
    if (idEmpresa == null) throw Exception('Não foi possível identificar a empresa');
    final ext = nomeArquivo.contains('.') ? nomeArquivo.split('.').last.toLowerCase() : 'jpg';
    final caminho = '$idEmpresa/$idUsuario/${DateTime.now().millisecondsSinceEpoch}.$ext';
    await _db.storage.from(_bucketFotos).uploadBinary(
          caminho,
          bytes,
          fileOptions: FileOptions(upsert: true, contentType: 'image/$ext'),
        );
    return _db.storage.from(_bucketFotos).getPublicUrl(caminho);
  }

  /// Apaga uma foto antiga. Se não conseguir, não atrapalha.
  Future<void> removerFoto(String? url) async {
    if (url == null || url.isEmpty) return;
    const marcador = '/object/public/$_bucketFotos/';
    final i = url.indexOf(marcador);
    if (i < 0) return;
    final caminho = Uri.decodeComponent(url.substring(i + marcador.length).split('?').first);
    try {
      await _db.storage.from(_bucketFotos).remove([caminho]);
    } catch (_) {}
  }

  // ───────────────────────── USUÁRIOS (admin) ─────────────────────────

  Future<List<UsuarioResumo>> usuarios() async {
    final linhas = (await _db.rpc('usuarios_lista')) as List;
    return linhas.map((m) => UsuarioResumo.fromMap(m as Map<String, dynamic>)).toList();
  }

  Future<void> aprovar(String id) => _db.rpc('aprovar_usuario', params: {'p_usuario': id});
  Future<void> recusar(String id) => _db.rpc('recusar_usuario', params: {'p_usuario': id});
  Future<void> bloquear(String id) => _db.rpc('bloquear_usuario', params: {'p_usuario': id});
  Future<void> desbloquear(String id) => _db.rpc('desbloquear_usuario', params: {'p_usuario': id});

  Future<void> definirAdmin(String id, bool admin) =>
      _db.rpc('definir_admin', params: {'p_usuario': id, 'p_admin': admin});

  Future<void> liberarVendaRua(String id, bool liberar) =>
      _db.rpc('liberar_venda_rua', params: {'p_usuario': id, 'p_liberar': liberar});

  /// Admin salva nome, telefone e foto de outra pessoa.
  Future<void> atualizarUsuario(
    String id, {
    required String nome,
    String? telefone,
    String ddi = '55',
    String? fotoUrl,
    bool removerFoto = false,
  }) =>
      _db.rpc('atualizar_usuario', params: {
        'p_usuario': id,
        'p_nome': nome,
        'p_telefone': _vazioNulo(telefone),
        'p_ddi': ddi,
        'p_foto_url': fotoUrl,
        'p_remover_foto': removerFoto,
      });

  Future<ResumoUsuarioMes> resumoMes(String id) async {
    final linhas = (await _db.rpc('resumo_usuario_mes', params: {'p_usuario': id})) as List;
    if (linhas.isEmpty) return const ResumoUsuarioMes();
    return ResumoUsuarioMes.fromMap(linhas.first as Map<String, dynamic>);
  }

  /// Admin redefine a senha de alguém (Edge Function "admin-usuario").
  Future<void> redefinirSenha(String id, String senha) =>
      _adminUsuario({'acao': 'senha', 'id_usuario': id, 'senha': senha});

  /// Admin cria uma conta já aprovada, com as permissões escolhidas.
  Future<void> criarUsuario({
    required String nome,
    required String email,
    String? telefone,
    String ddi = '55',
    required String senha,
    bool vendeRua = false,
    bool admin = false,
  }) =>
      _adminUsuario({
        'acao': 'criar',
        'nome': nome.trim(),
        'email': email.trim().toLowerCase(),
        'telefone': _vazioNulo(telefone),
        'ddi': ddi,
        'senha': senha,
        'vende_rua': vendeRua,
        'admin': admin,
      });

  /// Admin troca o e-mail de login de alguém, na hora.
  Future<void> trocarEmailDeUsuario(String id, String email) =>
      _adminUsuario({'acao': 'email', 'id_usuario': id, 'email': email});

  Future<void> _adminUsuario(Map<String, dynamic> corpo) async {
    try {
      await _db.functions.invoke('admin-usuario', body: corpo);
    } on FunctionException catch (e) {
      final d = e.details;
      final msg = d is Map && d['erro'] != null ? d['erro'].toString() : 'Não foi possível concluir';
      throw Exception(msg);
    }
  }

  // ───────────────────────── VENDA NA RUA (admin) ─────────────────────────

  /// Saídas abertas de todo mundo (o admin vê todas).
  Future<List<SaidaAberta>> saidasAbertas() async {
    final linhas = (await _db.rpc('saidas_abertas')) as List;
    return linhas.map((m) => SaidaAberta.fromMap(m as Map<String, dynamic>)).toList();
  }

  // ───────────────────────── CATEGORIAS ─────────────────────────

  Future<List<CategoriaResumo>> categorias() async {
    final linhas = (await _db.rpc('categorias_lista')) as List;
    return linhas.map((m) => CategoriaResumo.fromMap(m as Map<String, dynamic>)).toList();
  }

  /// Produtos de uma categoria (nome + sabor, preço, ativo).
  Future<List<Map<String, dynamic>>> produtosDaCategoria(int idCategoria) async {
    return await _db
        .from('produto')
        .select('id, nome, sabor, preco, ativo')
        .eq('id_categoria', idCategoria)
        .order('ativo', ascending: false)
        .order('nome', ascending: true);
  }

  Future<void> salvarCategoria({int? id, required String nome, required bool ativo}) async {
    final dados = {'nome': nome.trim(), 'ativo': ativo};
    if (id == null) {
      await _db.from('categoria').insert(dados);
    } else {
      await _db.from('categoria').update(dados).eq('id', id);
    }
  }

  // ───────────────────────── EMPRESA (admin) ─────────────────────────

  /// Dados da minha empresa (o banco só devolve a da própria pessoa).
  Future<DadosEmpresa?> dadosEmpresa() async {
    final linha = await _db.from('empresa').select(DadosEmpresa.colunas).maybeSingle();
    return linha == null ? null : DadosEmpresa.fromMap(linha);
  }

  /// Grava os dados da empresa (só o admin consegue; o banco confere).
  Future<void> salvarEmpresa(int id, Map<String, dynamic> dados) async {
    await _db.from('empresa').update(dados).eq('id', id);
  }

  // ───────────────────────── NEGÓCIO (admin) ─────────────────────────

  Future<ConfiguracaoNegocio> configuracao() async {
    final linha = await _db
        .from('configuracao_negocio')
        .select(ConfiguracaoNegocio.colunas)
        .eq('id', 1)
        .maybeSingle();
    return linha == null ? const ConfiguracaoNegocio() : ConfiguracaoNegocio.fromMap(linha);
  }

  /// Grava só as colunas passadas (ex.: {'pagamento_taxa_credito': 3.5}).
  Future<void> salvarConfiguracao(Map<String, dynamic> colunas) async {
    await _db.from('configuracao_negocio').update({
      ...colunas,
      'atualizado_em': DateTime.now().toUtc().toIso8601String(),
      'atualizado_por': _db.auth.currentUser?.id,
    }).eq('id', 1);
  }

  static String? _vazioNulo(String? t) {
    final v = t?.trim();
    return (v == null || v.isEmpty) ? null : v;
  }
}
