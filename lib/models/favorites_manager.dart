import 'package:shared_preferences/shared_preferences.dart';
import 'country.dart';

class FavoritesManager {
  FavoritesManager._private();
  static final FavoritesManager instance = FavoritesManager._private();

  final List<Country> _favorites = [];
  SharedPreferences? _prefs;

  static const _key = 'favorites_names';

  List<Country> get favorites => List.unmodifiable(_favorites);

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    final stored = _prefs!.getStringList(_key) ?? [];
    // stored contains country names (as identifier). We keep map from name to Country only when available
    // Because we only store names, on app start favorites list will be empty until countries loaded and matched.
    // To keep UI consistent, we store the names in memory as placeholder Country(name:..., region: 'Unknown', population:0)
    _favorites.clear();
    for (final name in stored) {
      _favorites.add(Country(name: name, region: 'Unknown', population: 0));
    }
  }

  bool isFavorite(Country c) => _favorites.any((e) => e.name == c.name);

  Future<void> toggle(Country c) async {
    if (isFavorite(c)) {
      _favorites.removeWhere((e) => e.name == c.name);
    } else {
      _favorites.add(c);
    }
    await _save();
  }

  Future<void> _save() async {
    if (_prefs == null) return;
    final names = _favorites.map((e) => e.name).toList();
    await _prefs!.setStringList(_key, names);
  }
}
