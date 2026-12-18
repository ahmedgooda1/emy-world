import 'package:flutter/material.dart';

/// A fixed joystick: drag anywhere inside the ring to walk.
class Joystick extends StatefulWidget {
  const Joystick({super.key, required this.onChanged, this.diameter = 124});

  final ValueChanged<Offset> onChanged;
  final double diameter;

  @override
  State<Joystick> createState() => _JoystickState();
}

class _JoystickState extends State<Joystick> {
  Offset _knob = Offset.zero;

  void _update(Offset local) {
    final double radius = widget.diameter / 2;
    final double travel = radius - 26;
    Offset delta = local - Offset(radius, radius);
    final double length = delta.distance;
    if (length > travel) {
      delta = delta / length * travel;
    }
    setState(() => _knob = delta);
    widget.onChanged(Offset(delta.dx / travel, delta.dy / travel));
  }

  void _release() {
    setState(() => _knob = Offset.zero);
    widget.onChanged(Offset.zero);
  }

  @override
  Widget build(BuildContext context) {
    final double size = widget.diameter;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanStart: (DragStartDetails d) => _update(d.localPosition),
      onPanUpdate: (DragUpdateDetails d) => _update(d.localPosition),
      onPanEnd: (_) => _release(),
      onPanCancel: _release,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0x5710141C),
          border: Border.all(color: const Color(0x59FFFFFF), width: 2),
        ),
        child: Center(
          child: Transform.translate(
            offset: _knob,
            child: Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: Alignment(-0.3, -0.4),
                  colors: <Color>[Color(0xFFFFF8E6), Color(0xFFE6D6B4)],
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(color: Color(0x4D000000), blurRadius: 12, offset: Offset(0, 4)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
