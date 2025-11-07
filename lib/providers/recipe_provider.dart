import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

import '../models/recipe.dart';
import '../services/api_service.dart';

class RecipeProvider extends ChangeNotifier {
  final ApiService apiService;

  RecipeProvider({required this.apiService}) {
    _loadFavorites();
  }

  List<Recipe> _recipes = [];
  List<Recipe> get recipes => _recipes;

  bool _loading = false;
  bool get loading => _loading;

  String? _error;
  String? get error => _error;

  // Don't call Hive.box at field initialization time (may run before boxes are opened
  // or cause double-open in some restart scenarios). Use getters so boxes are
  // accessed lazily after Hive has been initialized/opened in `main()`.
  List<Recipe> _favorites = [];
  List<Recipe> get favorites => _favorites;

  Box<Recipe> get _favoritesBox => Hive.box<Recipe>('favorites');
  Box get _cacheBox => Hive.box('cache');

  Future<void> _loadFavorites() async {
    if (!Hive.isBoxOpen('favorites')) {
      await Hive.openBox<Recipe>('favorites');
    }
    _favorites = _favoritesBox.values.cast<Recipe>().toList();
    notifyListeners();
  }

  bool isFavorite(Recipe r) => _favorites.any((e) => e.id == r.id);

  Future<void> toggleFavorite(Recipe r) async {
    if (isFavorite(r)) {
      final key = _favoritesBox.keys.firstWhere((k) {
        final item = _favoritesBox.get(k) as Recipe;
        return item.id == r.id;
      }, orElse: () => null);
      if (key != null) await _favoritesBox.delete(key);
    } else {
      await _favoritesBox.add(r);
    }
    await _loadFavorites();
  }

  Future<void> search(String ingredients, {int number = 10, bool forceRefresh = false}) async {
    try {
      _loading = true;
      _error = null;
      notifyListeners();

        final cacheKey = ingredients.trim().toLowerCase();
        if (!Hive.isBoxOpen('cache')) {
          await Hive.openBox('cache');
        }
        if (!forceRefresh && _cacheBox.containsKey(cacheKey)) {
          final cached = _cacheBox.get(cacheKey) as List<dynamic>;
          _recipes = cached.cast<Recipe>().toList();
          _loading = false;
          notifyListeners();
          return;
        }

        final results = await apiService.findByIngredients(ingredients, number: number);
        _recipes = results;
        await _cacheBox.put(cacheKey, results);
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<Recipe?> fetchDetails(int id) async {
    try {
      return await apiService.getRecipeInformation(id);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }
}
