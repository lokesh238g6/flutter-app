# Recipe Finder App

A Flutter starter app to search recipes by ingredients using the Spoonacular API. Features:

- Ingredient-based search
- Recipe details screen
- Favorites persisted with Hive
- Caching of last search results
- Loading and error states

Setup
1. Install Flutter and ensure it's on your PATH.
2. Replace the API key in `assets/config.json` with your Spoonacular API key.
3. From the project root run:

```bash
flutter pub get
flutter run
```

Notes
- Hive boxes are initialized in `main.dart`.
- The configuration is read from `assets/config.json`.
