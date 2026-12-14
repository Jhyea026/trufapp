/// Formas de pagamento que aparecem na tela.
///
/// "Cartão" é uma opção só na tela, mas no banco vira "credito" ou
/// "debito", conforme o TipoCartao escolhido.
enum FormaPagamento { pix, dinheiro, cartao, pendente }

enum TipoCartao { credito, debito }

extension FormaPagamentoTexto on FormaPagamento {
  String get titulo => switch (this) {
    FormaPagamento.pix => 'Pix',
    FormaPagamento.dinheiro => 'Dinheiro',
    FormaPagamento.cartao => 'Cartão',
    FormaPagamento.pendente => 'Pendente',
  };
}

extension TipoCartaoTexto on TipoCartao {
  String get titulo => switch (this) {
    TipoCartao.credito => 'Crédito',
    TipoCartao.debito => 'Débito',
  };
}

String? metodoBancoDe(FormaPagamento? forma, TipoCartao? tipo) =>
    switch (forma) {
      FormaPagamento.pix => 'pix',
      FormaPagamento.dinheiro => 'dinheiro',
      FormaPagamento.pendente => 'pendente',
      FormaPagamento.cartao => switch (tipo) {
        TipoCartao.credito => 'credito',
        TipoCartao.debito => 'debito',
        null => null,
      },
      null => null,
    };
