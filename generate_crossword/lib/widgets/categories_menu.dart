import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers.dart';
import 'crossword_puzzle_app.dart';

class CategoriesMenu extends ConsumerWidget {
  const CategoriesMenu({super.key});

  final List<String> _hardcodedCategories = const [
    'Anime',
    'Paises',
    'Peliculas',
    'Deportes',
    'Salon 4C',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bienvenido al crucigrama'),
        backgroundColor: Colors.blue,
      ),
      body: Center(
        child: ListView.builder(
          itemCount: _hardcodedCategories.length,
          itemBuilder: (context, index) {
            final categoryDisplayName = _hardcodedCategories[index];
            // Special handling for "Salon 4C" to match database 'salon4c'
            final categoryNameForSupabase = categoryDisplayName == 'Salon 4C'
                ? 'salon4c' // No space, all lowercase
                : categoryDisplayName.toLowerCase();

            return Card(
              margin: const EdgeInsets.all(8),
              child: ListTile(
                title: Text(categoryDisplayName),
                trailing: const Icon(Icons.play_arrow),
                onTap: () {
                  ref.read(selectedCategoryProvider.notifier).state = categoryNameForSupabase;
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CrosswordPuzzleApp(),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
