import 'package:flutter/material.dart';

import '../../core/palette.dart';
import '../../core/strings.dart';
import '../../domain/game_state.dart';

/// Returns true to continue the saved run, false to start over, null to dismiss.
Future<bool?> showResumeSheet(
  BuildContext context, {
  required GameState state,
  String? lastStopName,
}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext ctx) {
      return Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 26),
        child: Container(
          padding: const EdgeInsets.fromLTRB(24, 26, 24, 18),
          decoration: BoxDecoration(
            color: EmyColors.cream,
            borderRadius: BorderRadius.circular(26),
            boxShadow: const <BoxShadow>[
              BoxShadow(color: Color(0x33000000), blurRadius: 30, offset: Offset(0, 12)),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Text(
                S.resumeTitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: EmyColors.inkSoft,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0x12000000),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: <Widget>[
                    Text(
                      lastStopName == null ? S.resumeNone : '${S.resumeLastStop}: $lastStopName',
                      style: const TextStyle(fontSize: 14, color: EmyColors.inkSoft),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '🪙 ${state.coins} · ❤️ ${state.love} · ${state.stopsDone}/4',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: EmyColors.roseDeep,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text(S.resumeContinue),
              ),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text(S.resumeRestart),
              ),
            ],
          ),
        ),
      );
    },
  );
}
