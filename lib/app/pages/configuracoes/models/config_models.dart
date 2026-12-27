/// Situação de uma conta na lista de Usuários.
enum SituacaoUsuario { aguardando, ativo, recusado, bloqueado }

/// Linha da função "usuarios_lista" (só admin).
class UsuarioResumo {
  final String id;
  final String nome;
  final String email;
  final String? telefone;
  final String ddi;
  final String? fotoUrl;
  final SituacaoUsuario situacao;
  final bool isAdmin;
  final bool podeVenderRua;
  final bool naRua;
  final DateTime criadoEm;

  const UsuarioResumo({
    required this.id,
    required this.nome,
    required this.email,
    this.telefone,
    this.ddi = '55',
    this.fotoUrl,
    required this.situacao,
    required this.isAdmin,
    required this.podeVenderRua,
    required this.naRua,
    required this.criadoEm,
  });

  factory UsuarioResumo.fromMap(Map<String, dynamic> m) => UsuarioResumo(
        id: m['id'] as String,
        nome: m['nome'] as String? ?? '',
        email: m['email'] as String? ?? '',
        telefone: m['telefone'] as String?,
        ddi: m['ddi'] as String? ?? '55',
        fotoUrl: m['foto_url'] as String?,
        situacao: switch (m['situacao']) {
          'ativo' => SituacaoUsuario.ativo,
          'recusado' => SituacaoUsuario.recusado,
          'bloqueado' => SituacaoUsuario.bloqueado,
          _ => SituacaoUsuario.aguardando,
        },
        isAdmin: m['is_admin'] as bool? ?? false,
        podeVenderRua: m['pode_vender_rua'] as bool? ?? false,
        naRua: m['na_rua'] as bool? ?? false,
        criadoEm: DateTime.parse(m['criado_em'] as String).toLocal(),
      );

  /// "Admin · vende na rua", "Vende na rua", "Na rua agora"...
  String get papel {
    final partes = [
      if (isAdmin) 'Admin',
      if (naRua) 'na rua agora' else if (podeVenderRua) 'vende na rua',
    ];
    if (partes.isEmpty) return 'Usuário';
    final t = partes.join(' · ');
    return t[0].toUpperCase() + t.substring(1);
  }
}

/// Configurações do negócio (tabela "configuracao_negocio", linha 1).
class ConfiguracaoNegocio {
  final double taxaCredito;
  final double taxaDebito;
  final bool fidelidadeAtiva;
  final int pontosPorItem;
  final bool unidadeAtiva;
  final String unidadeNome;
  final String unidadeSigla;
  final bool mostrarCliente;
  final bool mostrarUnidade;
  final bool mostrarPontos;

  /// Estoque baixo com até este número (soma de Estabelecimento e mãos).
  final int estoqueAlerta;

  const ConfiguracaoNegocio({
    this.taxaCredito = 0,
    this.taxaDebito = 0,
    this.fidelidadeAtiva = true,
    this.pontosPorItem = 1,
    this.unidadeAtiva = true,
    this.unidadeNome = 'Apartamento',
    this.unidadeSigla = 'Ap',
    this.mostrarCliente = true,
    this.mostrarUnidade = true,
    this.mostrarPontos = true,
    this.estoqueAlerta = 3,
  });

  static const colunas = 'pagamento_taxa_credito, pagamento_taxa_debito, '
      'fidelidade_ativa, fidelidade_pontos_por_item, cliente_unidade_ativa, '
      'cliente_unidade_nome, cliente_unidade_sigla, comprovante_mostrar_cliente, '
      'comprovante_mostrar_unidade, comprovante_mostrar_pontos, estoque_alerta';

  factory ConfiguracaoNegocio.fromMap(Map<String, dynamic> m) => ConfiguracaoNegocio(
        taxaCredito: (m['pagamento_taxa_credito'] as num?)?.toDouble() ?? 0,
        taxaDebito: (m['pagamento_taxa_debito'] as num?)?.toDouble() ?? 0,
        fidelidadeAtiva: m['fidelidade_ativa'] as bool? ?? true,
        pontosPorItem: (m['fidelidade_pontos_por_item'] as num?)?.toInt() ?? 1,
        unidadeAtiva: m['cliente_unidade_ativa'] as bool? ?? true,
        unidadeNome: m['cliente_unidade_nome'] as String? ?? 'Apartamento',
        unidadeSigla: m['cliente_unidade_sigla'] as String? ?? 'Ap',
        mostrarCliente: m['comprovante_mostrar_cliente'] as bool? ?? true,
        mostrarUnidade: m['comprovante_mostrar_unidade'] as bool? ?? true,
        mostrarPontos: m['comprovante_mostrar_pontos'] as bool? ?? true,
        estoqueAlerta: (m['estoque_alerta'] as num?)?.toInt() ?? 3,
      );
}

/// Linha da função "categorias_lista".
class CategoriaResumo {
  final int id;
  final String nome;
  final bool ativo;
  final int qtdProdutos;

  const CategoriaResumo({
    required this.id,
    required this.nome,
    required this.ativo,
    required this.qtdProdutos,
  });

  factory CategoriaResumo.fromMap(Map<String, dynamic> m) => CategoriaResumo(
        id: (m['id'] as num).toInt(),
        nome: m['nome'] as String? ?? '',
        ativo: m['ativo'] as bool? ?? true,
        qtdProdutos: (m['qtd_produtos'] as num?)?.toInt() ?? 0,
      );
}

/// Resumo do mês de um usuário.
class ResumoUsuarioMes {
  final int qtdVendas;
  final double totalVendas;
  final int saidas;

  const ResumoUsuarioMes({this.qtdVendas = 0, this.totalVendas = 0, this.saidas = 0});

  factory ResumoUsuarioMes.fromMap(Map<String, dynamic> m) => ResumoUsuarioMes(
        qtdVendas: (m['qtd_vendas'] as num?)?.toInt() ?? 0,
        totalVendas: (m['total_vendas'] as num?)?.toDouble() ?? 0,
        saidas: (m['saidas'] as num?)?.toInt() ?? 0,
      );
}
