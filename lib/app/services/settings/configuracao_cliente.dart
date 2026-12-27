import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Configurações do cliente (tabela configuracao_negocio, colunas
/// cliente_* e comprovante_*), lidas uma vez e guardadas enquanto o app está
/// aberto.
///
///   ConfiguracaoCliente.to.unidadeAtiva.value      // true
///   ConfiguracaoCliente.to.unidadeNome.value       // "Apartamento"
///   ConfiguracaoCliente.to.textoUnidade('302')     // "Ap 302"
///
/// Até a leitura terminar, valem os mesmos padrões do banco.
class ConfiguracaoCliente extends GetxService {
  /// Mostra o campo de unidade no cadastro e o selo ao lado do nome.
  final RxBool unidadeAtiva = true.obs;

  /// Nome do campo no cadastro.
  final RxString unidadeNome = 'Apartamento'.obs;

  /// Texto curto do selo ("Ap" → "Ap 302").
  final RxString unidadeSigla = 'Ap'.obs;

  /// Comprovante do WhatsApp: mostra a linha "Cliente: Nome".
  final RxBool comprovanteMostrarCliente = true.obs;

  /// Comprovante do WhatsApp: inclui o apartamento na linha do cliente.
  final RxBool comprovanteMostrarUnidade = true.obs;

  /// Comprovante do WhatsApp: mostra a linha dos pontos (só vale com a
  /// fidelidade ligada).
  final RxBool comprovanteMostrarPontos = true.obs;

  /// Programa de pontos ligado.
  final RxBool fidelidadeAtiva = true.obs;

  /// Comprovante do WhatsApp: mostra o nome da empresa no topo.
  final RxBool comprovanteMostrarEmpresa = true.obs;

  /// Nome da empresa de quem está logado ("TrufApp Teste").
  final RxString nomeEmpresa = ''.obs;

  /// Estoque baixo com até este número (soma de Estabelecimento e mãos).
  /// Configurações › Negócio › Estoque. 0 = só avisa quando zerar.
  final RxInt estoqueAlerta = 3.obs;

  /// Acesso único: cria e lê o banco na primeira vez.
  static ConfiguracaoCliente get to {
    if (Get.isRegistered<ConfiguracaoCliente>()) {
      return Get.find<ConfiguracaoCliente>();
    }
    final config = Get.put(ConfiguracaoCliente(), permanent: true);
    config.carregar();
    return config;
  }

  /// Lê de novo do banco (ex.: depois que o admin mudar a configuração).
  Future<void> carregar() async {
    try {
      final linha = await Supabase.instance.client
          .from('configuracao_negocio')
          .select('cliente_unidade_ativa, cliente_unidade_nome, '
              'cliente_unidade_sigla, comprovante_mostrar_cliente, '
              'comprovante_mostrar_unidade, comprovante_mostrar_pontos, '
              'fidelidade_ativa, estoque_alerta, comprovante_mostrar_empresa')
          .maybeSingle(); // o banco só devolve a linha da minha empresa
      final empresa = await Supabase.instance.client
          .from('empresa')
          .select('nome')
          .maybeSingle();
      nomeEmpresa.value = empresa?['nome'] as String? ?? '';
      if (linha == null) return;
      unidadeAtiva.value = linha['cliente_unidade_ativa'] as bool? ?? true;
      unidadeNome.value = linha['cliente_unidade_nome'] as String? ?? 'Apartamento';
      unidadeSigla.value = linha['cliente_unidade_sigla'] as String? ?? 'Ap';
      comprovanteMostrarCliente.value =
          linha['comprovante_mostrar_cliente'] as bool? ?? true;
      comprovanteMostrarUnidade.value =
          linha['comprovante_mostrar_unidade'] as bool? ?? true;
      comprovanteMostrarPontos.value =
          linha['comprovante_mostrar_pontos'] as bool? ?? true;
      fidelidadeAtiva.value = linha['fidelidade_ativa'] as bool? ?? true;
      estoqueAlerta.value = (linha['estoque_alerta'] as num?)?.toInt() ?? 3;
      comprovanteMostrarEmpresa.value =
          linha['comprovante_mostrar_empresa'] as bool? ?? true;
    } catch (_) {
      // Sem conexão agora: continua com os padrões.
    }
  }

  /// Texto do selo da unidade, ou nulo se não deve aparecer (configuração
  /// desligada ou cliente sem unidade).
  /// [curto]: só o número ("302"), para lugares com pouco espaço.
  String? textoUnidade(String? unidade, {bool curto = false}) {
    final u = unidade?.trim();
    if (!unidadeAtiva.value || u == null || u.isEmpty) return null;
    return curto ? u : '${unidadeSigla.value} $u';
  }
}
