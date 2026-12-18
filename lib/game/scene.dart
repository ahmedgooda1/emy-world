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
    this.zones = const <SceneZone>[],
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
  final List<SceneZone> zones;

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
);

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
