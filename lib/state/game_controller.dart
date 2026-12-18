import 'dart:async';
import 'dart:ui' show Offset;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/places.dart';
import '../data/route.dart';
import '../domain/game_state.dart';
import 'save_repository.dart';

const int coinsPerStop = 5;
const int lovePerStop = 1;
const Duration autosaveDebounce = Duration(milliseconds: 1500);

/// Owns the player's progress. The walking position is kept off the state so a
/// 60 fps walk never rebuilds the HUD; it is merged in when a save is written.
class GameController extends Notifier<GameState> {
  Timer? _debounce;
  Offset lastPosition = const Offset(-58, 86);

  @override
  GameState build() {
    ref.onDispose(() => _debounce?.cancel());
    return GameState.fresh;
  }

  SaveRepository get _repo => ref.read(saveRepositoryProvider);

  void hydrate(GameState loaded) {
    lastPosition = Offset(loaded.playerX, loaded.playerZ);
    state = loaded;
  }

  void rememberPosition(double x, double z) {
    lastPosition = Offset(x, z);
  }

  void finishIntro() {
    state = state.copyWith(introSeen: true);
    _scheduleSave();
  }

  void addCoins(int amount) {
    if (amount == 0) return;
    state = state.copyWith(coins: state.coins + amount);
    _scheduleSave();
  }

  /// Completes a tour stop once. Returns true when it counted.
  bool completeStop(String placeId) {
    if (state.visited.contains(placeId)) return false;
    final List<String> visited = <String>[...state.visited, placeId];
    state = state.copyWith(
      coins: state.coins + coinsPerStop,
      love: state.love + lovePerStop,
      stopsDone: state.stopsDone + 1,
      visited: visited,
    );
    _scheduleSave();
    return true;
  }

  void setInterior(String? placeId) {
    state = state.copyWith(
      interiorPlaceId: placeId,
      clearInterior: placeId == null,
    );
    _scheduleSave();
  }

  void reset() {
    state = GameState.fresh;
    lastPosition = const Offset(-58, 86);
    _scheduleSave();
  }

  GameState get snapshot => state.copyWith(
        playerX: lastPosition.dx,
        playerZ: lastPosition.dy,
        savedAtMs: DateTime.now().millisecondsSinceEpoch,
      );

  void _scheduleSave() {
    _debounce?.cancel();
    _debounce = Timer(autosaveDebounce, () {
      unawaited(saveNow());
    });
  }

  Future<void> saveNow() async {
    _debounce?.cancel();
    try {
      await _repo.write(snapshot);
    } on Object catch (error) {
      debugPrint('autosave failed: $error');
    }
  }

  /// The place the arrow points at, or null when this build's route is done.
  Place? get nextStop {
    if (state.stopsDone >= sliceStopCount) return null;
    return stopPlace(state.stopsDone);
  }
}
