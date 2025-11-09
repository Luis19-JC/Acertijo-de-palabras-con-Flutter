import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'widgets/crossword_puzzle_app.dart';
import 'widgets/categories_menu.dart';
import 'providers.dart';
// 💡 Importamos el nuevo widget de splash
import 'widgets/splash_screen_widget.dart';

const String offlineCategoryName = 'offline_local_words';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 🔊 Inicializa sonidos (esto se hace antes de runApp)
  await FlameAudio.bgm.initialize();
  await FlameAudio.audioCache.loadAll([
    'error.mp3',
    'success.mp3',
    'victory.mp3',
    'gameover.mp3',
  ]);

  // 🌐 Inicializa Supabase (esto se hace antes de runApp)
  await Supabase.initialize(
    url: 'https://ddhleudoxeeaudtjlmvm.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImRkaGxldWRveGVlYXVkdGpsbXZtIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjI1MDU1MTQsImV4cCI6MjA3ODA4MTUxNH0.adhNCa45TXwgprQPCdTzzqCfG6fUXZ-5AVCN1PBHFPU',
  );

  runApp(const ProviderScope(child: CrosswordPuzzleRoot()));
}

class CrosswordPuzzleRoot extends ConsumerStatefulWidget {
  const CrosswordPuzzleRoot({super.key});

  @override
  ConsumerState<CrosswordPuzzleRoot> createState() =>
      _CrosswordPuzzleRootState();
}

class _CrosswordPuzzleRootState extends ConsumerState<CrosswordPuzzleRoot> {
  // Inicializamos a null para indicar que la verificación está pendiente
  bool? _online;

  @override
  void initState() {
    super.initState();
    // ⚠️ Ejecutamos la verificación de conexión inmediatamente después de la construcción inicial del widget
    _checkConnection();
  }

  Future<void> _checkConnection() async {
    // Agregamos un pequeño retraso mínimo para permitir que la animación se vea
    // La duración de la animación es de ~2.5 segundos, así que esperamos 3s.
    await Future.delayed(const Duration(seconds: 3));

    bool isOnline = false;
    try {
      // Intentamos acceder a Supabase
      await Supabase.instance.client.from('categories').select().limit(1);
      isOnline = true;
    } catch (_) {
      isOnline = false;
      // Si está offline, configura una categoría predeterminada para la carga local
      ref.read(selectedCategoryProvider.notifier).state = offlineCategoryName;
    }

    // Actualizamos el estado solo después de que todas las inicializaciones y esperas han terminado
    if (mounted) {
      setState(() => _online = isOnline);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Si _online es null, mostramos la pantalla de splash animada
    if (_online == null) {
      // 💡 Usamos MaterialApp aquí para que el widget splash tenga ThemeData.
      return MaterialApp(
        title: 'Juego del Crucigrama',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: Colors.blue,
          brightness: Brightness.light,
        ),
        // 🚀 Muestra la animación de splash mientras carga
        home: const SplashScreenWidget(),
      );
    }

    // Si _online tiene un valor (verdadero o falso), navegamos al contenido principal
    return MaterialApp(
      title: 'Juego del Crucigrama',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        brightness: Brightness.light,
      ),
      // Usa el operador ternario para mostrar la pantalla correcta
      home: _online! ? const CategoriesMenu() : const CrosswordPuzzleApp(),
    );
  }
}
