import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class SplashScreenWidget extends StatelessWidget {
  const SplashScreenWidget({super.key});

  @override
  Widget build(BuildContext context) {
    // Definimos el widget del logo (o cualquier elemento que quieras animar)
    final splashContent = Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Título principal con estilo
          Text(
                'CRUCIGRAMA',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  color: Theme.of(context).colorScheme.primary,
                  letterSpacing: 2,
                ),
              )
              .animate(
                onPlay: (controller) => controller.repeat(),
              ) // Repite la animación
              .fadeIn(duration: 800.ms)
              .shimmer(
                duration: 1500.ms,
                color: Theme.of(context).colorScheme.tertiary.withOpacity(0.5),
              )
              .then(delay: 200.ms)
              .scaleXY(end: 1.05, duration: 800.ms) // Un ligero pulso
              .then(delay: 50.ms)
              .scaleXY(end: 1.0, duration: 800.ms),

          const SizedBox(height: 20),

          // Subtexto que aparece una sola vez
          const Text(
            'Cargando palabras...',
            style: TextStyle(fontSize: 16),
          ).animate().fadeIn(delay: 1000.ms, duration: 500.ms),

          const SizedBox(height: 40),

          // Indicador de progreso (opcional, pero útil)
          SizedBox(
            width: 150,
            child: LinearProgressIndicator(
              color: Theme.of(context).colorScheme.secondary,
              backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
            ),
          ).animate().fadeIn(delay: 1500.ms, duration: 500.ms),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      body: splashContent,
    );
  }
}
