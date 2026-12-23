// note: The app's one press response. A tappable surface does not flash a
// grey overlay; while a finger is on it, it comes forward very slightly and
// picks up a soft shadow, then settles back when the finger lifts. Every
// tappable row, card, chip and list item uses this widget, so the response is
// the same wherever it appears and there is only one place to tune it.
import 'package:flutter/material.dart';

import '../theme/ember.dart';

/// Wraps [child] so a press moves it forward instead of tinting it.
///
/// The movement is deliberately small: [scale] is 1.012, a little over one
/// percent, which reads as the surface lifting toward the finger without
/// shifting the text enough to look like a layout jump. The shadow appears
/// with it, because a card that grows on black with no shadow reads as a
/// glitch rather than as depth.
class PressLift extends StatefulWidget {
  const PressLift({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    this.scale = 1.012,
    this.shadowBlur = 18,
    this.enabled = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final BorderRadius borderRadius;

  /// How far forward the surface comes on press. Kept tiny on purpose.
  final double scale;

  /// Softness of the shadow the press throws. Larger surfaces pass more.
  final double shadowBlur;

  final bool enabled;

  @override
  State<PressLift> createState() => _PressLiftState();
}

class _PressLiftState extends State<PressLift> {
  bool _down = false;

  void _set(bool value) {
    if (!mounted || _down == value) return;
    setState(() => _down = value);
  }

  @override
  Widget build(BuildContext context) {
    final active =
        widget.enabled && (widget.onTap != null || widget.onLongPress != null);
    final lifted = _down && active;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: active ? (_) => _set(true) : null,
      onTapUp: active ? (_) => _set(false) : null,
      onTapCancel: active ? () => _set(false) : null,
      onTap: active ? widget.onTap : null,
      onLongPress: active ? widget.onLongPress : null,
      child: AnimatedScale(
        scale: lifted ? widget.scale : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 170),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            borderRadius: widget.borderRadius,
            boxShadow: lifted
                ? [
                    BoxShadow(
                      color: Ember.bg.withValues(alpha: 0.55),
                      blurRadius: widget.shadowBlur,
                      spreadRadius: 1,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : const [],
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
