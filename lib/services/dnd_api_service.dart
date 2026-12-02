import 'dart:convert';
import 'package:http/http.dart' as http;

class ItemApi {
  final String index;
  final String nome;
  const ItemApi({required this.index, required this.nome});
}

class MagiaApi {
  final String index;
  final String nome;
  final int nivel;
  const MagiaApi({required this.index, required this.nome, required this.nivel});
}

/// Consulta a API pública de D&D 5e (https://www.dnd5eapi.co).
class DndApiService {
  static const String _api = 'https://www.dnd5eapi.co/api/2014';

  /// Lista um recurso: 'races', 'classes', 'alignments'...
  Future<List<ItemApi>> listar(String recurso) async {
    final json = await _get('$_api/$recurso');
    return [
      for (final i in json['results'] as List)
        ItemApi(index: i['index'] as String, nome: i['name'] as String),
    ];
  }

  /// Lista subclasses de uma classe: ex.: listarSubclasses('fighter').
  Future<List<ItemApi>> listarSubclasses(String classIndex) async {
    final json = await _get('$_api/classes/$classIndex/subclasses');
    return [
      for (final i in json['results'] as List)
        ItemApi(index: i['index'] as String, nome: i['name'] as String),
    ];
  }

  /// Lista as magias disponíveis para uma classe: ex.: listarMagiasClasse('wizard').
  Future<List<MagiaApi>> listarMagiasClasse(String classIndex) async {
    final json = await _get('$_api/classes/$classIndex/spells');
    return [
      for (final i in json['results'] as List)
        MagiaApi(
          index: i['index'] as String,
          nome: i['name'] as String,
          nivel: (i['level'] ?? 0) as int,
        ),
    ];
  }

  /// Detalhes de um item, ex.: detalhe('classes', 'wizard').
  Future<Map<String, dynamic>> detalhe(String recurso, String index) =>
      _get('$_api/$recurso/$index');

  Future<Map<String, dynamic>> _get(String url) async {
    final r = await http
        .get(Uri.parse(url))
        .timeout(const Duration(seconds: 15));
    if (r.statusCode != 200) {
      throw Exception('A API de D&D respondeu ${r.statusCode}');
    }
    return jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
  }
}
