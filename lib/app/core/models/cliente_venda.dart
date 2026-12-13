class ClienteVenda {
  final int id;
  final String nome;
  final String? telefone;
  final int saldoPontos;

  const ClienteVenda({
    required this.id,
    required this.nome,
    required this.saldoPontos,
    this.telefone,
  });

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

  String get primeiroNome => nome.trim().split(RegExp(r'\s+')).first;
}
