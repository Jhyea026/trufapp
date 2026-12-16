/// Cliente como está na tabela "cliente" do Supabase.
/// Modelo do app inteiro: cadastro, tela de Clientes, nova venda.
class Cliente {
  final int id;
  final String nome;

  /// Apartamento/unidade (ex.: "302"). Opcional.
  final String? unidade;
  final String? apelido;

  /// Só números, ex.: "99999998888". Para exibir, use Telefone.formatar.
  final String? telefone;
  final String? endereco;
  final String? observacao;
  final int saldoPontos;

  const Cliente({
    required this.id,
    required this.nome,
    this.unidade,
    this.apelido,
    this.telefone,
    this.endereco,
    this.observacao,
    this.saldoPontos = 0,
  });

  factory Cliente.fromMap(Map<String, dynamic> map) => Cliente(
        id: (map['id'] as num).toInt(),
        nome: map['nome'] as String,
        unidade: map['unidade'] as String?,
        apelido: map['apelido'] as String?,
        telefone: map['telefone'] as String?,
        endereco: map['endereco'] as String?,
        observacao: map['observacao'] as String?,
        saldoPontos: (map['saldo_pontos'] as num?)?.toInt() ?? 0,
      );
}
