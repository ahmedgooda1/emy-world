import 'dart:ui' show Canvas;

import 'package:flame/components.dart';
import 'package:flame/sprite.dart';

import 'world_game.dart';

enum Facing { down, left, right, up }

/// A walking character drawn from a 3-column, 4-row sprite sheet
/// (down, left, right, up).
class Actor extends SpriteComponent with HasGameReference<WorldGame> {
  Actor({
    required this.sheet,
    required Vector2 position,
    required double height,
  })  : super(
          position: position,
          size: Vector2(height * 0.75, height),
          anchor: Anchor.bottomCenter,
        ) {
    facing = Facing.down;
    _apply();
  }

  final SpriteSheet sheet;
  Facing facing = Facing.down;

  /// False while the first-person camera is on: the actor still walks, it just
  /// is not drawn.
  bool shown = true;
  double _clock = 0;
  int _frame = 0;

  void animate(double dt, bool moving, Facing next) {
    facing = next;
    if (moving) {
      _clock += dt;
      final int frame = (_clock * 7).floor() % 3;
      if (frame != _frame) {
        _frame = frame;
        _apply();
      }
    } else if (_frame != 0) {
      _frame = 0;
      _apply();
    }
  }

  @override
  void render(Canvas canvas) {
    if (!shown) return;
    super.render(canvas);
  }

  void _apply() {
    sprite = sheet.getSprite(facing.index, _frame);
  }
}
