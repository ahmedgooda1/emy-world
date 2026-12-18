import 'dart:convert';

import 'package:emy_world/data/route.dart';
import 'package:emy_world/domain/game_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a fresh state has no progress and starts outside', () {
    const GameState state = GameState.fresh;
    expect(state.hasProgress, isFalse);
    expect(state.isInside, isFalse);
    expect(state.coins, 0);
    expect(state.stopsDone, 0);
  });

  test('json round trip keeps every field', () {
    const GameState original = GameState(
      coins: 25,
      love: 6,
      stopsDone: 2,
      visited: <String>['cinema', 'gem'],
      playerX: 12.5,
      playerZ: -30.25,
      interiorPlaceId: 'gem',
      introSeen: true,
      savedAtMs: 1766000000000,
    );
    final GameState? decoded =
        GameState.fromJson(jsonDecode(jsonEncode(original.toJson())) as Map<String, dynamic>);
    expect(decoded, isNotNull);
    expect(decoded!.coins, 25);
    expect(decoded.love, 6);
    expect(decoded.stopsDone, 2);
    expect(decoded.visited, <String>['cinema', 'gem']);
    expect(decoded.playerX, 12.5);
    expect(decoded.playerZ, -30.25);
    expect(decoded.interiorPlaceId, 'gem');
    expect(decoded.introSeen, isTrue);
    expect(decoded.savedAtMs, 1766000000000);
  });

  test('a save from another schema version is refused', () {
    final Map<String, dynamic> payload = <String, dynamic>{
      'v': 99,
      'coins': 3,
    };
    expect(GameState.fromJson(payload), isNull);
  });

  test('garbage fields fall back instead of throwing', () {
    final GameState? decoded = GameState.fromJson(<String, dynamic>{
      'v': 1,
      'coins': 'lots',
      'visited': <Object>[1, 'cinema'],
    });
    expect(decoded, isNotNull);
    expect(decoded!.coins, 0);
    expect(decoded.visited, <String>['cinema']);
  });

  test('copyWith can clear the interior', () {
    const GameState inside = GameState(interiorPlaceId: 'cinema');
    expect(inside.copyWith(clearInterior: true).interiorPlaceId, isNull);
    expect(inside.copyWith().interiorPlaceId, 'cinema');
  });

  test('affection tiers follow the original labels', () {
    expect(const GameState(love: 0).affectionTier, 'أصحاب');
    expect(const GameState(love: 5).affectionTier, 'قريبين من بعض');
    expect(const GameState(love: 10).affectionTier, 'إيمي بتحبك');
    expect(const GameState(love: 15).affectionTier, 'قلب واحد');
  });

  test('the slice covers the first four tour stops in order', () {
    expect(sliceRoute, <String>['cinema', 'gem', 'pyramids', 'mosque']);
    expect(tourLength, 13);
    expect(stopPlace(0).name, 'سينما ليدو');
    expect(stopPlace(3).name, 'مسجد نوري خطاب');
    expect(remainingSliceStops(1), 3);
    expect(remainingSliceStops(4), 0);
  });
}
