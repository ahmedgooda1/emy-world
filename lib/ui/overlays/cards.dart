import 'package:flutter/material.dart';

import '../../core/palette.dart';
import '../../core/strings.dart';

Future<void> showIntroCard(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext ctx) => _CardShell(
      title: S.introTitle,
      actionLabel: S.introStart,
      onAction: () => Navigator.of(ctx).pop(),
      children: const <Widget>[
        _Line(text: S.introBody),
        _Line(text: S.introGoal),
        _Line(text: S.introSave),
      ],
    ),
  );
}

Future<void> showCompletionCard(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (BuildContext ctx) => _CardShell(
      title: S.completionTitle,
      actionLabel: S.completionClose,
      onAction: () => Navigator.of(ctx).pop(),
      children: const <Widget>[_Line(text: S.completionBody)],
    ),
  );
}

class _Line extends StatelessWidget {
  const _Line({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Padding(
            padding: EdgeInsets.only(top: 7, left: 8),
            child: Icon(Icons.circle, size: 7, color: EmyColors.rose),
          ),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 15, height: 1.55, color: EmyColors.inkSoft),
            ),
          ),
        ],
      ),
    );
  }
}

class _CardShell extends StatelessWidget {
  const _CardShell({
    required this.title,
    required this.children,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final List<Widget> children;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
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
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: EmyColors.inkSoft,
              ),
            ),
            const SizedBox(height: 16),
            ...children,
            const SizedBox(height: 8),
            FilledButton(onPressed: onAction, child: Text(actionLabel)),
          ],
        ),
      ),
    );
  }
}
