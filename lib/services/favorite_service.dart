import 'package:hive/hive.dart';
import '../models/favorite_meal.dart';

class FavoriteService {
  static const String _boxName = 'favorites';

  static Box<FavoriteMeal> get _box => Hive.box<FavoriteMeal>(_boxName);

  /// Open the Hive box (call during app initialization)
  static Future<void> init() async {
    await Hive.openBox<FavoriteMeal>(_boxName);
  }

  /// Add a meal to favorites
  static Future<void> addFavorite(FavoriteMeal meal) async {
    await _box.put(meal.idMeal, meal);
  }

  /// Remove a meal from favorites
  static Future<void> removeFavorite(String idMeal) async {
    await _box.delete(idMeal);
  }

  /// Get all favorite meals
  static List<FavoriteMeal> getFavorites() {
    return _box.values.toList();
  }

  /// Check if a meal is in favorites
  static bool isFavorite(String idMeal) {
    return _box.containsKey(idMeal);
  }
}
