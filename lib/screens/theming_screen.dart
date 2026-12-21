// Settings > Theming: the colour of each surface the app draws, how far that
// colour is mixed toward it, and how strongly it lands. Everything here writes
// to ThemeTints, which the page ground, the panels and the pop-up sheets read
// on every build, so a change shows on the next frame and everywhere at once.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../providers/app_provider.dart';
import '../theme/ember.dart';
import '../theme/glass.dart';
import '../theme/app_theme.dart';
import '../theme/theme_tints.dart';

class ThemingScreen extends StatefulWidget {
  const ThemingScreen({super.key});

  @override
  State<ThemingScreen> createState() => _ThemingScreenState();
}

class _ThemingScreenState extends State<ThemingScreen> {
  /// The destinations that carry their own colour. Each id is the one the
  /// screen passes to EmberPage, so the row and the screen cannot drift apart.
  static const _screenIds = <String>[
    'home', 'transactions', 'more', 'settings', 'accounts', 'add',
    'certificates', 'gam3ya',
  ];

  static const _swatches = <Color>[
    Color(0xFFFF6F5E), Color(0xFF35D6BE), Color(0xFF7B8CF7),
    Color(0xFFF2B544), Color(0xFFB06AF0), Color(0xFF3FA9F5),
    Color(0xFFE05A8A), Color(0xFF6FCF97), Color(0xFF9AA4B2),
    Color(0xFF17110F), Color(0xFF000000), Color(0xFFFFFFFF),
  ];

  void _save(AppProvider app) {
    app.updateSetting('themeOverrides', ThemeTints.encode());
    setState(() {});
  }

  String _screenName(AppLocalizations l10n, String id) => switch (id) {
        'home' => l10n.theming_screen_home,
        'transactions' => l10n.theming_screen_transactions,
        'more' => l10n.theming_screen_more,
        'settings' => l10n.theming_screen_settings,
        'accounts' => l10n.theming_screen_accounts,
        'add' => l10n.theming_screen_add,
        'certificates' => l10n.theming_screen_certificates,
        'gam3ya' => l10n.theming_screen_gam3ya,
        _ => id,
      };

  String _name(AppLocalizations l10n, TintTarget t) => switch (t) {
        TintTarget.page => l10n.theming_page,
        TintTarget.card => l10n.theming_panels,
        TintTarget.sheet => l10n.theming_sheets,
        TintTarget.header => l10n.theming_header,
      };

  Future<void> _pickScreen(AppProvider app, String id) async {
    final l10n = AppLocalizations.of(context)!;
    final picked = await _pickColor(_screenName(l10n, id));
    if (picked != null) {
      ThemeTints.setScreen(id, picked);
      _save(app);
    }
  }

  Future<void> _pick(AppProvider app, TintTarget t) async {
    final l10n = AppLocalizations.of(context)!;
    final picked = await _pickColor(_name(l10n, t));
    if (picked != null) {
      ThemeTints.set(t, picked);
      _save(app);
    }
  }

  Future<Color?> _pickColor(String title) async {
    final picked = await showGlassSheet<Color?>(
      context,
      builder: (ctx) => EmberPage(
        ground: false,
        glow: false,
        child: Container(
          decoration: glassDecoration(base: Ember.surfaceSunken),
          child: SafeArea(
            top: false,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(18, 12, 18, 10),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(title,
                      style: const TextStyle(
                          color: Ember.text,
                          fontSize: 16,
                          fontWeight: FontWeight.w800)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                child: Wrap(spacing: 10, runSpacing: 10, children: [
                  for (final c in _swatches)
                    GestureDetector(
                      onTap: () => Navigator.pop(ctx, c),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: c,
                          shape: BoxShape.circle,
                          border: Border.all(color: Ember.lineStrong),
                        ),
                      ),
                    ),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
    return picked;
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;

    return EmberPage(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          foregroundColor: Ember.text,
          title: Text(l10n.theming_title,
              style: const TextStyle(fontWeight: FontWeight.w800)),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
          children: [
            // What the tints look like together, before touching anything.
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: ThemeTints.apply(Ember.surfaceSunken, TintTarget.card),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: Ember.line),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.theming_preview,
                        style: const TextStyle(
                            color: Ember.muted,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 10),
                    Text(formatAmount(1250, 'EGP'),
                        style: const TextStyle(
                            color: Ember.text,
                            fontSize: 22,
                            fontWeight: FontWeight.w800)),
                  ]),
            ),
            const SizedBox(height: 18),
            for (final t in TintTarget.values)
              if (t != TintTarget.header)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _pick(app, t),
                    child: Container(
                      padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 12, 12),
                      decoration: BoxDecoration(
                        color: Ember.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Ember.line),
                      ),
                      child: Row(children: [
                        Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            // Empty means no colour of its own: a hollow
                            // ring, so a set tint and an unset one cannot be
                            // mistaken for each other.
                            color: ThemeTints.colorOf(t) ?? Colors.transparent,
                            shape: BoxShape.circle,
                            border: Border.all(color: Ember.lineStrong),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(_name(l10n, t),
                              style: const TextStyle(
                                  color: Ember.text,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600)),
                        ),
                        const Icon(Icons.chevron_right_rounded,
                            color: Ember.muted, size: 20),
                      ]),
                    ),
                  ),
                ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 10, 4, 8),
              child: Text(l10n.theming_screens,
                  style: const TextStyle(
                      color: Ember.muted,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.4)),
            ),
            for (final id in _screenIds)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _pickScreen(app, id),
                  child: Container(
                    padding:
                        const EdgeInsetsDirectional.fromSTEB(14, 12, 12, 12),
                    decoration: BoxDecoration(
                      color: Ember.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Ember.line),
                    ),
                    child: Row(children: [
                      Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: ThemeTints.screenColor(id) ??
                              Colors.transparent,
                          shape: BoxShape.circle,
                          border: Border.all(color: Ember.lineStrong),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(_screenName(l10n, id),
                            style: const TextStyle(
                                color: Ember.text,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600)),
                      ),
                      const Icon(Icons.chevron_right_rounded,
                          color: Ember.muted, size: 20),
                    ]),
                  ),
                ),
              ),
            const SizedBox(height: 14),
            _slider(l10n.theming_blend, ThemeTints.blend, (v) {
              ThemeTints.blend = v;
              _save(app);
            }),
            _slider(l10n.theming_fade, ThemeTints.fade, (v) {
              ThemeTints.fade = v;
              _save(app);
            }),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () {
                ThemeTints.clear();
                _save(app);
              },
              child: Text(l10n.theming_reset,
                  style: const TextStyle(color: Ember.muted)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _slider(String label, double value, ValueChanged<double> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style: const TextStyle(
                color: Ember.muted, fontSize: 12, fontWeight: FontWeight.w700)),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: Ember.accent,
            thumbColor: Ember.accent,
            inactiveTrackColor: Ember.line,
          ),
          child: Slider(value: value, onChanged: onChanged),
        ),
      ]),
    );
  }
}
