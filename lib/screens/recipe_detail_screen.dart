import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

import '../providers/recipe_provider.dart';
import '../models/recipe.dart';

class RecipeDetailScreen extends StatefulWidget {
  final int recipeId;
  const RecipeDetailScreen({Key? key, required this.recipeId}) : super(key: key);

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  Recipe? _recipe;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    final prov = Provider.of<RecipeProvider>(context, listen: false);
    final fetched = await prov.fetchDetails(widget.recipeId);
    if (fetched == null) {
      setState(() { _error = prov.error; _loading = false; });
      return;
    }
    setState(() { _recipe = fetched; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<RecipeProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(_recipe?.title ?? 'Recipe'),
        actions: [
          if (_recipe != null)
            IconButton(
              icon: Icon(prov.isFavorite(_recipe!) ? Icons.favorite : Icons.favorite_border),
              onPressed: () async {
                await prov.toggleFavorite(_recipe!);
                setState(() {});
              },
            )
        ],
      ),
      body: _loading
          ? const Center(child: SpinKitCircle(color: Colors.blue))
          : _error != null
              ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Text('Error: $_error'), const SizedBox(height: 8), ElevatedButton(onPressed: _load, child: const Text('Retry'))]))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_recipe?.image != null && _recipe!.image.isNotEmpty)
                        CachedNetworkImage(imageUrl: _recipe!.image, height: 220, width: double.infinity, fit: BoxFit.cover),
                      const SizedBox(height: 12),
                      Text(_recipe?.title ?? '', style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 8),
                      Text('Ingredients', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 6),
                      if (_recipe?.extendedIngredients != null)
                        ..._recipe!.extendedIngredients!.map((s) => Padding(padding: const EdgeInsets.symmetric(vertical: 2.0), child: Text('• $s'))).toList()
                      else
                        const Text('No ingredient details available.'),
                      const SizedBox(height: 12),
                      Text('Instructions', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 6),
                      _recipe?.instructions != null && _recipe!.instructions!.isNotEmpty
                          ? Text(_recipe!.instructions!.replaceAll(RegExp(r'<[^>]*>|\n'), '\n'))
                          : const Text('No instructions available.'),
                    ],
                  ),
                ),
    );
  }
}
