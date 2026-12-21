// note: small motion helpers. No packages; they skip animation when the
// system asks for reduced motion.
import 'package:flutter/material.dart';
import '../theme/ember.dart';

/// Fades and slides a child up slightly on first build. Use [index] to stagger.
class FadeSlideIn extends StatelessWidget {
  final Widget child;
  final int index;
  const FadeSlideIn({super.key, required this.child, this.index = 0});

  @override
  Widget build(BuildContext context) {
    final pressable = PressScale(scale: 0.985, child: child);
    if (index >= 10 || MediaQuery.of(context).disableAnimations) {
      return pressable;
    }
    final delay = (index.clamp(0, 8)) * 40;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 260 + delay),
      curve: Curves.easeOutCubic,
      builder: (_, t, c) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, (1 - t) * 14), child: c),
      ),
      child: pressable,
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

/// Scales its child slightly while pressed, then springs back.
class PressScale extends StatefulWidget {
  final Widget child;
  final double scale;
  const PressScale({super.key, required this.child, this.scale = 0.97});

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) return widget.child;
    return Listener(
      onPointerDown: (_) => setState(() => _down = true),
      onPointerUp: (_) => setState(() => _down = false),
      onPointerCancel: (_) => setState(() => _down = false),
      child: AnimatedScale(
        scale: _down ? widget.scale : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Shared bottom-sheet motion: a softer rise and a quicker dismiss.
final AnimationStyle kSheetMotion = AnimationStyle(
  duration: const Duration(milliseconds: 380),
  curve: Curves.easeOutCubic,
  reverseDuration: const Duration(milliseconds: 220),
  reverseCurve: Curves.easeInCubic,
);

/// Eases the first few children of a screen's list in, one after another.
List<Widget> staggerChildren(List<Widget> items) => [
      for (var i = 0; i < items.length; i++)
        i < 8 ? FadeSlideIn(index: i, child: items[i]) : items[i],
    ];
