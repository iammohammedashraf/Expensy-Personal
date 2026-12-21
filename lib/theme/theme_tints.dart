import 'dart:convert';

import 'package:flutter/material.dart';

/// The surfaces a person can tint from Settings, each one named by what it is
/// rather than by the widget that draws it.
enum TintTarget { page, card, sheet, header }

/// The colours the app is drawing with, when someone has tinted them.
///
/// It follows the same shape as `Numerals`: one place that every surface reads
/// from, set once when the settings load, so a widget deep in a tree does not
/// have to thread a provider through to know what colour it should be.
class ThemeTints {
  ThemeTints._();

  static final Map<TintTarget, Color> _colors = {};

  /// How far each tint is mixed toward the surface's own colour, 0 to 1.
  static double blend = 0.45;

  /// How strongly the mixed colour lands on the surface, 0 to 1. Below 1 the
  /// surface's own colour still shows through, which is what makes a tint read
  /// as light on the panel rather than paint over it.
  static double fade = 0.85;

  /// One colour per destination, keyed by the screen's own id. A screen with
  /// no colour of its own falls back to the page ground's.
  static final Map<String, Color> _screens = {};

  static bool get isEmpty => _colors.isEmpty && _screens.isEmpty;

  static Map<String, Color> get screens => Map.unmodifiable(_screens);

  static Color? screenColor(String? id) =>
      id == null ? null : _screens[id];

  static void setScreen(String id, Color? color) {
    if (color == null) {
      _screens.remove(id);
    } else {
      _screens[id] = color;
    }
  }

  /// The page's colour for a given screen: its own colour when it has one,
  /// otherwise the page ground's.
  static Color applyScreen(Color base, String? screenId) {
    final own = screenColor(screenId);
    if (own != null) {
      final mixed = Color.lerp(base, own, blend.clamp(0.0, 1.0))!;
      return Color.alphaBlend(
          mixed.withValues(alpha: fade.clamp(0.0, 1.0)), base);
    }
    return apply(base, TintTarget.page);
  }

  /// The haze over a screen, in the same colour as its ground.
  static Color? hazeFor(String? screenId) {
    final own = screenColor(screenId);
    if (own != null) return own;
    return colorOf(TintTarget.page);
  }

  static Color? colorOf(TintTarget t) => _colors[t];

  /// The colour [base] becomes once the tint for [t] is applied. With no tint
  /// this is [base] itself, so an untouched app draws exactly what it drew
  /// before.
  static Color apply(Color base, TintTarget t) {
    final tint = _colors[t];
    if (tint == null) return base;
    final mixed = Color.lerp(base, tint, blend.clamp(0.0, 1.0))!;
    return Color.alphaBlend(mixed.withValues(alpha: fade.clamp(0.0, 1.0)), base);
  }

  static void set(TintTarget t, Color? color) {
    if (color == null) {
      _colors.remove(t);
    } else {
      _colors[t] = color;
    }
  }

  static void clear() {
    _colors.clear();
    _screens.clear();
    blend = 0.45;
    fade = 0.85;
  }

  static Map<String, dynamic> toJson() => {
        for (final e in _colors.entries)
          e.key.name: '#${e.value.toARGB32().toRadixString(16).padLeft(8, '0')}',
        'screens': {
          for (final e in _screens.entries)
            e.key: '#${e.value.toARGB32().toRadixString(16).padLeft(8, '0')}',
        },
        'blend': blend,
        'fade': fade,
      };

  static String encode() => jsonEncode(toJson());

  /// Reads what was saved. A value that does not parse leaves the app on its
  /// own palette rather than throwing in the middle of a build.
  static void load(String? raw) {
    clear();
    if (raw == null || raw.isEmpty) return;
    try {
      final j = jsonDecode(raw);
      if (j is! Map) return;
      for (final t in TintTarget.values) {
        final v = j[t.name];
        if (v is String && v.startsWith('#') && v.length == 9) {
          _colors[t] = Color(int.parse(v.substring(1), radix: 16));
        }
      }
      final sc = j['screens'];
      if (sc is Map) {
        for (final e in sc.entries) {
          final v = e.value;
          if (e.key is String &&
              v is String &&
              v.startsWith('#') &&
              v.length == 9) {
            _screens[e.key as String] = Color(int.parse(v.substring(1), radix: 16));
          }
        }
      }
      final b = j['blend'];
      if (b is num) blend = b.toDouble().clamp(0.0, 1.0);
      final f = j['fade'];
      if (f is num) fade = f.toDouble().clamp(0.0, 1.0);
    } catch (_) {
      clear();
    }
  }
}
