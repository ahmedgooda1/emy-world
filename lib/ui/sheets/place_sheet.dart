import 'package:flutter/material.dart';

import '../../core/palette.dart';
import '../../core/strings.dart';
import '../../data/places.dart';

enum PlaceAction { enter, complete }

Future<PlaceAction?> showPlaceSheet(
  BuildContext context, {
  required Place place,
  required bool visited,
  required bool isStop,
}) {
  return showModalBottomSheet<PlaceAction>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x73000000),
    builder: (BuildContext ctx) =>
        _PlaceSheetBody(place: place, visited: visited, isStop: isStop),
  );
}

class _PlaceSheetBody extends StatelessWidget {
  const _PlaceSheetBody({
    required this.place,
    required this.visited,
    required this.isStop,
  });

  final Place place;
  final bool visited;
  final bool isStop;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 22,
        right: 22,
        top: 10,
        bottom: 22 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: const BoxDecoration(
        color: EmyColors.cream,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Center(
            child: Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: const Color(0x33000000),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: Color(0x1FD65C80),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.place_rounded, color: EmyColors.roseDeep),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (isStop)
                      const Text(
                        S.placeSheetStop,
                        style: TextStyle(fontSize: 11, color: EmyColors.roseDeep, fontWeight: FontWeight.w700),
                      ),
                    Text(
                      place.name,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 21,
                        fontWeight: FontWeight.w700,
                        color: EmyColors.inkSoft,
                      ),
                    ),
                  ],
                ),
              ),
              if (visited)
                const Icon(Icons.verified_rounded, color: EmyColors.rose, size: 22),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            place.blurb,
            style: const TextStyle(fontSize: 15, height: 1.5, color: EmyColors.inkSoft),
          ),
          const SizedBox(height: 18),
          if (visited)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0x14D65C80),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text(
                S.placeSheetVisited,
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.w700, color: EmyColors.roseDeep),
              ),
            )
          else if (place.hasInterior)
            FilledButton.icon(
              onPressed: () => Navigator.of(context).pop(PlaceAction.enter),
              icon: const Icon(Icons.door_front_door_outlined, size: 20),
              label: Text(place.enterLabel ?? '${S.placeSheetEnter} ${place.name}'),
            )
          else
            FilledButton.icon(
              onPressed: () => Navigator.of(context).pop(PlaceAction.complete),
              icon: const Icon(Icons.check_rounded, size: 20),
              label: const Text(S.placeSheetDone),
            ),
          const SizedBox(height: 6),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(S.placeSheetClose),
          ),
        ],
      ),
    );
  }
}
