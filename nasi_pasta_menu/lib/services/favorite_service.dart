
import 'package:shared_preferences/shared_preferences.dart';

class FavoriteService {
  static const String favoriteKey = 'favorite_meal_ids';

  Future<Set<String>> getFavoriteIds() async {
    final prefs = await SharedPreferences.getInstance();

    return (prefs.getStringList(favoriteKey) ?? const <String>[]).toSet();
  }

  Future<Set<String>> toggleFavorite(String id) async {
    final prefs = await SharedPreferences.getInstance();

    final favorites =
        (prefs.getStringList(favoriteKey) ?? const <String>[]).toSet();

    if (favorites.contains(id)) {
      favorites.remove(id);
    } else {
      favorites.add(id);
    }

    await prefs.setStringList(favoriteKey, favorites.toList());

    return favorites;
  }
}
