import 'package:flutter/foundation.dart';
import '../models/pokemon.dart';

class SelectionProvider extends ChangeNotifier {
  Pokemon? _selected;

  Pokemon? get selected => _selected;

  void select(Pokemon p) {
    if (_selected?.id == p.id) return;
    _selected = p;
    notifyListeners();
  }

  void clear() {
    _selected = null;
    notifyListeners();
  }
}
