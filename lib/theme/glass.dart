// lib/theme/glass.dart
//
// How a pop-up sits on the screen behind it, in one place.
//
// A pop-up used to be a flat block that appeared over a dimmed page: the page
// went dark, the block stayed the same colour, and the two read as two layers
// stacked rather than one surface lifted out of the screen. This file makes
// the page behind the pop-up blur, lets the pop-up's own surface take colour
// from what is behind it, and keeps one corner radius for every sheet and
// every dialog.
//
// Everything here is driven by [sheetSkin]: one value that names the blur, the
// dim, the radius and how much of the surface is allowed to be see-through.
// The three drafts below are the directions to choose between; the app uses
// whichever one is assigned to [sheetSkin].
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'theme_tints.dart';

import 'ember.dart';

/// One pop-up treatment: how hard the page blurs, how far it dims, how round
/// the corners are, and how much of the sheet is see-through.
class SheetSkin {
  final String name;

  /// Blur applied to everything behind an open pop-up, in logical pixels.
  final double blur;

  /// How far the page behind is dimmed, 0-1. The blur does the separating; the
  /// dim only keeps the words behind from competing with the pop-up.
  final double dim;

  /// Corner radius, shared by sheets and dialogs and matched to the cards the
  /// app draws (20-22).
  final double radius;

  /// How opaque the pop-up's own surface is. Below 1 the colour behind shows
  /// through, which is what makes the two blend.
  final double fill;

  /// A warm hairline along the top edge. Off means the edge is only the fill's
  /// own edge, so there is no drawn line between the pop-up and the page.
  final bool hairline;

  /// A little of the ember accent pulled into the surface itself, so the
  /// pop-up carries the page's warmth rather than a neutral grey.
  final double tint;

  /// A dark wash painted between the blur and the fill, inside the pop-up's own
  /// corners. The fill alone cannot be both see-through and dark: at 0.72 over
  /// a bright page the surface takes the page's own grey, which is the sheet
  /// Mohamed rejected. The wash darkens what the fill samples without touching
  /// the page above the pop-up, so the surface stays near-black while a card
  /// behind it still lifts it a little.
  final double scrim;

  const SheetSkin({
    required this.name,
    required this.blur,
    required this.dim,
    required this.radius,
    required this.fill,
    this.hairline = true,
    this.tint = 0,
    this.scrim = 0,
  });

  /// A: the card the app already draws, frosted. Corners match the 22 the
  /// ledger cards use, the blur is strong enough to read as glass, and the
  /// surface stays close to opaque so the words keep their contrast.
  static const SheetSkin frosted = SheetSkin(
    name: 'A · frosted card',
    blur: 18,
    dim: 0.34,
    radius: 22,
    fill: 0.94,
    hairline: true,
    tint: 0.03,
  );

  /// B: deeper glass. A heavier blur and a thinner surface, so the colours of
  /// the screen behind read through the sheet; the corners open up to 30 so
  /// the sheet reads as a softer object than the cards on the page. The dark
  /// wash under the fill is what keeps it black over a bright page: without it
  /// a 0.72 surface takes the page's grey and reads as a grey slab.
  static const SheetSkin glass = SheetSkin(
    name: 'B · deep glass',
    blur: 24,
    dim: 0.55,
    radius: 30,
    fill: 0.72,
    hairline: false,
    tint: 0.07,
    scrim: 0.66,
  );

  /// C: edge bleed. A light blur and a nearly opaque surface, with no drawn
  /// line at all: the sheet fades into the page through a gradient along its
  /// top edge instead of meeting it at a border.
  static const SheetSkin edge = SheetSkin(
    name: 'C · edge bleed',
    blur: 12,
    dim: 0.40,
    radius: 20,
    fill: 0.94,
    hairline: false,
    tint: 0,
  );
}

/// The treatment the app is drawing with. The three drafts are rendered by
/// assigning this before a frame is drawn; the app ships with one of them.
///
/// Mohamed picked the deeper draft at 0.72, with one condition: the sheet still
/// has to read dark. That is what the dark wash under its fill is for. See
/// docs/DECISIONS.md D-004.
SheetSkin sheetSkin = SheetSkin.glass;

/// The pop-up's surface colour: the ground it would have had, tinted with the
/// page's warmth and opened up by [SheetSkin.fill] so what is behind it shows
/// through.
Color glassFill(Color base) {
  final tinted = sheetSkin.tint <= 0
      ? base
      : Color.alphaBlend(
          Ember.accent.withValues(alpha: sheetSkin.tint), base);
  return ThemeTints.apply(
      tinted.withValues(alpha: sheetSkin.fill), TintTarget.sheet);
}

/// The same surface as [glassFill] with the skin's dark wash folded into it.
///
/// A pop-up built from a [glassDecoration] is one painted box, so it cannot
/// stack a wash under a fill the way [GlassPane] does. Folding the two into one
/// colour gives the same pixels: the wash takes the page down before the fill
/// samples it, so the result is a fill of [SheetSkin.fill] over a page reduced
/// to `(1 - scrim)` of itself, which is one colour at one alpha.
Color glassFillWashed(Color base) {
  final f = sheetSkin.fill;
  final s = sheetSkin.scrim;
  final fill = glassFill(base);
  if (s <= 0) return fill;
  final a = 1 - (1 - f) * (1 - s);
  double channel(double v) => (v * f / a).clamp(0.0, 1.0);
  return Color.from(
    alpha: a,
    red: channel(fill.r),
    green: channel(fill.g),
    blue: channel(fill.b),
  );
}

/// The decoration for a pop-up surface: the translucent fill, the skin's
/// corners, and the hairline when the skin draws one.
BoxDecoration glassDecoration({
  required Color base,
  bool topOnly = true,
  BorderRadius? radius,
}) {
  final r = radius ?? glassRadius(topOnly: topOnly);
  final line = sheetSkin.hairline
      ? const BorderSide(color: Ember.lineStrong)
      : BorderSide.none;
  return BoxDecoration(
    color: glassFillWashed(base),
    borderRadius: r,
    border: topOnly
        ? Border(top: line)
        : Border(top: line, left: line, right: line, bottom: line),
    gradient: sheetSkin.tint <= 0
        ? null
        : LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Ember.accent.withValues(alpha: sheetSkin.tint * 2),
              const Color(0x00000000),
            ],
          ),
  );
}

BorderRadius glassRadius({bool topOnly = true}) {
  final r = Radius.circular(sheetSkin.radius);
  return topOnly
      ? BorderRadius.vertical(top: r)
      : BorderRadius.all(r);
}

/// What sits between the page and an open pop-up: the page's own pixels,
/// blurred, with just enough dim to push them back.
class GlassScrim extends StatelessWidget {
  /// Fades the whole scrim in and out with the pop-up's own transition.
  final double opacity;

  const GlassScrim({super.key, this.opacity = 1});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ColoredBox(
        color: Colors.black.withValues(alpha: sheetSkin.dim * opacity),
      ),
    );
  }
}

/// Puts a [GlassScrim] under every pop-up route and takes it away again when
/// the route closes.
///
/// A sheet pushed this way is not inside a Material route. Its own content must
/// therefore be wrapped in a transparent Material, below its own surface, or
/// its fields have no Material ancestor and its ink paints nowhere.
///
/// It lives on the navigator rather than in each call site, so every sheet and
/// every dialog in the app gets the same backdrop, including the ones written
/// before this treatment existed.
class GlassScrimObserver extends NavigatorObserver {
  OverlayEntry? _entry;
  Route<dynamic>? _route;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PopupRoute) _mount(route, previousRoute);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route == _route) _unmount();
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route == _route) _unmount();
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (oldRoute == _route) _unmount();
    if (newRoute is PopupRoute) _mount(newRoute, null);
  }

  void _mount(Route<dynamic> route, Route<dynamic>? previousRoute) {
    final overlay = navigator?.overlay;
    if (overlay == null) return;
    _entry?.remove();
    _route = route;
    final animation =
        route is TransitionRoute<dynamic> ? route.animation : null;
    final entry = OverlayEntry(
      builder: (_) => AnimatedBuilder(
        animation: animation ?? kAlwaysCompleteAnimation,
        builder: (_, __) => GlassScrim(
          opacity: (animation?.value ?? 1).clamp(0.0, 1.0),
        ),
      ),
    );
    _entry = entry;
    // Directly under the pop-up's own entry, so the blur lands between the
    // page and the pop-up and the pop-up itself is never blurred. The route's
    // entries reach the overlay after this notification, so the insert waits
    // one frame, by which time the anchor exists.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_entry != entry || _route != route) return;
      final anchor =
          route.overlayEntries.isEmpty ? null : route.overlayEntries.first;
      if (anchor == null) {
        _entry = null;
        return;
      }
      overlay.insert(entry, below: anchor);
    });
  }

  void _unmount() {
    final entry = _entry;
    _entry = null;
    _route = null;
    if (entry == null) return;
    // Let the pop-up finish sliding away over the blurred page before the
    // backdrop is taken out from under it.
    Future<void>.delayed(const Duration(milliseconds: 240), () {
      if (entry.mounted) entry.remove();
    });
  }
}

/// The pop-up's own surface, frosted: a clipped blur of what is directly
/// behind the sheet, with the fill on top of it. The blur is clipped to the
/// sheet's corners, so the page outside the pop-up keeps its edges and the
/// pop-up reads as glass laid over it.
class GlassPane extends StatelessWidget {
  final Widget child;
  final Color base;
  final bool topOnly;
  final EdgeInsetsGeometry? padding;

  const GlassPane({
    super.key,
    required this.child,
    required this.base,
    this.topOnly = true,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final r = glassRadius(topOnly: topOnly);
    final line = sheetSkin.hairline
        ? const BorderSide(color: Ember.lineStrong)
        : BorderSide.none;
    return ClipRRect(
      borderRadius: r,
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(
            sigmaX: sheetSkin.blur, sigmaY: sheetSkin.blur),
        // The fill is a Material, not a painted box: a sheet full of ListTiles
        // paints its ink and its tile colour on the nearest Material ancestor,
        // and a DecoratedBox between the two hides both. Making the pane the
        // ancestor keeps the ink on the glass.
        child: Stack(
          children: [
            // The dark wash goes between the blur and the fill, inside the
            // pop-up's own corners, so the fill samples it rather than the raw
            // page: a bright card behind the sheet can lift the surface by a
            // few units instead of turning it grey.
            if (sheetSkin.scrim > 0)
              Positioned.fill(
                child: IgnorePointer(
                  child: ColoredBox(
                    color: Colors.black.withValues(alpha: sheetSkin.scrim),
                  ),
                ),
              ),
            Material(
              color: glassFill(base),
              borderRadius: r,
              clipBehavior: Clip.antiAlias,
              child: Container(
                padding: padding,
                decoration: BoxDecoration(
                  borderRadius: r,
                  border: topOnly
                      ? Border(top: line)
                      : Border(top: line, left: line, right: line, bottom: line),
                ),
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A pop-up route that blurs the screen behind it.
///
/// The blur lives inside the route, under the sheet, in the same widget
/// subtree: the filter paints the page below it blurred, and the sheet is
/// painted after it, so the sheet itself stays sharp. Putting the filter in a
/// separate overlay entry instead lets it reach the whole frame, which is what
/// went wrong the first time.
Future<T?> showGlassSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool dismissible = true,
}) {
  return Navigator.of(context).push<T>(PageRouteBuilder<T>(
    opaque: false,
    barrierDismissible: dismissible,
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 260),
    reverseTransitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (ctx, animation, secondary) {
      final mq = MediaQuery.of(ctx);
      return GlassBackdrop(
        child: Padding(
          // Every half-sheet lifts with the keyboard and settles back: the
          // behaviour belongs to the scaffolding, not to each sheet.
          padding: EdgeInsets.only(bottom: mq.viewInsets.bottom),
          // The lift has been applied here, so the sheet inside reads no
          // keyboard inset of its own. Without this, a sheet that adds the
          // inset again (and several did) lifted twice: it floated a keyboard
          // above the keyboard, then dropped back as the inset animated, which
          // is the jumping he filmed. One lift, in one place.
          child: MediaQuery(
            data: mq.copyWith(
              viewInsets: mq.viewInsets.copyWith(bottom: 0),
            ),
            // A glass route is not a Material route, so the sheet's fields
            // would have no Material ancestor and its ink would paint nowhere.
            // The helper supplies one for every sheet that moves onto it; the
            // sheet itself must not paint a coloured box between this and its
            // content, because that box would hide the ink and the frosted
            // fill under it. The colour belongs to the pane, not the sheet.
            child: Builder(
                builder: (ctx) => Material(
                    type: MaterialType.transparency,
                    child: builder(ctx))),
          ),
        ),
      );
    },
    transitionsBuilder: (ctx, animation, secondary, child) => SlideTransition(
      position: Tween<Offset>(
              begin: const Offset(0, 1), end: Offset.zero)
          .animate(CurvedAnimation(
              parent: animation, curve: Curves.easeOutCubic)),
      child: child,
    ),
  ));
}

/// The blurred page and the dim, with the pop-up laid over them at the bottom
/// of the screen. One shape for every sheet: the blur is behind the pop-up,
/// never on it.
class GlassBackdrop extends StatelessWidget {
  final Widget child;
  final Alignment alignment;
  const GlassBackdrop({
    super.key,
    required this.child,
    this.alignment = Alignment.bottomCenter,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(
                  sigmaX: sheetSkin.blur, sigmaY: sheetSkin.blur),
              child: ColoredBox(
                color: Colors.black.withValues(alpha: sheetSkin.dim),
              ),
            ),
          ),
        ),
        Align(alignment: alignment, child: child),
      ],
    );
  }
}

/// A dialog over the same blurred page. A dialog sits in the middle, so the
/// backdrop centres it instead of resting it on the bottom edge.
Future<T?> showGlassDialog<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (ctx, animation, secondary) => GlassBackdrop(
      alignment: Alignment.center,
      child: Builder(builder: builder),
    ),
    transitionBuilder: (ctx, animation, secondary, child) => FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.96, end: 1).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
        child: child,
      ),
    ),
  );
}
