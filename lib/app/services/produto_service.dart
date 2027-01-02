import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trufapp/app/core/models/produto_model.dart';
import 'package:trufapp/app/services/auth/auth_controller.dart';

class ProdutoService {
  final SupabaseClient _client = Supabase.instance.client;

  /// Pasta (bucket) das fotos dos produtos no Supabase Storage.
  static const _bucket = 'produtos';

  /// Lista os produtos com o estoque. [incluirInativos]: a aba Produtos
  /// mostra os inativos apagados; outras telas podem pedir só os ativos.
  Future<List<Produto>> listarProdutos({
    String? termoBusca,
    bool incluirInativos = true,
  }) async {
    try {
      var query = _client.from('produto').select('*, categoria(nome)');

      if (!incluirInativos) query = query.eq('ativo', true);

      if (termoBusca != null && termoBusca.trim().isNotEmpty) {
        final t = termoBusca.trim();
        query = query.or('nome.ilike.%$t%,codigo.ilike.%$t%,descricao.ilike.%$t%');
      }

      final response = await query.order('nome', ascending: true);
      final produtos = (response as List)
          .map((item) => Produto.fromJson(item))
          .toList();

      if (produtos.isEmpty) return produtos;

      final idsProdutos = produtos.map((p) => p.id).toList();
      final estoqueResponse = await _client
          .from('v_estoque_produto')
          .select('id_produto, estoque_geral, estoque_casa, estoque_rua')
          .inFilter('id_produto', idsProdutos);

      final estoquePorProduto = <int, Map<String, dynamic>>{
        for (final linha in (estoqueResponse as List))
          linha['id_produto'] as int: linha,
      };

      return produtos.map((produto) {
        final dadosEstoque = estoquePorProduto[produto.id];
        if (dadosEstoque == null) return produto;

        return produto.copiarComEstoque(
          estoqueGeral: dadosEstoque['estoque_geral'] as int,
          estoqueCasa: dadosEstoque['estoque_casa'] as int,
          estoqueRua: dadosEstoque['estoque_rua'] as int,
        );
      }).toList();
    } catch (e) {
      throw Exception('Erro ao buscar produtos: $e');
    }
  }

  Future<String?> uploadImagem(
    Uint8List bytes, {
    required String nomeArquivo,
  }) async {
    try {
      final extensao = nomeArquivo.contains('.')
          ? nomeArquivo.split('.').last
          : 'jpg';
      // Pasta da empresa: o banco só aceita fotos na pasta da própria empresa.
      final idEmpresa = AuthController.to.perfil.value?.idEmpresa;
      if (idEmpresa == null) throw Exception('empresa não identificada');
      final caminho = '$idEmpresa/${DateTime.now().millisecondsSinceEpoch}.$extensao';

      await _client.storage
          .from(_bucket)
          .uploadBinary(
            caminho,
            bytes,
            fileOptions: FileOptions(
              upsert: true,
              contentType: 'image/$extensao',
            ),
          );

      final url = _client.storage.from(_bucket).getPublicUrl(caminho);
      return url;
    } catch (e) {
      throw Exception('Erro ao enviar imagem: $e');
    }
  }

  /// Apaga do Storage a foto antiga, quando o produto ganha uma nova.
  /// Se não conseguir (ex.: sem permissão), não atrapalha o salvamento.
  Future<void> removerImagem(String? url) async {
    if (url == null || url.isEmpty) return;
    final marcador = '/object/public/$_bucket/';
    final i = url.indexOf(marcador);
    if (i < 0) return; // não é uma foto deste bucket
    final caminho = Uri.decodeComponent(url.substring(i + marcador.length).split('?').first);
    try {
      await _client.storage.from(_bucket).remove([caminho]);
    } catch (_) {
      // A foto antiga fica no Storage; o produto já está salvo com a nova.
    }
  }

  Future<Produto> buscarProdutoPorId(int id) async {
    try {
      final response = await _client
          .from('produto')
          .select('*, categoria(nome)')
          .eq('id', id)
          .single();

      return Produto.fromJson(response);
    } catch (e) {
      throw Exception('Erro ao buscar produto: $e');
    }
  }

  /// Salva o produto. O CUSTO não é enviado: ele é calculado pelo banco
  /// (custo médio das compras) ou pela futura estrutura de custo.
  Future<int> salvarProduto({
    int? id,
    required String nome,
    String? descricao,
    double? medidaValor,
    String? medidaUnidade,
    String? codigo,
    int? idCategoria,
    required double preco,
    String? imagemUrl,
    bool removerImagem = false,
    required OrigemProduto origem,
    required int? pontosGanhos,
    required int? pontosResgate,
    required bool ativo,
  }) async {
    final dados = {
      'nome': nome,
      'descricao': descricao,
      // Medida: os dois juntos ou nenhum (o banco confere).
      'medida_valor': medidaUnidade == null ? null : medidaValor,
      'medida_unidade': medidaValor == null ? null : medidaUnidade,
      'codigo': codigo,
      'id_categoria': idCategoria,
      'preco': preco,
      'origem': origem.valorBanco,
      // null = padrão do negócio; 0 = não pontua (a chave vai sempre, para
      // conseguir voltar ao padrão gravando null)
      'pontos_ganhos': pontosGanhos,
      'pontos_resgate': pontosResgate,
      'ativo': ativo,
      // removerImagem grava null (produto sem foto)
      if (imagemUrl != null || removerImagem) 'imagem_url': imagemUrl,
    };

    if (id == null) {
      final response = await _client
          .from('produto')
          .insert(dados)
          .select('id')
          .single();
      return response['id'] as int;
    } else {
      await _client.from('produto').update(dados).eq('id', id);
      return id;
    }
  }
}
