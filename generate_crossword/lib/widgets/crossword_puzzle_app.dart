import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers.dart';
import 'crossword_generator_widget.dart';
import 'crossword_puzzle_widget.dart';
import 'puzzle_completed_widget.dart';
import 'game_over_widget.dart';

class CrosswordPuzzleApp extends StatelessWidget {
  const CrosswordPuzzleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return _EagerInitialization(
      child: Scaffold(
        appBar: AppBar(
          title: Consumer(
            builder: (context, ref, child) {
              final puzzleState = ref.watch(puzzleProvider);
              final remainingTime = puzzleState.remainingTime;
              final timeIsUp = puzzleState.timeIsUp;
              final score = puzzleState.score;
              final selectedCategory = ref.watch(selectedCategoryProvider);

              if (selectedCategory == null) {
                return const Text('Categoría no seleccionada'); // Placeholder
              }

              String twoDigits(int n) => n.toString().padLeft(2, '0');
              final minutes = twoDigits(remainingTime.inMinutes.remainder(60));
              final seconds = twoDigits(remainingTime.inSeconds.remainder(60));

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(selectedCategory), // Use selectedCategory directly (non-null asserted as per logic)
                  Text(
                    timeIsUp
                        ? 'Time\'s Up! Score: $score'
                        : 'Time: $minutes:$seconds | Score: $score',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              );
            },
          ),
          backgroundColor: Colors.blue,
          actions: const [_CrosswordPuzzleAppMenu(key: ValueKey('CrosswordAppMenu'))],
        ),
        body: SafeArea(
          child: Consumer(
            builder: (context, ref, _) {
              final selectedCategory = ref.watch(selectedCategoryProvider);

              // If selectedCategory is null here, it indicates an unhandled state.
              // The CategoriesMenu should ensure a category is selected before navigating here.
              // For now, we'll assume it's not null if we reach this point in the game flow.
              // If it can be null, a more robust error handling or redirection might be needed.
              // For the purpose of fixing the immediate error, we'll proceed assuming it's not null.

              final wordListAsync = ref.watch(wordListProvider); // Watch wordListProvider directly
              final workQueueAsync = ref.watch(workQueueProvider);
              final puzzleState = ref.watch(puzzleProvider);
              final puzzleSolved = puzzleState.game.solved;
              final timeIsUp = puzzleState.timeIsUp;

              if (timeIsUp) return const GameOverWidget();

              return wordListAsync.when(
                data: (wordList) {
                  if (wordList.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'No se encontraron palabras para esta categoría.',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton(
                            onPressed: () {
                              ref.read(selectedCategoryProvider.notifier).state = null; // Clear selected category
                              Navigator.pop(context); // Go back to category selection
                            },
                            child: const Text('Volver al menú de categorías'),
                          ),
                        ],
                      ),
                    );
                  }
                  // If wordList is not empty, proceed with workQueueAsync
                  return workQueueAsync.when(
                    data: (workQueue) {
                      if (puzzleSolved) return const PuzzleCompletedWidget();
                      if (workQueue.isCompleted &&
                          workQueue.crossword.characters.isNotEmpty) {
                        return const CrosswordPuzzleWidget();
                      }
                      return const CrosswordGeneratorWidget();
                    },
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (error, stackTrace) =>
                        Center(child: Text('Error al generar crucigrama: $error')),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stackTrace) =>
                    Center(child: Text('Error al cargar palabras: $error')),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _EagerInitialization extends ConsumerWidget {
  const _EagerInitialization({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(wordListProvider);
    return child;
  }
}

class _CrosswordPuzzleAppMenu extends ConsumerWidget {
  const _CrosswordPuzzleAppMenu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MenuAnchor(
    menuChildren: [
      for (final entry in CrosswordSize.values)
        MenuItemButton(
          onPressed: () => ref.read(sizeProvider.notifier).setSize(entry),
          leadingIcon: entry == ref.watch(sizeProvider)
              ? const Icon(Icons.radio_button_checked_outlined)
              : const Icon(Icons.radio_button_unchecked_outlined),
          child: Text(entry.label),
        ),
    ],
    builder: (context, controller, child) => IconButton(
      onPressed: () => controller.open(),
      icon: const Icon(Icons.settings),
    ),
  );
}
