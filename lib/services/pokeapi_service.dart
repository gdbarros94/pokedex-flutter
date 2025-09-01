import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/pokemon.dart';
import '../models/filters.dart';

class PokeApiService {
  static const String baseUrl = 'https://pokeapi.co/api/v2';
  static List<String>? _cachedNames;
  static final Map<String, List<String>> _typeCache = {};
  static final Map<String, List<String>> _abilityCache = {};
  static final Map<String, List<String>> _moveCache = {};
  static List<String>? _allTypes;
  static List<String>? _allGenerations;
  static final Map<String, List<String>> _generationSpeciesCache = {};
  static final Map<int, Map<String, dynamic>> _speciesCache = {};
  static final Map<int, Map<String, dynamic>> _evolutionCache = {};

  Future<List<Pokemon>> fetchPokemons({int limit = 50, int offset = 0, String? search}) async {
    if (search == null || search.isEmpty) {
      final url = '$baseUrl/pokemon?limit=$limit&offset=$offset';
      final response = await http.get(Uri.parse(url));
      if (response.statusCode != 200) {
        throw Exception('Erro ao buscar Pokémons');
      }
      final data = json.decode(response.body);
      final results = data['results'] as List;
      final detailFutures = results.map((item) => _fetchByUrl(item['url'] as String));
      return await Future.wait(detailFutures);
    }

    // Busca dinâmica por substring (nome ou id)
    final q = search.trim().toLowerCase();
    // Se for número, busca direto
    if (int.tryParse(q) != null) {
      try {
        final p = await fetchPokemonByNameOrId(q);
        return [p];
      } catch (_) {
        return [];
      }
    }

    // Carrega cache de nomes se necessário
    final names = await fetchAllPokemonNames();
    final matches = names.where((n) => n.contains(q)).take(30).toList();
    if (matches.isEmpty) return [];

    // Busca detalhes em lotes para evitar estouro
    final List<Pokemon> out = [];
    const batchSize = 10;
    for (var i = 0; i < matches.length; i += batchSize) {
      final batch = matches.skip(i).take(batchSize);
      final futures = batch.map(fetchPokemonByNameOrId);
      final results = await Future.wait(futures, eagerError: false);
      out.addAll(results);
    }
    return out;
  }

  Future<List<String>> fetchAllPokemonNames() async {
    if (_cachedNames != null) return _cachedNames!;
    final url = '$baseUrl/pokemon?limit=2000&offset=0';
    final response = await http.get(Uri.parse(url));
    if (response.statusCode != 200) {
      throw Exception('Erro ao carregar lista de nomes');
    }
    final data = json.decode(response.body);
    final results = (data['results'] as List).cast<Map<String, dynamic>>();
    _cachedNames = results.map((e) => (e['name'] as String).toLowerCase()).toList(growable: false);
    return _cachedNames!;
  }

  Future<Pokemon> fetchPokemonByNameOrId(String idOrName) async {
    final url = '$baseUrl/pokemon/$idOrName';
    final resp = await http.get(Uri.parse(url));
    if (resp.statusCode != 200) {
      throw Exception('Pokémon não encontrado');
    }
    return Pokemon.fromJson(json.decode(resp.body));
  }

  Future<Map<String, dynamic>> fetchSpecies(int pokemonId) async {
    if (_speciesCache.containsKey(pokemonId)) return _speciesCache[pokemonId]!;
    final url = '$baseUrl/pokemon-species/$pokemonId';
    final resp = await http.get(Uri.parse(url));
    if (resp.statusCode != 200) return {};
    final data = json.decode(resp.body) as Map<String, dynamic>;
    _speciesCache[pokemonId] = data;
    return data;
  }

  Future<Map<String, dynamic>> fetchEvolutionChainBySpecies(int pokemonId) async {
    if (_evolutionCache.containsKey(pokemonId)) return _evolutionCache[pokemonId]!;
    final species = await fetchSpecies(pokemonId);
    if (species.isEmpty) return {};
    final evoUrl = (species['evolution_chain']?['url']) as String?;
    if (evoUrl == null) return {};
    final resp = await http.get(Uri.parse(evoUrl));
    if (resp.statusCode != 200) return {};
    final data = json.decode(resp.body) as Map<String, dynamic>;
    _evolutionCache[pokemonId] = data;
    return data;
  }

  Future<Pokemon> _fetchByUrl(String url) async {
    final resp = await http.get(Uri.parse(url));
    if (resp.statusCode != 200) {
      throw Exception('Erro ao buscar detalhes do Pokémon');
    }
    return Pokemon.fromJson(json.decode(resp.body));
  }

  // Related lookups
  Future<List<Pokemon>> relatedByType(String typeName, {required int excludeId, int limit = 3}) async {
    final names = await _getTypeNames(typeName.toLowerCase());
    return _pickFirstN(names, excludeId: excludeId, limit: limit);
  }

  Future<List<Pokemon>> relatedByAbility(String abilityName, {required int excludeId, int limit = 3}) async {
    final names = await _getAbilityNames(abilityName.toLowerCase());
    return _pickFirstN(names, excludeId: excludeId, limit: limit);
  }

  Future<List<Pokemon>> relatedByMove(String moveName, {required int excludeId, int limit = 3}) async {
    final names = await _getMoveNames(moveName.toLowerCase());
    return _pickFirstN(names, excludeId: excludeId, limit: limit);
  }

  Future<List<Pokemon>> _pickFirstN(List<String> names, {required int excludeId, required int limit}) async {
    final List<Pokemon> out = [];
    for (final name in names) {
      try {
        final p = await fetchPokemonByNameOrId(name);
        if (p.id == excludeId) continue;
        out.add(p);
        if (out.length >= limit) break;
      } catch (_) {
        // ignore individual failures
      }
    }
    return out;
  }

  Future<List<String>> _getTypeNames(String typeName) async {
    if (_typeCache.containsKey(typeName)) return _typeCache[typeName]!;
    final url = '$baseUrl/type/$typeName';
    final resp = await http.get(Uri.parse(url));
    if (resp.statusCode != 200) return [];
    final data = json.decode(resp.body);
    final list = (data['pokemon'] as List)
        .map((e) => e['pokemon']['name'] as String)
        .toList(growable: false);
    _typeCache[typeName] = list;
    return list;
  }

  Future<List<String>> _getAbilityNames(String abilityName) async {
    if (_abilityCache.containsKey(abilityName)) return _abilityCache[abilityName]!;
    final url = '$baseUrl/ability/$abilityName';
    final resp = await http.get(Uri.parse(url));
    if (resp.statusCode != 200) return [];
    final data = json.decode(resp.body);
    final list = (data['pokemon'] as List)
        .map((e) => e['pokemon']['name'] as String)
        .toList(growable: false);
    _abilityCache[abilityName] = list;
    return list;
  }

  Future<List<String>> _getMoveNames(String moveName) async {
    if (_moveCache.containsKey(moveName)) return _moveCache[moveName]!;
    final url = '$baseUrl/move/$moveName';
    final resp = await http.get(Uri.parse(url));
    if (resp.statusCode != 200) return [];
    final data = json.decode(resp.body);
    final list = (data['learned_by_pokemon'] as List)
        .map((e) => e['name'] as String)
        .toList(growable: false);
    _moveCache[moveName] = list;
    return list;
  }

  // Categories
  Future<List<String>> fetchAllTypes() async {
    if (_allTypes != null) return _allTypes!;
    final url = '$baseUrl/type';
    final resp = await http.get(Uri.parse(url));
    if (resp.statusCode != 200) return [];
    final data = json.decode(resp.body);
    final results = (data['results'] as List).cast<Map<String, dynamic>>();
    _allTypes = results.map((e) => (e['name'] as String).toLowerCase()).toList(growable: false);
    return _allTypes!;
  }

  Future<List<String>> fetchAllGenerations() async {
    if (_allGenerations != null) return _allGenerations!;
    final url = '$baseUrl/generation';
    final resp = await http.get(Uri.parse(url));
    if (resp.statusCode != 200) return [];
    final data = json.decode(resp.body);
    final results = (data['results'] as List).cast<Map<String, dynamic>>();
    _allGenerations = results.map((e) => (e['name'] as String).toLowerCase()).toList(growable: false);
    return _allGenerations!;
  }

  Future<List<String>> _getSpeciesByGeneration(String generationName) async {
    if (_generationSpeciesCache.containsKey(generationName)) {
      return _generationSpeciesCache[generationName]!;
    }
    final url = '$baseUrl/generation/$generationName';
    final resp = await http.get(Uri.parse(url));
    if (resp.statusCode != 200) return [];
    final data = json.decode(resp.body);
    final list = (data['pokemon_species'] as List)
        .map((e) => e['name'] as String)
        .toList(growable: false);
    _generationSpeciesCache[generationName] = list;
    return list;
  }

  Future<List<Pokemon>> fetchByFilters(PokeFilters filters, {int limit = 60}) async {
    List<String>? current;

    // Types (AND semantics across multiple types)
    if (filters.types.isNotEmpty) {
      for (final t in filters.types) {
        final names = await _getTypeNames(t);
        if (current == null) {
          current = [...names];
        } else {
          current = current.where((n) => names.contains(n)).toList();
        }
      }
    }

    // Generation (AND with types)
    if (filters.generation != null) {
      final species = await _getSpeciesByGeneration(filters.generation!.toLowerCase());
      if (current == null) {
        current = [...species];
      } else {
        current = current.where((n) => species.contains(n)).toList();
      }
    }

    // If no filters, fallback to first page
    if (current == null) {
      return fetchPokemons(limit: limit, offset: 0);
    }

    // Limit and fetch details
    final picked = current.take(limit).toList();
    final futures = picked.map(fetchPokemonByNameOrId);
    return Future.wait(futures);
  }
}
