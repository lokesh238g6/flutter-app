import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';
import '../models/recipe.dart';

class ApiService {
  final String _base = 'https://api.spoonacular.com';

  Future<List<Recipe>> findByIngredients(String ingredients, {int number = 10}) async {
    final key = Config.spoonacularApiKey;
    final uri = Uri.parse('$_base/recipes/findByIngredients')
        .replace(queryParameters: {
      'ingredients': ingredients,
      'number': number.toString(),
      'apiKey': key,
    });

    final res = await http.get(uri);
    if (res.statusCode != 200) {
      throw Exception('Failed to load recipes: ${res.statusCode} ${res.body}');
    }
    final list = json.decode(res.body) as List<dynamic>;
    return list.map((e) => Recipe.fromFindByIngredientsJson(e as Map<String, dynamic>)).toList();
  }

  Future<Recipe> getRecipeInformation(int id) async {
    final key = Config.spoonacularApiKey;
    final uri = Uri.parse('$_base/recipes/$id/information')
        .replace(queryParameters: {'apiKey': key});

    final res = await http.get(uri);
    if (res.statusCode != 200) {
      throw Exception('Failed to load recipe information: ${res.statusCode} ${res.body}');
    }
    final jsonMap = json.decode(res.body) as Map<String, dynamic>;
    return Recipe.fromInformationJson(jsonMap);
  }
}
