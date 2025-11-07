import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'config.dart';
import 'models/recipe.dart';
import 'services/api_service.dart';
import 'providers/recipe_provider.dart';
import 'screens/home_screen.dart';
import 'screens/favorites_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Load configuration (API key)
  await Config.load();

  // Init Hive and boxes
  await Hive.initFlutter();
  // Register adapter only if not already registered (prevents duplicate registration on hot-restart)
  if (!Hive.isAdapterRegistered(RecipeAdapter().typeId)) {
    Hive.registerAdapter(RecipeAdapter());
  }

  // Open boxes only if they are not already open to avoid HiveError on re-run/hot-restart
  if (!Hive.isBoxOpen('favorites')) {
    await Hive.openBox<Recipe>('favorites');
  }
  if (!Hive.isBoxOpen('cache')) {
    await Hive.openBox('cache');
  }

  runApp(const RecipeFinderApp());
}

class RecipeFinderApp extends StatefulWidget {
  const RecipeFinderApp({Key? key}) : super(key: key);

  @override
  State<RecipeFinderApp> createState() => _RecipeFinderAppState();
}

class _RecipeFinderAppState extends State<RecipeFinderApp> {
  int _selectedIndex = 0;

  final _apiService = ApiService();

  @override
  Widget build(BuildContext context) {
    final _screens = [
      const HomeScreen(),
      const FavoritesScreen(),
    ];

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => RecipeProvider(apiService: _apiService)),
      ],
      child: MaterialApp(
        title: 'Recipe Finder',
        theme: ThemeData(primarySwatch: Colors.blue),
        home: Scaffold(
          body: _screens[_selectedIndex],
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: (i) => setState(() => _selectedIndex = i),
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Home'),
              BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'Favorites'),
            ],
          ),
        ),
      ),
    );
  }
}
