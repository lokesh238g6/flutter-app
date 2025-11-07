import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

import '../providers/recipe_provider.dart';
import '../widgets/search_bar.dart';
import '../widgets/recipe_card.dart';
import 'recipe_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<RecipeProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Recipe Finder')),
      body: RefreshIndicator(
        onRefresh: () async {
          if (_controller.text.trim().isNotEmpty) {
            await prov.search(_controller.text.trim(), forceRefresh: true);
          }
        },
        child: Column(
          children: [
            IngredientSearchBar(
              controller: _controller,
              onSearch: () async {
                final q = _controller.text.trim();
                if (q.isEmpty) return;
                await prov.search(q);
              },
            ),
            // Preset chips for quick Indian recipe searches
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6),
              child: SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    const SizedBox(width: 4),
                    _presetChip(context, prov, 'Paneer Butter', 'paneer,tomato,cream'),
                    _presetChip(context, prov, 'Chicken Curry', 'chicken,garam masala,tomato'),
                    _presetChip(context, prov, 'Aloo Matar', 'potato,peas,oil'),
                    _presetChip(context, prov, 'Masala Rice', 'rice,cardamom,cloves'),
                    _presetChip(context, prov, 'Dal Tadka', 'lentils,turmeric,cumin'),
                    const SizedBox(width: 8),
                  ],
                ),
              ),
            ),
            // North & South Indian grouped chips
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('North Indian', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _presetChip(context, prov, 'Butter Chicken', 'chicken,tomato,cream,butter,garam masala'),
                      _presetChip(context, prov, 'Chole', 'chickpeas,onion,tomato,garam masala'),
                      _presetChip(context, prov, 'Rajma', 'kidney beans,tomato,garam masala'),
                      _presetChip(context, prov, 'Palak Paneer', 'spinach,paneer,garlic'),
                      _presetChip(context, prov, 'Paratha', 'flour,potato,oil'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text('South Indian', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _presetChip(context, prov, 'Dosa', 'rice,urad dal,fenugreek'),
                      _presetChip(context, prov, 'Sambar', 'toor dal,tamarind,drumstick'),
                      _presetChip(context, prov, 'Rasam', 'tomato,tamarind,pepper'),
                      _presetChip(context, prov, 'Fish Curry', 'fish,coconut,turmeric'),
                      _presetChip(context, prov, 'Idli', 'rice,urad dal'),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: Builder(builder: (context) {
                if (prov.loading) {
                  return const Center(child: SpinKitCircle(color: Colors.blue));
                }
                if (prov.error != null) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Error: ${prov.error}'),
                        const SizedBox(height: 8),
                        ElevatedButton(onPressed: () async {
                          if (_controller.text.trim().isNotEmpty) await prov.search(_controller.text.trim(), forceRefresh: true);
                        }, child: const Text('Retry'))
                      ],
                    ),
                  );
                }

                if (prov.recipes.isEmpty) {
                  return const Center(child: Text('No results. Try searching ingredients.'));
                }

                return ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: prov.recipes.length,
                  itemBuilder: (context, i) {
                    final r = prov.recipes[i];
                    return RecipeCard(
                      recipe: r,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RecipeDetailScreen(recipeId: r.id))),
                    );
                  },
                );
              }),
            )
          ],
        ),
      ),
    );
  }

  Widget _presetChip(BuildContext ctx, RecipeProvider prov, String label, String ingredients) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6.0),
      child: ActionChip(
        label: Text(label),
        onPressed: () async {
          _controller.text = ingredients;
          await prov.search(ingredients);
        },
      ),
    );
  }
}
