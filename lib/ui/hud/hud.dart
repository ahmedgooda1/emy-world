import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../core/palette.dart';
import '../../core/strings.dart';
import '../../data/route.dart';
import '../../game/world_game.dart';

/// The dark glass chip the original build uses for every HUD element.
class GlassBox extends StatelessWidget {
  const GlassBox({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: padding ?? const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: EmyColors.glass,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0x28FFFFFF)),
          ),
          child: child,
        ),
      ),
    );
  }
}

class GoalChip extends StatelessWidget {
  const GoalChip({super.key, required this.goal, required this.stopsDone});

  final GoalInfo? goal;
  final int stopsDone;

  @override
  Widget build(BuildContext context) {
    final GoalInfo? target = goal;
    final bool done = target == null;
    return GlassBox(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AnimatedRotation(
            turns: done ? 0 : target.bearing / (2 * math.pi),
            duration: const Duration(milliseconds: 140),
            child: Icon(
              done ? Icons.check_circle_rounded : Icons.navigation_rounded,
              color: EmyColors.gold,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                done ? S.routeDone : target.name,
                style: const TextStyle(
                  color: Color(0xFFFFF8E8),
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                done ? '$stopsDone/$sliceStopCount ✔' : '${target.metres.round()} ${S.metres}',
                style: const TextStyle(color: Color(0xB3FFF8E8), fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class Counters extends StatelessWidget {
  const Counters({super.key, required this.coins, required this.love, required this.tier});

  final int coins;
  final int love;
  final String tier;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        GlassBox(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Text('🪙', style: TextStyle(fontSize: 14)),
              const SizedBox(width: 6),
              Text(
                '$coins',
                style: const TextStyle(
                  color: EmyColors.gold,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              const SizedBox(width: 10),
              const Text('❤️', style: TextStyle(fontSize: 12)),
              const SizedBox(width: 4),
              Text(
                '$love',
                style: const TextStyle(
                  color: Color(0xFFFFC9D8),
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 4),
          child: Text(
            tier,
            style: const TextStyle(
              color: Color(0xCCFFF8E8),
              fontSize: 11,
              shadows: <Shadow>[Shadow(blurRadius: 6, color: Color(0x66000000))],
            ),
          ),
        ),
      ],
    );
  }
}

class SaveChip extends StatelessWidget {
  const SaveChip({super.key, required this.justSaved});

  final bool justSaved;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: 1,
      duration: const Duration(milliseconds: 200),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: justSaved ? const Color(0xE6FFFFFF) : const Color(0x33FFFFFF),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              justSaved ? Icons.check_rounded : Icons.cloud_upload_outlined,
              size: 13,
              color: justSaved ? EmyColors.roseDeep : Colors.white,
            ),
            const SizedBox(width: 4),
            Text(
              justSaved ? S.saved : S.saveOn,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: justSaved ? EmyColors.inkSoft : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PlacePill extends StatelessWidget {
  const PlacePill({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
          decoration: BoxDecoration(
            color: EmyColors.cream,
            borderRadius: BorderRadius.circular(999),
            boxShadow: const <BoxShadow>[
              BoxShadow(color: Color(0x381E180E), blurRadius: 20, offset: Offset(0, 8)),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(Icons.place_rounded, size: 18, color: EmyColors.roseDeep),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: EmyColors.inkSoft,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HoldButton extends StatelessWidget {
  const HoldButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onHold,
    this.active = false,
  });

  final IconData icon;
  final String label;
  final ValueChanged<bool> onHold;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => onHold(true),
      onTapUp: (_) => onHold(false),
      onTapCancel: () => onHold(false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        width: 74,
        height: 74,
        decoration: BoxDecoration(
          color: active ? EmyColors.rose : EmyColors.glass,
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0x40FFFFFF), width: 2),
          boxShadow: const <BoxShadow>[
            BoxShadow(color: Color(0x33000000), blurRadius: 16, offset: Offset(0, 6)),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(icon, color: Colors.white, size: 22),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}
