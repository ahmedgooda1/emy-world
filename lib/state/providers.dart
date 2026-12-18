import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/game_state.dart';
import 'game_controller.dart';
import 'save_repository.dart';

final NotifierProvider<GameController, GameState> gameControllerProvider =
    NotifierProvider<GameController, GameState>(GameController.new);

/// The save found on disk at launch, or null on a first run.
final FutureProvider<GameState?> startupSaveProvider =
    FutureProvider<GameState?>((Ref ref) => ref.read(saveRepositoryProvider).read());
