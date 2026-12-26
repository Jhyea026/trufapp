import 'package:trufapp/app/core/models/cliente.dart';

/// Cliente do jeito que a nova venda precisa dele.
///
/// Modelo "de tela", como o ProdutoVenda: os dados da tabela "cliente"
/// do Supabase são convertidos para ele no NovaVendaRepository.
class ClienteVenda {
  final int id;
  final String nome;

  /// Apartamento (ex.: "302"). Opcional.
  final String? unidade;
  final String? telefone;

  /// Código do país do telefone (ex.: "55"). Usado no WhatsApp.
  final String ddi;
  final int saldoPontos;

  const ClienteVenda({
    required this.id,
    required this.nome,
    required this.saldoPontos,
    this.unidade,
    this.telefone,
    this.ddi = '55',
  });

  /// Converte o Cliente do app (ex.: o que acabou de ser cadastrado).
  factory ClienteVenda.fromCliente(Cliente cliente) => ClienteVenda(
    id: cliente.id,
    nome: cliente.nome,
    unidade: cliente.unidade,
    telefone: cliente.telefone,
    ddi: cliente.ddi,
    saldoPontos: cliente.saldoPontos,
  );

  /// "João Henrique" → "JH"; "Maria" → "M".
  String get iniciais {
    final partes = nome
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (partes.isEmpty) return '?';
    if (partes.length == 1) return partes.first[0].toUpperCase();
    return (partes.first[0] + partes.last[0]).toUpperCase();
  }

  /// Primeiro nome, para textos curtos como o rodapé.
  String get primeiroNome => nome.trim().split(RegExp(r'\s+')).first;
}
