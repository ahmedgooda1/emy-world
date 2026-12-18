import 'package:flutter/foundation.dart';

/// Everything the save file carries. Immutable; the controller swaps copies.
@immutable
class GameState {
  const GameState({
    this.coins = 0,
    this.love = 0,
    this.stopsDone = 0,
    this.visited = const <String>[],
    this.playerX = -58,
    this.playerZ = 86,
    this.interiorPlaceId,
    this.introSeen = false,
    this.savedAtMs = 0,
  });

  /// Bumped when the payload shape changes; [fromJson] refuses other versions.
  static const int schemaVersion = 1;

  final int coins;
  final int love;
  final int stopsDone;
  final List<String> visited;
  final double playerX;
  final double playerZ;

  /// Non-null while the player is inside a place's interior.
  final String? interiorPlaceId;
  final bool introSeen;
  final int savedAtMs;

  static const GameState fresh = GameState();

  bool get hasProgress => stopsDone > 0 || coins > 0 || visited.isNotEmpty;

  bool get isInside => interiorPlaceId != null;

  GameState copyWith({
    int? coins,
    int? love,
    int? stopsDone,
    List<String>? visited,
    double? playerX,
    double? playerZ,
    String? interiorPlaceId,
    bool clearInterior = false,
    bool? introSeen,
    int? savedAtMs,
  }) {
    return GameState(
      coins: coins ?? this.coins,
      love: love ?? this.love,
      stopsDone: stopsDone ?? this.stopsDone,
      visited: visited ?? this.visited,
      playerX: playerX ?? this.playerX,
      playerZ: playerZ ?? this.playerZ,
      interiorPlaceId:
          clearInterior ? null : (interiorPlaceId ?? this.interiorPlaceId),
      introSeen: introSeen ?? this.introSeen,
      savedAtMs: savedAtMs ?? this.savedAtMs,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'v': schemaVersion,
      'coins': coins,
      'love': love,
      'stopsDone': stopsDone,
      'visited': visited,
      'x': playerX,
      'z': playerZ,
      'inside': interiorPlaceId,
      'introSeen': introSeen,
      'savedAt': savedAtMs,
    };
  }

  /// Returns null when the payload is not a save this build understands.
  static GameState? fromJson(Map<String, dynamic> json) {
    final Object? version = json['v'];
    if (version is! int || version != schemaVersion) return null;
    final Object? rawVisited = json['visited'];
    final List<String> visited = <String>[];
    if (rawVisited is List) {
      for (final Object? item in rawVisited) {
        if (item is String) visited.add(item);
      }
    }
    double number(Object? value, double fallback) {
      if (value is num) return value.toDouble();
      return fallback;
    }

    int integer(Object? value, int fallback) {
      if (value is num) return value.toInt();
      return fallback;
    }

    return GameState(
      coins: integer(json['coins'], 0),
      love: integer(json['love'], 0),
      stopsDone: integer(json['stopsDone'], 0),
      visited: visited,
      playerX: number(json['x'], -58),
      playerZ: number(json['z'], 86),
      interiorPlaceId: json['inside'] is String ? json['inside'] as String : null,
      introSeen: json['introSeen'] == true,
      savedAtMs: integer(json['savedAt'], 0),
    );
  }

  /// «أصحاب» to «قلب واحد».
  String get affectionTier {
    if (love >= 15) return 'قلب واحد';
    if (love >= 10) return 'إيمي بتحبك';
    if (love >= 5) return 'قريبين من بعض';
    return 'أصحاب';
  }

  @override
  String toString() =>
      'GameState(coins: $coins, love: $love, stops: $stopsDone, inside: $interiorPlaceId)';
}
