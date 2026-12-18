import 'dart:math' as math;

import 'dart:ui' show Image;

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flame/sprite.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import '../data/places.dart';
import 'actors.dart';
import 'scene.dart';

class GoalInfo {
  const GoalInfo({
    required this.placeId,
    required this.name,
    required this.metres,
    required this.bearing,
  });

  final String placeId;
  final String name;
  final double metres;

  /// Radians clockwise from "straight up" on the map.
  final double bearing;
}

/// The Flame surface: one painted plate, the player, Emy, and the proximity
/// checks that drive the HUD.
class WorldGame extends FlameGame {
  WorldGame({
    required this.move,
    required this.running,
    required this.firstPerson,
    required this.nextStop,
    required this.onGoal,
    required this.onNearPlace,
    required this.onStepInto,
    required this.onZone,
    required this.onPosition,
    required this.startScene,
    required this.startPosition,
  });

  final ValueNotifier<Offset> move;
  final ValueNotifier<bool> running;

  /// True while the player has switched to the first-person camera: the hero
  /// sprite is hidden, the zoom tightens and the camera sits at her eye line.
  final ValueNotifier<bool> firstPerson;
  final Place? Function() nextStop;
  final void Function(GoalInfo? goal) onGoal;
  final void Function(String? placeId) onNearPlace;

  /// Fires once when the player walks right up to a building that has a facade
  /// plate: the camera drops to street level in the facade layer.
  final void Function(String placeId) onStepInto;
  final void Function(SceneZone? zone) onZone;
  final void Function(double x, double z) onPosition;
  final Scene startScene;
  final Offset startPosition;

  late Scene scene;
  Actor? _player;
  Actor? _emy;
  SpriteComponent? _plate;
  SpriteSheet? _playerSheet;
  SpriteSheet? _emySheet;
  Offset _units = Offset.zero;
  Vector2 _pan = Vector2.zero();
  Facing _facing = Facing.down;
  double _goalClock = 0;
  double _posClock = 0;
  String? _nearId;
  String? _zoneId;
  String? _stepId;

  Actor get player => _player!;

  @override
  Color backgroundColor() => const Color(0xFFE9E2D3);

  @override
  Future<void> onLoad() async {
    // Emy is the hero: a 4-direction, 4-stride walk sheet.
    _playerSheet = SpriteSheet(
      image: await images.load('art/emy_walk.png'),
      srcSize: Vector2(224, 288),
    );
    // The friend who tags along: the smaller 3-frame sheet.
    _emySheet = SpriteSheet(
      image: await images.load('art/player.png'),
      srcSize: Vector2(96, 128),
    );
    await loadScene(startScene, spawn: startPosition);
  }

  double _zoomFor(Scene s) {
    final double byHeight =
        size.y / (s.visibleUnits * s.ppu) * (firstPerson.value ? 1.9 : 1.0);
    if (byHeight.isFinite && byHeight > 0) return byHeight;
    return 1.4;
  }

  Future<void> loadScene(Scene next, {Offset? spawn}) async {
    final Offset where = spawn ?? Offset(next.spawnX, next.spawnZ);
    final Image image = await images.load(next.plate);
    scene = next;
    _plate?.removeFromParent();
    _player?.removeFromParent();
    _emy?.removeFromParent();
    _nearId = null;
    _zoneId = null;
    _stepId = null;
    onNearPlace(null);
    onZone(null);

    final SpriteComponent plate = SpriteComponent.fromImage(
      image,
      size: Vector2(next.widthPx, next.heightPx),
      position: Vector2.zero(),
      anchor: Anchor.topLeft,
      priority: -10,
    );
    _plate = plate;
    world.add(plate);

    final double height = next.heroHeight * next.ppu;
    final Actor hero = Actor(
      sheet: _playerSheet!,
      position: next.toPixels(where.dx, where.dy),
      height: height,
      frames: 4,
    );
    _player = hero;
    world.add(hero);

    final Actor companion = Actor(
      sheet: _emySheet!,
      position: next.toPixels(where.dx - 2, where.dy + 2),
      height: height * 0.96,
    );
    _emy = companion;
    world.add(companion);

    _units = where;
    _pan = Vector2.zero();
    camera.viewfinder.zoom = _zoomFor(next);
    _placeCamera();
    onPosition(where.dx, where.dy);
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (_player != null) {
      camera.viewfinder.zoom = _zoomFor(scene);
      _placeCamera();
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    final Actor? hero = _player;
    if (hero == null) return;
    final Offset direction = move.value;
    final double length = direction.distance;
    final double speed = running.value ? 20.0 : 9.0;

    if (length > 0.08) {
      final Offset unit = direction / length;
      final double step = speed * dt;
      final Offset next = scene.clampToFloor(
        Offset(_units.dx + unit.dx * step, _units.dy + unit.dy * step),
      );
      _units = next;
      hero.position = scene.toPixels(next.dx, next.dy);
      // Walking cancels a manual pan: the camera goes back to following her.
      _pan *= (1 - math.min(1.0, dt * 5));
      if (unit.dx.abs() > unit.dy.abs()) {
        _facing = unit.dx > 0 ? Facing.right : Facing.left;
      } else {
        _facing = unit.dy > 0 ? Facing.down : Facing.up;
      }
      hero.animate(dt, true, _facing);
      _followCompanion(dt, speed);
      _applyDepth();
    } else {
      hero.animate(dt, false, _facing);
      final Actor? friend = _emy;
      if (friend != null) friend.animate(dt, false, Facing.down);
    }

    _applyDepth();
    _placeCamera();
    _pollGoal(dt);
    _pollProximity();
    _pollPosition(dt);
  }

  /// Depth scale: both characters shrink as they walk away from the viewer.
  void _applyDepth() {
    final Actor? hero = _player;
    final Actor? friend = _emy;
    if (hero != null) {
      final double h = scene.heroHeight * scene.ppu * scene.scaleAt(_units.dy);
      if ((hero.size.y - h).abs() > 0.5) hero.size = Vector2(h * 0.75, h);
    }
    if (friend != null) {
      final double h = scene.heroHeight *
          scene.ppu *
          scene.scaleAt(_units.dy + 5) *
          0.96;
      if ((friend.size.y - h).abs() > 0.5) friend.size = Vector2(h * 0.75, h);
    }
  }

  /// Drag the screen to look around. The offset is dropped as soon as she walks.
  void panBy(Offset screenDelta) {
    final double zoom = camera.viewfinder.zoom;
    if (!zoom.isFinite || zoom <= 0) return;
    _pan += Vector2(screenDelta.dx, screenDelta.dy) / zoom;
  }

  /// Keeps the camera inside the painted plate, so no scene ever shows an
  /// empty band past the edge of its art. On a plate bigger than the view it
  /// pans with the hero; on a smaller one it centres.
  void _placeCamera() {
    final Actor? hero = _player;
    if (hero == null) return;
    hero.shown = !firstPerson.value;
    final double w = scene.widthPx;
    final double h = scene.heightPx;
    if (w <= 0 || h <= 0) return;
    // Never leave a cream band past the edge of the art: the plate has to
    // cover the viewport, then first person pushes in a little further.
    final double fill = math.max(size.x / w, size.y / h);
    double zoom = math.max(_zoomFor(scene), fill) * scene.zoomBias;
    if (firstPerson.value) zoom *= 1.25;
    if (!zoom.isFinite || zoom <= 0) return;
    final double halfW = size.x / zoom / 2;
    final double halfH = size.y / zoom / 2;
    double cx = hero.position.x;
    double cy = hero.position.y;
    if (firstPerson.value) {
      // Sit the view at her eye line and a little ahead, so the plate reads
      // like standing there rather than looking down at her.
      cy -= scene.heroHeight * scene.ppu * 0.55;
      switch (_facing) {
        case Facing.up:
          cy -= scene.heroHeight * scene.ppu * 0.4;
          break;
        case Facing.down:
          cy += scene.heroHeight * scene.ppu * 0.4;
          break;
        case Facing.left:
          cx -= scene.heroHeight * scene.ppu * 0.4;
          break;
        case Facing.right:
          cx += scene.heroHeight * scene.ppu * 0.4;
          break;
      }
    }
    cx += _pan.x;
    cy += _pan.y;
    cx = (w > halfW * 2) ? cx.clamp(halfW, w - halfW) : w / 2;
    cy = (h > halfH * 2) ? cy.clamp(halfH, h - halfH) : h / 2;
    camera.viewfinder.zoom = zoom;
    camera.viewfinder.position = Vector2(cx, cy);
  }

  void _followCompanion(double dt, double speed) {
    final Actor? friend = _emy;
    final Actor? hero = _player;
    if (friend == null || hero == null) return;
    final Vector2 target = hero.position + Vector2(-11, 5);
    final Vector2 delta = target - friend.position;
    if (delta.length < 5) return;
    final Vector2 step =
        delta.normalized() * math.min(delta.length, speed * 1.2 * scene.ppu * dt);
    friend.position += step;
  }

  void _pollGoal(double dt) {
    _goalClock += dt;
    if (_goalClock < 0.12) return;
    _goalClock = 0;
    if (scene.id != cairoScene.id) {
      onGoal(null);
      return;
    }
    final Place? stop = nextStop();
    if (stop == null) {
      onGoal(null);
      return;
    }
    final double dx = stop.x - _units.dx;
    final double dz = stop.z - _units.dy;
    onGoal(
      GoalInfo(
        placeId: stop.id,
        name: stop.name,
        metres: math.sqrt(dx * dx + dz * dz),
        bearing: math.atan2(dx, -dz),
      ),
    );
  }

  void _pollProximity() {
    if (scene.id == cairoScene.id) {
      String? found;
      double best = double.infinity;
      for (final Place place in places) {
        final double dx = place.x - _units.dx;
        final double dz = place.z - _units.dy;
        final double distance = math.sqrt(dx * dx + dz * dz);
        if (distance < place.radius * 0.9 && distance < best) {
          best = distance;
          found = place.id;
        }
      }
      if (found != _nearId) {
        _nearId = found;
        _stepId = null;
        onNearPlace(found);
      }
      if (found != null) {
        final Place? place = placeById(found);
        if (place != null &&
            place.hasFacade &&
            best < place.radius * 0.5 &&
            _stepId != place.id) {
          _stepId = place.id;
          onStepInto(place.id);
        }
      }
      return;
    }
    SceneZone? found;
    for (final SceneZone zone in scene.zones) {
      final double dx = zone.x - _units.dx;
      final double dz = zone.z - _units.dy;
      if (math.sqrt(dx * dx + dz * dz) < zone.radius) {
        found = zone;
        break;
      }
    }
    if (found?.id != _zoneId) {
      _zoneId = found?.id;
      onZone(found);
    }
  }

  void _pollPosition(double dt) {
    _posClock += dt;
    if (_posClock < 0.5) return;
    _posClock = 0;
    onPosition(_units.dx, _units.dy);
  }
}
