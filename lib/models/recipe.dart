import 'package:hive/hive.dart';

@HiveType(typeId: 0)
class Recipe extends HiveObject {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String image;

  @HiveField(3)
  final List<String> usedIngredients;

  @HiveField(4)
  final List<String> missedIngredients;

  @HiveField(5)
  final String? instructions; // may be null until details fetched

  @HiveField(6)
  final List<String>? extendedIngredients;

  Recipe({
    required this.id,
    required this.title,
    required this.image,
    this.usedIngredients = const [],
    this.missedIngredients = const [],
    this.instructions,
    this.extendedIngredients,
  });

  factory Recipe.fromFindByIngredientsJson(Map<String, dynamic> json) {
    final used = (json['usedIngredients'] as List<dynamic>?)
            ?.map((e) => e['originalString']?.toString() ?? e['name'].toString())
            .cast<String>()
            .toList() ??
        [];
    final missed = (json['missedIngredients'] as List<dynamic>?)
            ?.map((e) => e['originalString']?.toString() ?? e['name'].toString())
            .cast<String>()
            .toList() ??
        [];

    return Recipe(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      image: json['image'] as String? ?? '',
      usedIngredients: used,
      missedIngredients: missed,
    );
  }

  factory Recipe.fromInformationJson(Map<String, dynamic> json) {
    final extIng = (json['extendedIngredients'] as List<dynamic>?)
        ?.map((e) => e['originalString']?.toString() ?? e['name'].toString())
        .cast<String>()
        .toList();

    return Recipe(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      image: json['image'] as String? ?? '',
      instructions: json['instructions'] as String? ?? json['summary'] as String? ?? '',
      extendedIngredients: extIng,
    );
  }
}

// Manual TypeAdapter for Recipe (so build_runner isn't required)
class RecipeAdapter extends TypeAdapter<Recipe> {
  @override
  final int typeId = 0;

  @override
  Recipe read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (var i = 0; i < numOfFields; i++) {
      final key = reader.readByte();
      fields[key] = reader.read();
    }
    return Recipe(
      id: fields[0] as int,
      title: fields[1] as String,
      image: fields[2] as String,
      usedIngredients: (fields[3] as List?)?.cast<String>() ?? [],
      missedIngredients: (fields[4] as List?)?.cast<String>() ?? [],
      instructions: fields[5] as String?,
      extendedIngredients: (fields[6] as List?)?.cast<String>(),
    );
  }

  @override
  void write(BinaryWriter writer, Recipe obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.image)
      ..writeByte(3)
      ..write(obj.usedIngredients)
      ..writeByte(4)
      ..write(obj.missedIngredients)
      ..writeByte(5)
      ..write(obj.instructions)
      ..writeByte(6)
      ..write(obj.extendedIngredients);
  }
}
