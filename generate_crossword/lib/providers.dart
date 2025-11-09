import 'dart:async';
import 'dart:convert';

import 'package:built_collection/built_collection.dart';
import 'package:flutter/foundation.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/services.dart';
import 'package:riverpod/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:generate_crossword/utils/supabase_service.dart';
import 'main.dart'; // Import main.dart to access _offlineCategoryName

import 'isolates.dart';
import 'model.dart' as model;


part 'providers.g.dart';

const backgroundWorkerCount = 4;

final selectedCategoryProvider = StateProvider<String?>((ref) => null);

/// A provider for the wordlist to use when generating the crossword.
@riverpod
Future<BuiltSet<String>> wordList(Ref ref) async {
  final selectedCategoryName = ref.watch(selectedCategoryProvider);

  if (selectedCategoryName == null) {
    return BuiltSet<String>(); // Return empty set if no category is selected
  }

  List<String> words = [];

  // If the offline category is selected, always load from assets/words.txt
  if (selectedCategoryName == offlineCategoryName) {
    debugPrint('Offline category selected. Loading words from assets/words.txt');
    words = await _loadWordsFromAsset();
  } else {
    final connectivityResult = await (Connectivity().checkConnectivity());

    if (connectivityResult.contains(ConnectivityResult.none)) {
      debugPrint('No internet connection. Loading words from assets/words.txt');
      words = await _loadWordsFromAsset();
    } else {
      try {
        // Attempt to fetch words from Supabase
        final supabaseWords = await SupabaseService().getWordsForCategory(selectedCategoryName);
        words = supabaseWords;
        debugPrint('Words loaded from Supabase for category: $selectedCategoryName');
      } catch (e) {
        debugPrint('Error fetching words from Supabase for $selectedCategoryName: $e. Falling back to assets/words.txt');
        words = await _loadWordsFromAsset();
      }
    }
  }

  // This codebase requires that all words consist of lowercase characters
  // in the range 'a'-'z'. Words containing uppercase letters will be
  // lowercased, and words containing runes outside this range will
  // be removed.

  final re = RegExp(r'^[a-z]+$');
  return words
      .toBuiltSet()
      .rebuild(
        (b) => b
          ..map((word) => word.toLowerCase().trim())
          ..where((word) => word.length > 2)
          ..where((word) => re.hasMatch(word)),
      );
}

Future<List<String>> _loadWordsFromAsset() async {
  final String response = await rootBundle.loadString('assets/words.txt');
  return LineSplitter.split(response).toList();
}

/// An enumeration for different sizes of [model.Crossword]s.
enum CrosswordSize {
  small(width: 20, height: 11, timeLimitMinutes: 5),
  medium(width: 40, height: 22, timeLimitMinutes: 10),
  large(width: 80, height: 44, timeLimitMinutes: 15),
  xlarge(width: 160, height: 88, timeLimitMinutes: 25),
  xxlarge(width: 500, height: 500, timeLimitMinutes: 30);

  const CrosswordSize({required this.width, required this.height, required this.timeLimitMinutes});

  final int width;
  final int height;
  final int timeLimitMinutes;
  String get label => '$width x $height';
}

/// A provider that holds the current size of the crossword to generate.
@Riverpod(keepAlive: true)
class Size extends _$Size {
  var _size = CrosswordSize.medium;

  @override
  CrosswordSize build() => _size;

  void setSize(CrosswordSize size) {
    _size = size;
    ref.invalidateSelf();
  }
}

@riverpod
Stream<model.WorkQueue> workQueue(Ref ref) async* {
  final size = ref.watch(sizeProvider);
  final wordListAsync = ref.watch(wordListProvider);
  final emptyCrossword = model.Crossword.crossword(
    width: size.width,
    height: size.height,
  );
  final emptyWorkQueue = model.WorkQueue.from(
    crossword: emptyCrossword,
    candidateWords: BuiltSet<String>(),
    startLocation: model.Location.at(0, 0),
  );

  yield* wordListAsync.when(
    data: (wordList) => exploreCrosswordSolutions(
      crossword: emptyCrossword,
      wordList: wordList,
      maxWorkerCount: backgroundWorkerCount,
    ),
    error: (error, stackTrace) async* {
      debugPrint('Error loading word list: $error');
      yield emptyWorkQueue;
    },
    loading: () async* {
      yield emptyWorkQueue;
    },
  );
}

@riverpod
class Puzzle extends AutoDisposeNotifier<model.PuzzleState> {
  Timer? _timer;

  @override
  model.PuzzleState build() {
    final size = ref.watch(sizeProvider);
    final wordList = ref.watch(wordListProvider).value;
    final workQueue = ref.watch(workQueueProvider).value;

    // Initialize with a default state. This will be the initial state when the provider is first accessed.
    // If the crossword size changes, or a new crossword is generated, we will update this state.
    final initialGame = model.CrosswordPuzzleGame.from(
      crossword: model.Crossword.crossword(width: size.width, height: size.height),
      candidateWords: BuiltSet<String>(),
    );

    var currentPuzzleState = model.PuzzleState((b) => b
      ..game.replace(initialGame)
      ..remainingTime = Duration(minutes: size.timeLimitMinutes)
      ..timeIsUp = false
      ..score = 0,
    );

    // If a new crossword is completed and it's different from the current one, update the state.
    if (wordList != null &&
        workQueue != null &&
        workQueue.isCompleted &&
        currentPuzzleState.game.crossword != workQueue.crossword) {
      compute(_puzzleFromCrosswordTrampoline, (
        workQueue.crossword,
        wordList,
      )).then((puzzle) {
        // Only update if the puzzle is actually different to avoid unnecessary rebuilds
        if (state.game != puzzle) {
          _timer?.cancel();
          state = state.rebuild((b) => b
            ..game.replace(puzzle)
            ..remainingTime = Duration(minutes: size.timeLimitMinutes)
            ..timeIsUp = false
            ..score = 0,
          );
          _startTimer();
        }
      });
    }

    ref.onDispose(() {
      _timer?.cancel();
    });

    return currentPuzzleState;
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.remainingTime.inSeconds == 0) {
        state = state.rebuild((b) => b
          ..timeIsUp = true,
        );
        _timer?.cancel();
      } else {
        state = state.rebuild((b) => b
          ..remainingTime = state.remainingTime - const Duration(seconds: 1),
        );
      }
      if (state.game.solved) {
        _timer?.cancel();
      }
    });
  }

  Future<bool> selectWord({
    required model.Location location,
    required String word,
    required model.Direction direction,
  }) async {
    final crosswordWord = model.CrosswordWord.word(
      word: word,
      location: location,
      direction: direction,
    );

    final isDeselecting = state.game.selectedWords.contains(crosswordWord);

    final candidate = await compute(_puzzleSelectWordTrampoline, (
      state.game,
      location,
      word,
      direction,
    ));

    if (candidate != null) {
      int scoreChange = 0;
      if (isDeselecting) {
        scoreChange = -word.length;
      } else {
        scoreChange = word.length;
      }

      state = state.rebuild((b) => b
        ..game.replace(candidate)
        ..score = state.score + scoreChange,
      );
      return true;
    } else {
      debugPrint('Invalid word selection: $word');
      return false;
    }
  }

  bool canSelectWord({
    required model.Location location,
    required String word,
    required model.Direction direction,
  }) {
    return state.game.canSelectWord(
      location: location,
      word: word,
      direction: direction,
    );
  }
}

// Trampoline functions to disentangle these Isolate target calls from the
// unsendable reference to the [Puzzle] provider.

Future<model.CrosswordPuzzleGame> _puzzleFromCrosswordTrampoline(
  (model.Crossword, BuiltSet<String>) args,
) async =>
    model.CrosswordPuzzleGame.from(crossword: args.$1, candidateWords: args.$2);

model.CrosswordPuzzleGame? _puzzleSelectWordTrampoline(
  (model.CrosswordPuzzleGame, model.Location, String, model.Direction) args,
) => args.$1.selectWord(location: args.$2, word: args.$3, direction: args.$4);
