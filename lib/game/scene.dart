import 'dart:ui' show Offset;

import 'package:flame/components.dart';

import '../data/places.dart';

/// A touch target inside a scene: the door back outside, or the thing that
/// finishes the visit.
class SceneZone {
  const SceneZone({
    required this.id,
    required this.label,
    required this.x,
    required this.z,
    required this.radius,
    this.isDoor = false,
  });

  final String id;
  final String label;
  final double x;
  final double z;
  final double radius;
  final bool isDoor;
}

/// One walkable plate: an image plus the unit-space rectangle it covers.
class Scene {
  const Scene({
    required this.id,
    required this.plate,
    required this.ppu,
    required this.minX,
    required this.maxX,
    required this.minZ,
    required this.maxZ,
    required this.spawnX,
    required this.spawnZ,
    required this.visibleUnits,
    required this.heroHeight,
    this.zones = const <SceneZone>[],
    this.floorNearZ,
    this.floorFarZ,
    this.floorNearHalf,
    this.floorFarHalf,
    this.floorCenterX,
    this.zoomBias = 1.0,
  });

  final String id;
  final String plate;

  /// Pixels per world unit in the plate.
  final double ppu;
  final double minX;
  final double maxX;
  final double minZ;
  final double maxZ;
  final double spawnX;
  final double spawnZ;

  /// World units of scene height the camera shows. Sets the zoom.
  final double visibleUnits;

  /// The hero's height in this scene's units. The map is metric (a person is
  /// 1.8 units beside 18-unit blocks); interiors use a backdrop where the whole
  /// room is 200 units tall, so the hero scales with the room instead.
  final double heroHeight;
  final List<SceneZone> zones;

  /// Walkable floor. Null means the whole plate rectangle is walkable (the map
  /// and the street facades). Interiors give a trapezoid: wide at the near
  /// edge, narrow at the back wall, so she can never walk up a wall.
  final double? floorNearZ;
  final double? floorFarZ;
  final double? floorNearHalf;
  final double? floorFarHalf;
  final double? floorCenterX;

  /// Extra zoom on top of the fit zoom. Interiors use it so the room is a
  /// little larger than the screen and can be dragged around.
  final double zoomBias;

  double get floorNear => floorNearZ ?? maxZ - 4;
  double get floorFar => floorFarZ ?? minZ + 4;
  double get floorNearHalfW => floorNearHalf ?? (maxX - minX) / 2 - 4;
  double get floorFarHalfW => floorFarHalf ?? (maxX - minX) / 2 - 4;
  double get floorCenter => floorCenterX ?? (minX + maxX) / 2;

  /// 0 at the back of the floor, 1 at the front edge.
  double depthT(double z) {
    final double span = floorNear - floorFar;
    if (span <= 0) return 1;
    return ((z - floorFar) / span).clamp(0.0, 1.0);
  }

  /// Puts a position back onto the walkable floor.
  Offset clampToFloor(Offset p) {
    final double z = p.dy.clamp(floorFar, floorNear);
    final double t = depthT(z);
    final double half = floorFarHalfW + (floorNearHalfW - floorFarHalfW) * t;
    return Offset(p.dx.clamp(floorCenter - half, floorCenter + half), z);
  }

  /// Perspective cue: she reads smaller the further into the room she walks.
  double scaleAt(double z) => 0.62 + 0.38 * depthT(z);

  double get widthPx => (maxX - minX) * ppu;
  double get heightPx => (maxZ - minZ) * ppu;

  Vector2 toPixels(double x, double z) =>
      Vector2((x - minX) * ppu, (z - minZ) * ppu);

  Offset toUnits(Vector2 pixels) =>
      Offset(pixels.x / ppu + minX, pixels.y / ppu + minZ);
}

const Scene cairoScene = Scene(
  id: 'cairo',
  plate: 'art/map_cairo.webp',
  ppu: 6,
  minX: -160,
  maxX: 276,
  minZ: -175,
  maxZ: 151,
  spawnX: -58,
  spawnZ: 86,
  visibleUnits: 72,
  heroHeight: 2.4,
);

/// The street-level facade view: the building head-on, the pavement in front of
/// it, and Emy standing there at a person's height. The middle layer between
/// the map and the interior.
Scene facadeScene(Place place) {
  return Scene(
    id: 'facade:${place.id}',
    plate: place.facadePlate!,
    ppu: 6,
    minX: -80,
    maxX: 80,
    minZ: -100,
    maxZ: 100,
    spawnX: 0,
    spawnZ: 78,
    visibleUnits: 170,
    heroHeight: 34,
    zones: <SceneZone>[
      SceneZone(
        id: 'enter',
        label: place.enterLabel ?? 'ادخل',
        x: 0,
        z: 54,
        radius: 18,
      ),
      const SceneZone(
        id: 'back',
        label: 'ارجع للخريطة',
        x: 0,
        z: 96,
        radius: 9,
        isDoor: true,
      ),
    ],
  );
}

/// Interiors share one room geometry; only the plate, the hotspot and its label
/// change per place.
Scene interiorScene(Place place) {
  return Scene(
    id: 'interior:${place.id}',
    plate: place.interiorPlate!,
    ppu: 6,
    minX: -80,
    maxX: 80,
    minZ: -100,
    maxZ: 100,
    spawnX: 0,
    spawnZ: 62,
    visibleUnits: 200,
    heroHeight: 30,
    floorNearZ: 88,
    floorFarZ: -58,
    floorNearHalf: 58,
    floorFarHalf: 22,
    floorCenterX: 0,
    zoomBias: 1.25,
    zones: <SceneZone>[
      SceneZone(
        id: 'hotspot',
        label: place.hotspotLabel ?? place.name,
        x: 0,
        z: -52,
        radius: 13,
      ),
      const SceneZone(
        id: 'door',
        label: 'اخرج برة',
        x: 0,
        z: 92,
        radius: 8,
        isDoor: true,
      ),
    ],
  );
}
