import 'places.dart';

/// The guided tour, in order, exactly as the original build runs it.
const List<String> tourRoute = <String>[
  'cinema',
  'gem',
  'pyramids',
  'mosque',
  'uni',
  'dorm',
  'ashrafco',
  'villa',
  'cafe',
  'park',
  'mall',
  'nile',
  'party',
];

/// How many stops this first playable slice implements.
const int sliceStopCount = 4;

/// The stops this build can actually complete.
List<String> get sliceRoute => tourRoute.take(sliceStopCount).toList(growable: false);

int get tourLength => tourRoute.length;

Place stopPlace(int index) {
  final String id = tourRoute[index.clamp(0, tourRoute.length - 1)];
  return placeById(id)!;
}

/// How many stops the player can still finish in this build.
int remainingSliceStops(int stopsDone) {
  final int left = sliceStopCount - stopsDone;
  return left < 0 ? 0 : left;
}
