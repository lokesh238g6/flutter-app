import 'package:flutter/material.dart';

class IngredientSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSearch;

  const IngredientSearchBar({Key? key, required this.controller, required this.onSearch}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: 'Enter ingredients (comma separated)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              ),
              onSubmitted: (_) => onSearch(),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: onSearch,
            child: const Text('Search'),
          )
        ],
      ),
    );
  }
}
