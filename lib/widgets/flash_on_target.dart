// A soft glow that says "I am here" on the item an activity row names.
//
// The request travels in AppProvider as a one-shot (kind, id, nonce), so it
// works whether the item lives on a tab or on a pushed screen: the screen that
// draws the item wraps it in this widget and the widget plays once per nonce.
// The nonce is what makes a second tap on the same row flash again, and what
// stops a rebuild from replaying a flash that already finished.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../theme/ember.dart';

class FlashOnTarget extends StatefulWidget {
  const FlashOnTarget({
    super.key,
    required this.kind,
    this.id,
    required this.child,
    this.radius = 16,
    this.autoScroll = true,
  });

  /// The kind of record this row or card draws, matched against the request.
  final String kind;

  /// The record's id, or null when the whole screen is the target.
  final String? id;

  final Widget child;
  final double radius;

  /// Bring the item into view before lighting it, so a row further down the
  /// list is seen rather than lit off screen.
  final bool autoScroll;

  /// How long the whole flash lasts, rise to gone.
  static const Duration length = Duration(milliseconds: 1600);

  @override
  State<FlashOnTarget> createState() => _FlashOnTargetState();
}

class _FlashOnTargetState extends State<FlashOnTarget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: FlashOnTarget.length);
  AppProvider? _app;
  int? _playingNonce;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final app = context.read<AppProvider>();
    if (app != _app) {
      _app?.highlightNotifier.removeListener(_onRequest);
      _app = app;
      app.highlightNotifier.addListener(_onRequest);
      _onRequest();
    }
  }

  @override
  void dispose() {
    _app?.highlightNotifier.removeListener(_onRequest);
    _c.dispose();
    super.dispose();
  }

  void _onRequest() {
    final req = _app?.highlight;
    if (req == null || !mounted) return;
    if (req.nonce == _playingNonce) return;
    if (req.kind != widget.kind) return;
    if (req.id != null && req.id != widget.id) return;
    _playingNonce = req.nonce;
    if (widget.autoScroll) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final box = context.findRenderObject();
        if (box == null || !box.attached) return;
        Scrollable.ensureVisible(context,
            alignment: 0.35, duration: const Duration(milliseconds: 260));
      });
    }
    _c.forward(from: 0).whenComplete(() {
      if (mounted) _app?.clearHighlight(req.nonce);
    });
  }

  /// Rise quickly, hold while it can be seen, then fade out. The hold is what
  /// makes the flash a picture rather than a blink.
  double _strength(double t) {
    if (t < 0.14) return t / 0.14;
    if (t < 0.42) return 1;
    if (t < 1) return 1 - ((t - 0.42) / 0.58);
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        final s = _strength(_c.value);
        if (s <= 0.001) return child!;
        return Stack(clipBehavior: Clip.none, children: [
          // The halo sits behind the card, so its blur is seen around the
          // edges and never washes the figure the card is there to show.
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(widget.radius),
                  boxShadow: [
                    BoxShadow(
                      color: Ember.glow.withValues(alpha: 0.32 * s),
                      blurRadius: 22 * s,
                      spreadRadius: 0,
                    ),
                  ],
                ),
              ),
            ),
          ),
          child!,
          // The edge on top, so the item reads as outlined rather than filled.
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(widget.radius),
                  border: Border.all(
                      color: Ember.accentSoft.withValues(alpha: 0.8 * s),
                      width: 1.6),
                ),
              ),
            ),
          ),
        ]);
      },
    );
  }
}
