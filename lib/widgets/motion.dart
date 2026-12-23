// note: small motion helpers. No packages; they skip animation when the
// system asks for reduced motion.
import 'package:flutter/material.dart';
import '../theme/ember.dart';
import '../theme/ember_motion.dart';

/// Fades and slides a child up slightly on first build. Use [index] to stagger.
class FadeSlideIn extends StatelessWidget {
  final Widget child;
  final int index;
  const FadeSlideIn({super.key, required this.child, this.index = 0});

  @override
  Widget build(BuildContext context) {
    if (index >= 10 || MediaQuery.of(context).disableAnimations) {
      return child;
    }
    final delay = (index.clamp(0, 8)) * 40;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: EmberMotion.base + Duration(milliseconds: delay),
      curve: EmberMotion.standard,
      builder: (_, t, c) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, (1 - t) * 14), child: c),
      ),
      child: child,
    );
  }
}

/// Counts a number up to [value] when it first shows and when it changes.
/// A figure that counts to its new value when that value changes.
///
/// It never counts up from zero on mount: a figure that reads 875 when the
/// balance is 1,000 is a wrong number on screen, however brief. On the first
/// build it shows the value; after that it animates from the value it had.
class CountUpText extends StatefulWidget {
  final double value;
  final String Function(double) format;
  final TextStyle? style;
  const CountUpText(
      {super.key, required this.value, required this.format, this.style});

  @override
  State<CountUpText> createState() => _CountUpTextState();
}

class _CountUpTextState extends State<CountUpText> {
  /// The counted figure keeps the amount treatment: the integer at the style's
  /// size, the decimals smaller beside it.
  Widget _figure(String text) {
    final style = widget.style;
    return EmberMoney(
      text,
      size: style?.fontSize ?? 34,
      color: style?.color ?? Ember.text,
      weight: style?.fontWeight ?? FontWeight.w800,
      // The counted figure is a headline by construction: it is the big
      // number a card or a dashboard puts first.
      variant: EmberMoneyVariant.hero,
    );
  }

  /// The value the current animation starts from, or null when nothing is
  /// animating.
  double? _from;

  @override
  void didUpdateWidget(CountUpText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) _from = oldWidget.value;
  }

  @override
  Widget build(BuildContext context) {
    final from = _from;
    if (from == null || MediaQuery.of(context).disableAnimations) {
      return _figure(widget.format(widget.value));
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: from, end: widget.value),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      onEnd: () {
        if (mounted) setState(() => _from = null);
      },
      builder: (_, v, __) => _figure(widget.format(v)),
    );
  }
}

/// The app's one press response: while a finger is on a surface it comes
/// forward very slightly and picks up a soft shadow, then settles back when the
/// finger lifts. Nothing greys out.
///
/// It watches the pointer through a [Listener], which never competes in the
/// gesture arena, so it can wrap a row, a card, a chip or a list tile whose own
/// widget already handles the tap. That is why there is only one of these in
/// the app: every tappable surface uses it, and the numbers live here.
class PressLift extends StatefulWidget {
  const PressLift({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
    this.scale = 1.012,
    this.shadowBlur = 14,
    this.enabled = true,
    this.listenOnly = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final BorderRadius borderRadius;

  /// How far forward the surface comes. Kept tiny: a little over one percent.
  final double scale;

  /// Softness of the shadow the press throws; larger surfaces pass more.
  final double shadowBlur;

  final bool enabled;

  /// Watch the press without handling the tap. True for a surface whose own
  /// widget already does, which is nearly all of them.
  final bool listenOnly;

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
    final handlesTap = widget.onTap != null || widget.onLongPress != null;
    final active = widget.enabled && (handlesTap || widget.listenOnly);
    final lifted =
        _down && active && !MediaQuery.of(context).disableAnimations;

    Widget surface = AnimatedScale(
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
    );

    if (handlesTap && widget.enabled) {
      surface = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onLongPress: widget.onLongPress,
        child: surface,
      );
    }

    return Listener(
      onPointerDown: active ? (_) => _set(true) : null,
      onPointerUp: active ? (_) => _set(false) : null,
      onPointerCancel: active ? (_) => _set(false) : null,
      child: surface,
    );
  }
}

/// Shared bottom-sheet motion: a softer rise and a quicker dismiss.
/// The sheet's pace, owned by the motion system rather than here.
final AnimationStyle kSheetMotion = EmberMotion.sheet;

/// Eases the first few children of a screen's list in, one after another.
List<Widget> staggerChildren(List<Widget> items) => [
      for (var i = 0; i < items.length; i++)
        i < 8 ? FadeSlideIn(index: i, child: items[i]) : items[i],
    ];
