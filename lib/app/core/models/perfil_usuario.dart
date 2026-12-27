/// Perfil do usuário logado (tabela "perfil").
class PerfilUsuario {
  final String id;
  final String nome;
  final String email;
  final String? telefone;

  /// País do telefone (ex.: "55").
  final String ddi;
  final String? fotoUrl;
  final bool isAdmin;
  final bool aprovado;
  final bool podeVenderRua;
  final bool bloqueado;
  final bool recusado;

  /// Abrir o Início com os valores em reais escondidos (padrão do olho).
  final bool esconderValores;

  /// Empresa da pessoa (usada nas pastas das fotos).
  final int? idEmpresa;

  const PerfilUsuario({
    required this.id,
    required this.nome,
    required this.email,
    this.telefone,
    this.ddi = '55',
    this.fotoUrl,
    this.isAdmin = false,
    this.aprovado = false,
    this.podeVenderRua = false,
    this.bloqueado = false,
    this.recusado = false,
    this.esconderValores = false,
    this.idEmpresa,
  });

  factory PerfilUsuario.fromMap(Map<String, dynamic> m) => PerfilUsuario(
        id: m['id'] as String,
        nome: m['nome'] as String? ?? '',
        email: m['email'] as String? ?? '',
        telefone: m['telefone'] as String?,
        ddi: m['ddi'] as String? ?? '55',
        fotoUrl: m['foto_url'] as String?,
        isAdmin: m['is_admin'] as bool? ?? false,
        aprovado: m['aprovado'] as bool? ?? false,
        podeVenderRua: m['pode_vender_rua'] as bool? ?? false,
        bloqueado: m['bloqueado_em'] != null,
        recusado: m['recusado_em'] != null,
        esconderValores: m['esconder_valores'] as bool? ?? false,
        idEmpresa: (m['id_empresa'] as num?)?.toInt(),
      );

  /// "João Henrique" → "JH"; "teste" → "TE".
  String get iniciais => iniciaisDe(nome);

  static String iniciaisDe(String nome) {
    final partes = nome.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (partes.isEmpty) return '?';
    if (partes.length == 1) {
      final p = partes.first;
      return (p.length >= 2 ? p.substring(0, 2) : p).toUpperCase();
    }
    return (partes.first[0] + partes.last[0]).toUpperCase();
  }

  /// Mensagem para quem não pode usar o app (nulo = pode usar).
  String? get motivoSemAcesso {
    if (bloqueado) return 'Seu acesso foi bloqueado. Fale com o administrador.';
    if (recusado) return 'Seu pedido de acesso não foi aprovado. Fale com o administrador.';
    return null;
  }
}
