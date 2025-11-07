import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

class Config {
  static late final String spoonacularApiKey;

  static Future<void> load() async {
    final raw = await rootBundle.loadString('assets/config.json');
    final map = json.decode(raw) as Map<String, dynamic>;
    spoonacularApiKey = map['spoonacularApiKey'] ?? '';
  }
}
