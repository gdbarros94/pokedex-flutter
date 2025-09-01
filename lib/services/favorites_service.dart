import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesService {
  static const _key = 'favorites_v1';
  static FavoritesService? _i;
  FavoritesService._();
  factory FavoritesService() => _i ??= FavoritesService._();

  Future<Set<int>> _getRaw() async {
    final prefs = await SharedPreferences.getInstance();
    final s = prefs.getString(_key);
    if (s == null) return <int>{};
    final list = (json.decode(s) as List).cast<int>();
    return list.toSet();
  }

  Future<bool> isFavorite(int id) async {
    final set = await _getRaw();
    return set.contains(id);
  }

  Future<void> toggle(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final set = await _getRaw();
    if (set.contains(id)) {
      set.remove(id);
    } else {
      set.add(id);
    }
    await prefs.setString(_key, json.encode(set.toList()));
  }

  Future<List<int>> list() async => (await _getRaw()).toList()..sort();
}
