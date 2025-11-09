import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class WelcomeMenuWidget extends ConsumerWidget {
  const WelcomeMenuWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'No hay conexión a internet o modo offline.',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 20),
          Text(
            'Por favor, conéctate a internet para seleccionar una categoría.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
