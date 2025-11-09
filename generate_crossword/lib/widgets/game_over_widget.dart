import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../utils.dart';
import '../providers.dart';

class GameOverWidget extends ConsumerStatefulWidget {
  const GameOverWidget({super.key});

  @override
  ConsumerState<GameOverWidget> createState() => _GameOverWidgetState();
}

class _GameOverWidgetState extends ConsumerState<GameOverWidget> {
  double _opacity = 0.0;

  @override
  void initState() {
    super.initState();
    GameFeedback.playGameOver();
    Future.delayed(const Duration(milliseconds: 100), () {
      setState(() {
        _opacity = 1.0;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedOpacity(
            opacity: _opacity,
            duration: const Duration(seconds: 1),
            curve: Curves.easeIn,
            child: const Text(
              '¡Juego Terminado!',
              style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              ref.invalidate(puzzleProvider);
              ref.invalidate(workQueueProvider);
            },
            child: const Text('Intentar de nuevo'),
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () {
              ref.read(selectedCategoryProvider.notifier).state = null;
              Navigator.pop(context);
            },
            child: const Text('Volver al menú de opciones'),
          ),
        ],
      ),
    );
  }
}