import 'dart:convert';
import 'dart:io' show File; // File not available on web
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/pokemon.dart';

class HistoryEntry {
  final int id;
  final String name;
  final String imageUrl;
  final DateTime viewedAt;

  HistoryEntry({required this.id, required this.name, required this.imageUrl, required this.viewedAt});

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'imageUrl': imageUrl,
        'viewedAt': viewedAt.toIso8601String(),
      };

  static HistoryEntry fromJson(Map<String, dynamic> json) => HistoryEntry(
        id: json['id'] as int,
        name: json['name'] as String,
        imageUrl: json['imageUrl'] as String,
        viewedAt: DateTime.parse(json['viewedAt'] as String),
      );
}

class HistoryService {
  static const _prefsKey = 'history_entries_v1';
  static final HistoryService _instance = HistoryService._internal();
  factory HistoryService() => _instance;
  HistoryService._internal();

  Future<void> addViewed(Pokemon p) async {
    final entry = HistoryEntry(id: p.id, name: p.name, imageUrl: p.imageUrl, viewedAt: DateTime.now());
    final list = await getHistory();
    // Remove duplicates by id then add to front
    final filtered = list.where((e) => e.id != entry.id).toList();
    filtered.insert(0, entry);
    // Keep last 100
    final limited = filtered.take(100).toList();
    await _saveAll(limited);
  }

  Future<List<HistoryEntry>> getHistory() async {
    try {
      if (kIsWeb) {
        final prefs = await SharedPreferences.getInstance();
        final jsonStr = prefs.getString(_prefsKey);
        if (jsonStr == null) return [];
        final data = json.decode(jsonStr) as List;
        return data.map((e) => HistoryEntry.fromJson(e as Map<String, dynamic>)).toList();
      } else {
        final file = await _getFile();
        if (!await file.exists()) return [];
        final jsonStr = await file.readAsString();
        final data = json.decode(jsonStr) as List;
        return data.map((e) => HistoryEntry.fromJson(e as Map<String, dynamic>)).toList();
      }
    } catch (_) {
      return [];
    }
  }

  Future<void> clear() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefsKey);
    } else {
      final file = await _getFile();
      if (await file.exists()) {
        await file.delete();
      }
    }
  }

  Future<void> _saveAll(List<HistoryEntry> entries) async {
    final jsonStr = json.encode(entries.map((e) => e.toJson()).toList());
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, jsonStr);
    } else {
      final file = await _getFile();
      await file.writeAsString(jsonStr, flush: true);
    }
  }

  Future<File> _getFile() async {
    final dir = await getApplicationSupportDirectory();
    final path = '${dir.path}/pokedex_history.json';
    return File(path);
  }
}
