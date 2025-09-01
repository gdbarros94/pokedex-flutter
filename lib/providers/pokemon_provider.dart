import 'package:flutter/material.dart';
import '../models/pokemon.dart';
import '../services/pokeapi_service.dart';
import '../models/filters.dart';

class PokemonProvider extends ChangeNotifier {
  final PokeApiService _api = PokeApiService();
  List<Pokemon> _pokemons = [];
  bool _loading = false;
  String? _error;
  PokeFilters _filters = const PokeFilters();

  List<Pokemon> get pokemons => _pokemons;
  bool get loading => _loading;
  String? get error => _error;
  PokeFilters get filters => _filters;

  Future<void> fetchPokemons({String? search}) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      if ((search != null && search.isNotEmpty)) {
        _pokemons = await _api.fetchPokemons(search: search);
      } else if (!_filters.isEmpty) {
        _pokemons = await _api.fetchByFilters(_filters);
      } else {
        _pokemons = await _api.fetchPokemons();
      }
    } catch (e) {
      _error = e.toString();
      _pokemons = [];
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> applyFilters(PokeFilters filters) async {
    _filters = filters;
    await fetchPokemons();
  }
}
