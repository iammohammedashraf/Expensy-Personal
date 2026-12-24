// lib/theme/ember.dart
//
// The Ember look. Warm near-black ground, one ember accent for money going
// out, a cool mint for money coming in, and cards that hold rows rather than
// a page full of form fields.
//
// This file is the only place the Ember palette lives. Screens opt in by
// using these widgets; nothing here changes the app-wide theme yet, so a
// screen that has not been rebuilt keeps its old look until its own stage.
import 'dart:ui' as ui;

import '../l10n/app_localizations.dart';
import '../utils/haptics.dart';
import '../utils/numerals.dart';
import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'glass.dart';
import 'theme_tints.dart';
import '../widgets/motion.dart';
import '../utils/account_names.dart';

class Ember {
  // Ground and surfaces, measured off the mockup: the page is black, the card
  // sits almost on top of it, and the only edge is a thin warm line rather
  // than a grey outline.
  static const Color bg = Color(0xFF000000);
  static const Color surface = Color(0xFF0F0A0C);
  static const Color surfaceAlt = Color(0xFF171114);
  static const Color surfaceSunken = Color(0xFF070506);
  static const Color line = Color(0x14FF9A82);
  static const Color lineStrong = Color(0x24FF9A82);

  // Text.
  static const Color text = Color(0xFFF6F0ED);
  static const Color muted = Color(0xFF9A908E);
  static const Color faint = Color(0xFF6B6260);

  // Money out, money in, money moving between your own accounts.
  static const Color accent = Color(0xFFFF6F5E);
  static const Color accentSoft = Color(0xFFFFB4A3);
  static const Color income = Color(0xFF35D6BE);
  static const Color transfer = Color(0xFF7B8CF7);
  static const Color transferSoft = Color(0xFF9F7BF0);
  static const Color danger = Color(0xFFFF5C5C);

  // The version dot's three answers: this is the newest, one build behind,
  // two or more behind. Greener than the income teal, so the dot does not read
  // as a money figure.
  static const Color ok = Color(0xFF3FCF8E);
  static const Color warn = Color(0xFFF2B23A);
  static const Color bad = Color(0xFFFF5C5C);

  // The one Save button, a deep solid of the direction's hue.
  static const Color saveExpense = Color(0xFFE9543F);
  static const Color saveIncome = Color(0xFF2FBFAE);
  static const Color saveTransfer = Color(0xFF5C6BE0);
  static const Color saveText = Color(0xFF1B1210);


  // The warm haze behind the top of the page: broad and strong enough to read
  // through the card, so the black sits over red rather than over nothing.
  static const Color glow = Color(0x59FF5A45);

  /// How tall the haze box is, in logical pixels. The box starts 260 above the
  /// top, and the fade is vertical so it reaches zero at the same height on
  /// every screen width: zero lands around 510dp, inside the first screen.
  /// The box must be taller than the fade, because a box edge that lands
  /// mid-page draws a straight line across the ground.
  static const double glowReach = 900;

  static const LinearGradient saveGradient = LinearGradient(
    colors: [Color(0xFFFF6E63), Color(0xFFFFB08A)],
    begin: AlignmentDirectional.centerStart,
    end: AlignmentDirectional.centerEnd,
  );

  static const LinearGradient incomeGradient = LinearGradient(
    colors: [Color(0xFF3DDCC2), Color(0xFF8CF3D9)],
    begin: AlignmentDirectional.centerStart,
    end: AlignmentDirectional.centerEnd,
  );

  /// A tint of the accent, for icon wells and selected pills.
  static Color tint(Color c, double alpha) => c.withValues(alpha: alpha);

  static TextStyle amountStyle({double size = 46}) => TextStyle(
        color: text,
        fontSize: size,
        fontWeight: FontWeight.w800,
        letterSpacing: -1.5,
        height: 1.05,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}

/// The page: warm ground with a soft ember haze at the top, no matter what
/// the app-wide theme is set to.

/// The colour scheme an Ember page hands to every widget inside it.
///
/// Ember pages paint their own black ground, but the widgets they place on it
/// read the theme: chips, fields, buttons and the ledger's shared rows. On a
/// light app theme those widgets draw dark ink on a black page and the words
/// disappear. Wrapping the page in this scheme means a widget never has to know
/// which page it is on.
ColorScheme get emberScheme => const ColorScheme.dark(
      primary: Ember.accent,
      onPrimary: Color(0xFF1A0705),
      primaryContainer: Ember.surfaceAlt,
      onPrimaryContainer: Ember.accentSoft,
      secondary: Ember.transfer,
      onSecondary: Color(0xFF0A0A1A),
      secondaryContainer: Ember.surfaceAlt,
      onSecondaryContainer: Ember.transferSoft,
      tertiary: Ember.income,
      onTertiary: Color(0xFF04211C),
      error: Ember.accent,
      onError: Color(0xFF1A0705),
      surface: Ember.surface,
      onSurface: Ember.text,
      onSurfaceVariant: Ember.muted,
      surfaceContainerLowest: Ember.bg,
      surfaceContainerLow: Ember.surface,
      surfaceContainer: Ember.surfaceAlt,
      surfaceContainerHigh: Ember.surfaceAlt,
      surfaceContainerHighest: Color(0xFF221A1D),
      outline: Color(0x33FF9A82),
      outlineVariant: Ember.line,
      shadow: Color(0xFF000000),
      scrim: Color(0xCC000000),
      inverseSurface: Ember.text,
      onInverseSurface: Ember.bg,
      inversePrimary: Color(0xFF8A2B22),
    );

/// The Ember theme for anything that is not a whole page. A modal sheet opened
/// from an Ember page has to wear the same scheme, or the form inside it comes
/// up white with dark ink.
ThemeData emberThemeOf(BuildContext context) {
  final base = Theme.of(context);
  if (base.brightness == Brightness.dark &&
      base.colorScheme.primary == Ember.accent) {
    return base;
  }
  return base.copyWith(
    brightness: Brightness.dark,
    colorScheme: emberScheme,
    scaffoldBackgroundColor: Ember.bg,
    canvasColor: Ember.bg,
    dividerColor: Ember.line,
    hintColor: Ember.faint,
    cardColor: Ember.surface,
    textTheme: base.textTheme.apply(
      bodyColor: Ember.text,
      displayColor: Ember.text,
    ),
    iconTheme: const IconThemeData(color: Ember.muted),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) =>
          states.contains(WidgetState.selected) ? Ember.accent : Ember.muted),
      trackColor: WidgetStateProperty.resolveWith((states) => states
          .contains(WidgetState.selected)
          ? Ember.accent.withValues(alpha: 0.28)
          : Ember.surfaceAlt),
      trackOutlineColor:
          const WidgetStatePropertyAll<Color>(Ember.lineStrong),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: Ember.surface,
      labelStyle: TextStyle(color: Ember.muted, fontSize: 13),
      hintStyle: TextStyle(color: Ember.faint, fontSize: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        borderSide: BorderSide(color: Ember.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        borderSide: BorderSide(color: Ember.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        borderSide: BorderSide(color: Ember.accent),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Ember.surface,
      selectedColor: Ember.accent,
      side: const BorderSide(color: Ember.line),
      // Carries the app's font family: a chip label style set here replaces
      // the theme's, so a bare TextStyle loses the family.
      labelStyle: base.textTheme.labelLarge?.copyWith(
          color: Ember.text, fontSize: 12.5, fontWeight: FontWeight.w600),
      secondaryLabelStyle: base.textTheme.labelLarge?.copyWith(
          color: const Color(0xFF1A0705),
          fontSize: 12.5,
          fontWeight: FontWeight.w700),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
  );
}

/// The Ember theme as a wrapper, for a sheet or any other surface that is not
/// a whole page.
class EmberTheme extends StatelessWidget {
  final Widget child;
  const EmberTheme({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Theme(
        data: emberThemeOf(context),
        // A Material under the theme, so text that inherits its style from the
        // surface above (a sheet's own Material) picks up the light ink rather
        // than the app theme's dark one.
        child: Material(type: MaterialType.transparency, child: child),
      );
}

class EmberPage extends StatelessWidget {
  final Widget child;
  final Color glowColor;

  /// Whether the page paints its own black ground. A pop-up opened from an
  /// Ember screen passes false: its glass surface is the ground, and a black
  /// layer here would sit over the blurred page and kill the blend.
  final bool ground;

  /// Whether the page paints its warm haze. A pop-up passes false: the haze is
  /// a red wash that turns a black sheet brown, and the pop-up's colour should
  /// come from the blurred page behind it, not from a glow painted on top.
  final bool glow;

  /// Which destination this page is, when it wants its own colour from the
  /// theming screen. Null means the page ground's colour applies.
  final String? screenId;

  const EmberPage({
    super.key,
    required this.child,
    this.glowColor = Ember.glow,
    this.ground = true,
    this.glow = true,
    this.screenId,
  });

  @override
  Widget build(BuildContext context) {
    // A tinted page carries its colour into the haze as well, or the warm
    // lift would paint over the colour the person chose.
    final pageTint = ThemeTints.hazeFor(screenId);
    final haze = pageTint == null
        ? glowColor
        : pageTint.withValues(alpha: glowColor.a);
    return Theme(
      data: emberThemeOf(context),
      // A fresh Material under the new theme, so text inside picks up the
      // light-on-black default instead of the app theme's dark ink.
      child: Material(
        type: MaterialType.transparency,
        child: DecoratedBox(
          decoration: BoxDecoration(
              color: ground
                  ? ThemeTints.applyScreen(Ember.bg, screenId)
                  : Colors.transparent),
          child: Stack(
            children: [
              if (glow) Positioned(
                // Taller than the haze needs to be, so the gradient reaches
                // zero well inside the box: a box edge that lands mid-page
                // draws a straight line across the ground.
                top: -260,
                left: -80,
                right: -80,
                height: Ember.glowReach,
                child: IgnorePointer(
                  // The haze changes hue when the page's own state changes,
                  // and it fades from one to the next instead of snapping.
                  child: TweenAnimationBuilder<Color?>(
                    tween: ColorTween(end: haze),
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeOut,
                    builder: (context, color, _) {
                      final c = color ?? haze;
                      return DecoratedBox(
                        decoration: BoxDecoration(
                          // Three stops rather than two: a two-stop radial ends
                          // on a hard edge where the haze meets the ground.
                          // Vertical, not radial: a radial's zero point moves
                          // with the screen width, so on a wide screen the box
                          // ends while the colour is still visible and cuts a
                          // hard line across the page. A top-down fade reaches
                          // zero at the same height everywhere.
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              c,
                              c.withValues(alpha: 0.35),
                              const Color(0x00000000),
                            ],
                            stops: const [0.0, 0.45, 0.86],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

/// The square well a ledger row leads with: the colour of what the row is
/// about as a tint, the icon in the colour itself.
class EmberIconWell extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  const EmberIconWell({
    super.key,
    required this.icon,
    required this.color,
    this.size = 38,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Ember.tint(color, 0.16),
        borderRadius: BorderRadius.circular(size * 0.3),
        border: Border.all(color: Ember.tint(color, 0.3)),
      ),
      child: Icon(icon, color: color, size: size * 0.48),
    );
  }
}

/// A card on the ground: near-black, a thin warm edge, and a warm haze behind
/// it when it is the hero of the page. The one surface every Ember screen
/// draws, so a card looks the same on Home as it does on an account.
class EmberCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double radius;
  final VoidCallback? onTap;

  /// The hero carries the stronger haze: the top of the card sits over red
  /// rather than over black.
  final bool hero;

  /// A tint for the haze, for a card whose subject has its own colour.
  final Color? tint;

  const EmberCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.margin,
    this.radius = 22,
    this.onTap,
    this.hero = false,
    this.tint,
  });

  @override
  Widget build(BuildContext context) {
    final glow = tint ?? Ember.glow;
    Widget body = Padding(padding: padding, child: child);
    if (onTap != null) {
      body = PressLift(
        borderRadius: BorderRadius.circular(radius),
        shadowBlur: 18,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(radius),
            onTap: onTap,
            child: Padding(padding: padding, child: child),
          ),
        ),
      );
    }
    return Container(
      margin: margin,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Ember.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: Ember.lineStrong),
      ),
      child: Stack(
        children: [
          if (hero)
            Positioned(
              top: -140,
              left: -40,
              right: -40,
              height: 260,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0, -0.2),
                      radius: 1.0,
                      colors: [
                        glow.withValues(alpha: 0.30),
                        const Color(0x00000000),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          body,
        ],
      ),
    );
  }
}

/// A section heading on the ground: the title and, when the section needs one,
/// the line under it that says what the section counts.
class EmberSectionTitle extends StatelessWidget {
  final String title;
  final String? subtitle;
  final EdgeInsetsGeometry padding;
  const EmberSectionTitle(this.title,
      {super.key, this.subtitle, this.padding = const EdgeInsets.fromLTRB(20, 18, 20, 8)});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  color: Ember.text,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3)),
          if (subtitle != null) ...[
            const SizedBox(height: 3),
            Text(subtitle!,
                style: const TextStyle(
                    color: Ember.muted, fontSize: 12, fontWeight: FontWeight.w500)),
          ],
        ],
      ),
    );
  }
}

/// Back arrow + title, sitting on the ground rather than in a bar.
class EmberHeader extends StatelessWidget {
  final String title;

  /// The line under the title: what the screen is counting, not what it is.
  final String? subtitle;
  final VoidCallback? onBack;
  final Widget? trailing;

  /// Centres the title on the screen's axis, for the screens whose own header
  /// block is centred under it. The centring is on the full width, not on the
  /// space left between the back arrow and the trailing action, so a screen
  /// with an action and one without put their titles in the same place.
  final bool centerTitle;

  const EmberHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    this.trailing,
    this.centerTitle = false,
  });

  @override
  Widget build(BuildContext context) {
    // The header sits on the ground rather than in a bar, so it has to clear
    // the status bar itself. Inside a SafeArea this reads zero - the area has
    // already been taken - so a screen that guards its own top is not padded
    // twice.
    final topInset = MediaQuery.paddingOf(context).top;
    if (centerTitle) {
      // A stack, not an Expanded: the title is centred on the whole width, so
      // the back arrow on one screen and an action on another cannot move it.
      // The 56dp each side is the width the buttons need, so a long title
      // truncates symmetrically instead of running under them.
      return Padding(
        padding: EdgeInsetsDirectional.fromSTEB(8, 6 + topInset, 8, 6),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 48),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Ember.text,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(subtitle!,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Ember.muted,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500)),
                  ],
                ],
              ),
            ),
            Row(
              children: [
                if (onBack != null)
                  IconButton(
                    onPressed: onBack,
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                    color: Ember.text,
                    tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  )
                else
                  const SizedBox(width: 48),
                const Spacer(),
                if (trailing != null) trailing! else const SizedBox(width: 48),
              ],
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(8, 6 + topInset, 12, 6),
      child: Row(
        children: [
          if (onBack != null)
            IconButton(
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
              color: Ember.text,
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            )
          else
            const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Ember.text,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!,
                      style: const TextStyle(
                          color: Ember.muted,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500)),
                ],
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class EmberSegment {
  final String label;
  final Color accent;
  const EmberSegment(this.label, this.accent);
}

/// Expense / Income / Transfer as three pills, the chosen one tinted.
class EmberSegmented extends StatelessWidget {
  final List<EmberSegment> segments;
  final int index;
  final ValueChanged<int> onChanged;
  const EmberSegmented({
    super.key,
    required this.segments,
    required this.index,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < segments.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: i == index
                      ? Ember.tint(segments[i].accent, 0.14)
                      : Ember.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: i == index
                        ? segments[i].accent
                        : Ember.lineStrong,
                    width: i == index ? 1.4 : 1,
                  ),
                ),
                child: Text(
                  segments[i].label,
                  style: TextStyle(
                    color: i == index ? segments[i].accent : Ember.muted,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// The amount card: what kind of entry it is, the number at full size, and
/// when it happened.
class EmberHero extends StatelessWidget {
  final Color dotColor;
  final String eyebrow;
  final Widget amount;
  final String meta;
  final Color accent;
  final VoidCallback? onEyebrowTap;
  final VoidCallback? onMetaTap;
  final Widget? underAmount;

  /// Sits at the far end of the top line, opposite the type label.
  final Widget? corner;

  const EmberHero({
    super.key,
    required this.dotColor,
    required this.eyebrow,
    required this.amount,
    required this.meta,
    required this.accent,
    this.onEyebrowTap,
    this.onMetaTap,
    this.underAmount,
    this.corner,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: Ember.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Ember.tint(accent, 0.28), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Ember.tint(accent, 0.10),
            blurRadius: 24,
            spreadRadius: -6,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onEyebrowTap,
            child: Row(
              children: [
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    eyebrow,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Ember.muted,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                // No chevron here: the eyebrow is a tappable label, and the
                // arrow only repeated what the three tabs above already say.
                if (corner != null) corner!,
              ],
            ),
          ),
          const SizedBox(height: 6),
          amount,
          if (underAmount != null) ...[
            const SizedBox(height: 6),
            underAmount!,
          ],
          if (meta.isNotEmpty) ...[
          const SizedBox(height: 2),
          GestureDetector(
            key: const Key('entryDateTap'),
            behavior: HitTestBehavior.opaque,
            onTap: onMetaTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      meta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Ember.muted,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  if (onMetaTap != null) ...[
                    const SizedBox(width: 6),
                    const Icon(Icons.edit_calendar_outlined,
                        size: 14, color: Ember.faint),
                  ],
                ],
              ),
            ),
          ),
          ],
        ],
      ),
    );
  }
}

/// A card of rows. Rows are separated by hairlines that stop short of the
/// card's edge, so the group reads as one block.
class EmberGroup extends StatelessWidget {
  final List<Widget> children;
  const EmberGroup({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) {
        rows.add(const Padding(
          padding: EdgeInsetsDirectional.only(start: 50, end: 16),
          child: Divider(height: 1, thickness: 1, color: Ember.line),
        ));
      }
      rows.add(children[i]);
    }
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Ember.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Ember.line),
      ),
      child: Column(children: rows),
    );
  }
}

/// One row: icon, label, value, chevron.
class EmberRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? value;
  final Widget? valueWidget;
  final Color? valueColor;
  final VoidCallback? onTap;
  final bool selected;
  final Color accent;
  final Widget? trailing;

  /// Width of the value column, shared by every row so the figures line up.
  static const double valueColumnWidth = 172;

  /// A value that takes only the width its own text needs, up to 45% of the
  /// row, instead of the fixed column. An entry card's rows use this: there the
  /// value is a word or a date, and a fixed column cut the label to "Target
  /// D..." to reserve room a short value never used.
  final bool hugValue;

  /// How many lines the label may take. One on a ledger row, where a label is
  /// a word; two on an entry card, where a form's own name for a field is
  /// longer than the row and cutting it to "Target Date ..." says nothing.
  final int labelMaxLines;

  /// A second line under the label: what the row's own name cannot say in a
  /// few words ("Charged today from an account"). One line, quiet, and absent
  /// by default so every row that has nothing to add draws exactly as before.
  final String? sub;

  /// How many lines the value may take. One everywhere: a row is a line of
  /// facts. The transfer category's own name is longer than the column, and
  /// cutting it to "Transfers between a..." says nothing, so that one row is
  /// allowed a second line instead.
  final int valueMaxLines;

  const EmberRow({
    super.key,
    required this.icon,
    required this.label,
    this.value,
    this.valueWidget,
    this.valueColor,
    this.onTap,
    this.selected = false,
    this.accent = Ember.accent,
    this.trailing,
    this.valueMaxLines = 1,
    this.hugValue = false,
    this.labelMaxLines = 1,
    this.sub,
  });

  /// The label, with its second line when it has one. Both are the same
  /// width, so a row with a subtitle and a row without keep their values on
  /// the same column.
  Widget _label() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            maxLines: labelMaxLines,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Ember.muted,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (sub != null) ...[
            const SizedBox(height: 2),
            // Two lines, never an ellipsis: the second line exists to say
            // where the money goes, and a cut sentence says less than no line
            // at all.
            Text(
              sub!,
              maxLines: 2,
              softWrap: true,
              style: const TextStyle(
                color: Ember.faint,
                fontSize: 11.5,
                height: 1.3,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      );

  @override
  Widget build(BuildContext context) {
    final showPlaceholder =
        (value == null || value!.isEmpty) && valueWidget == null;
    final hasValue = valueWidget != null || !showPlaceholder;
    return PressLift(
      listenOnly: true,
      borderRadius: BorderRadius.circular(20),
      shadowBlur: 10,
      child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 15, 14, 15),
        child: LayoutBuilder(builder: (context, rowBox) {
        return Row(
          children: [
            Icon(icon, size: 20, color: Ember.muted),
            const SizedBox(width: 14),
            if (hasValue)
              Expanded(child: _label())
            else
              // With no value the label owns the whole row, so a long one is
              // never cut for a gap that holds nothing.
              Expanded(child: _label()),
            if (hasValue) ...[
              const SizedBox(width: 10),
              // A fixed value column: every row's value ends on the same edge
              // and every chevron starts on the same edge, in both languages.
              // A row that hugs its value takes only what the text needs, so
              // the label keeps the room.
              if (hugValue)
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: rowBox.maxWidth * 0.45),
                  // widthFactor makes the box take the text's own width: an
                  // Align without it fills the 45% ceiling, which is the fixed
                  // column again by another name.
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    widthFactor: 1,
                    child: _valueText(),
                  ),
                )
              else
                SizedBox(
                  width: valueColumnWidth,
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: _valueText(),
                  ),
                ),
              const SizedBox(width: 4),
            ],
            trailing ??
                (onTap != null
                    ? const Icon(Icons.chevron_right_rounded,
                        size: 20, color: Ember.faint)
                    : const SizedBox(width: 20)),
          ],
        );
        }),
      ),
      ),
    );
  }

  Widget _valueText() => valueWidget ??
      Text(
        value ?? '',
        maxLines: valueMaxLines,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.end,
        style: TextStyle(
          color: valueColor ?? (selected ? accent : Ember.text),
          fontSize: 14.5,
          fontWeight: FontWeight.w700,
        ),
      );
}

/// A labelled field on the Ember ground: the label above the surface, the
/// field inside it, and one line under it that is the error when there is one
/// and the helper when there is not - so nothing below moves when an error
/// appears.
class EmberField extends StatelessWidget {
  final String label;
  final Widget child;
  final String? error;
  final String? helper;
  final Widget? trailing;

  const EmberField({
    super.key,
    required this.label,
    required this.child,
    this.error,
    this.helper,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final hasError = error != null && error!.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Ember.muted,
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 14, 12),
          decoration: BoxDecoration(
            color: Ember.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: hasError ? Ember.tint(Ember.danger, 0.65) : Ember.line,
            ),
          ),
          child: Row(children: [
            Expanded(child: child),
            if (trailing != null) trailing!,
          ]),
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsetsDirectional.only(top: 6, start: 4),
            child: Text(error!,
                style: const TextStyle(color: Ember.danger, fontSize: 12)),
          )
        else if (helper != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(top: 6, start: 4),
            child: Text(helper!,
                style: const TextStyle(color: Ember.faint, fontSize: 12)),
          ),
      ],
    );
  }
}

/// The small "+ Split" style pills under the card.
class EmberPill extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool selected;
  final Color accent;
  final VoidCallback? onTap;

  /// The mockup's small pill: a plus sign and a short word, sized so four of
  /// them sit on one line at 360dp.
  final bool compact;

  /// A small pill that is a choice rather than an add action: no plus, just
  /// the word and its selected state.
  final bool plain;

  const EmberPill({
    super.key,
    required this.label,
    this.icon,
    this.selected = false,
    this.accent = Ember.accent,
    this.onTap,
    this.compact = false,
    this.plain = false,
  });

  @override
  Widget build(BuildContext context) {
    final fg = selected ? accent : Ember.muted;
    return PressLift(
      listenOnly: true,
      borderRadius: BorderRadius.circular(compact ? 14 : 18),
      shadowBlur: 8,
      child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: compact
            ? const EdgeInsets.symmetric(horizontal: 10, vertical: 6)
            : const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? Ember.tint(accent, 0.16) : Ember.surface,
          borderRadius: BorderRadius.circular(compact ? 14 : 18),
          border: Border.all(
            color: selected ? accent : Ember.lineStrong,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // A compact pill carries its own icon when it has one; the plus is
            // only for a pill that is an add action with nothing to draw.
            if (icon != null)
              Icon(icon, size: compact ? 14 : 15, color: fg)
            else if (compact && !plain)
              Text(
                '+',
                style: TextStyle(
                  color: fg,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  height: 1,
                ),
              ),
            if ((compact && !plain) || icon != null) const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                color: fg,
                fontSize: compact ? 12 : 13.5,
                fontWeight: FontWeight.w700,
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}

/// The full-width gradient button at the bottom.
class EmberSaveButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  /// The record's own hue. It is not the fill any more - the action is solid
  /// dark on every sheet - it tints the edge and the glow, so a form still
  /// says which record it is saving.
  final Color color;

  /// The label's colour. Light ink is the default, because the fill is the
  /// dark surface and the record's hue is only its edge; a caller that wants
  /// its own passes one and gets it, and a caller that passes ink too dark for
  /// that surface gets an unreadable button, which is what the contrast test
  /// beside this widget exists to catch.
  final Color labelColor;

  /// The corner radius. Inside a sheet it takes the sheet's own radius, so the
  /// button reads as part of the surface rather than pasted onto it.
  final double radius;
  const EmberSaveButton({
    super.key,
    required this.label,
    this.onPressed,
    this.color = Ember.saveExpense,
    this.labelColor = Ember.text,
    this.radius = 28,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      child: Container(
        height: 56,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          // Solid dark, every sheet, both languages: the action is one object
          // and the record's colour is a line along its edge, not a slab of
          // coral, teal or lavender depending on which form opened it.
          color: onPressed == null ? const Color(0xFF221B1E) : Ember.surface,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(
            color: onPressed == null
                ? Ember.line
                : Ember.tint(color, 0.55),
          ),
          boxShadow: onPressed == null
              ? null
              : [
                  BoxShadow(
                    color: Ember.tint(color, 0.22),
                    blurRadius: 20,
                    spreadRadius: -6,
                    offset: const Offset(0, 8),
                  ),
                ],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: onPressed == null ? Ember.faint : labelColor,
            fontSize: 16.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

/// A small bottom sheet in the Ember language, used for one-line text edits
/// (note, description) so the entry screen keeps its rows.
Future<String?> showEmberTextSheet(
  BuildContext context, {
  required String title,
  required String initial,
  String? hint,
  int maxLines = 1,
  bool capitalizeSentences = true,
}) {
  return showGlassSheet<String>(
    context,
    builder: (ctx) => _EmberTextSheet(
      title: title,
      initial: initial,
      hint: hint,
      maxLines: maxLines,
      capitalizeSentences: capitalizeSentences,
    ),
  );
}

class _EmberTextSheet extends StatefulWidget {
  final String title;
  final String initial;
  final String? hint;
  final int maxLines;
  final bool capitalizeSentences;
  const _EmberTextSheet({
    required this.title,
    required this.initial,
    this.hint,
    required this.maxLines,
    required this.capitalizeSentences,
  });

  @override
  State<_EmberTextSheet> createState() => _EmberTextSheetState();
}

class _EmberTextSheetState extends State<_EmberTextSheet> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initial);
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // A floating card, not a bottom-anchored panel: the app's own card gutter
    // on both sides, four corners of the same radius, and a ceiling at the
    // space it was actually given. The keyboard lift is the scaffolding's job
    // (showGlassSheet), so this sheet adds no inset of its own - it only has
    // to fit what is left, hug its content, and sit on the keyboard.
    return Material(
      type: MaterialType.transparency,
      child: LayoutBuilder(builder: (context, box) {
      final ceiling = box.maxHeight.isFinite
          ? box.maxHeight - 24 - 16
          : double.infinity;
      return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: ceiling,
            maxWidth: 520,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: Ember.surfaceSunken,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: Ember.line),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x66000000),
                  blurRadius: 30,
                  spreadRadius: -6,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: Ember.lineStrong,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Text(
                  widget.title,
                  style: const TextStyle(
                    color: Ember.text,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                // The field grows downward with the text and scrolls inside
                // itself once the card has reached the screen.
                Flexible(
                  child: Container(
                    key: const Key('emberTextField'),
                    decoration: BoxDecoration(
                      color: Ember.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: _focus.hasFocus ? Ember.accent : Ember.line),
                      boxShadow: _focus.hasFocus
                          ? [
                              BoxShadow(
                                color: Ember.accent.withValues(alpha: 0.18),
                                blurRadius: 16,
                                spreadRadius: -4,
                              ),
                            ]
                          : null,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: SingleChildScrollView(
                      child: TextField(
                        controller: _controller,
                        focusNode: _focus,
                        autofocus: true,
                        maxLines: null,
                        minLines: 1,
                        keyboardType: TextInputType.multiline,
                        textCapitalization: widget.capitalizeSentences
                            ? TextCapitalization.sentences
                            : TextCapitalization.none,
                        style: const TextStyle(
                            color: Ember.text,
                            fontSize: 16,
                            fontWeight: FontWeight.w600),
                        cursorColor: Ember.accent,
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          // The field takes its ground from the card around
                          // it, not from the theme's fill.
                          filled: true,
                          fillColor: Colors.transparent,
                          hintText: widget.hint,
                          hintStyle: const TextStyle(color: Ember.faint),
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                EmberSaveButton(
                  label: MaterialLocalizations.of(context).okButtonLabel,
                  radius: 26,
                  onPressed: () =>
                      Navigator.of(context).pop(_controller.text),
                ),
              ],
            ),
          ),
        ),
      ),
      );
      }),
    );
  }
}

/// The frame both pickers share: the sheet's handle, its title, a search field
/// once the list is long enough to need one, and the body underneath. One
/// design, so the account sheet and the category sheet cannot drift apart.
/// The value a picker returns when its action pill was used instead of an
/// item: the caller reads it as "the split", not as a choice.
/// What a picker returns: the id he picked, or a split he built inside the
/// sheet without leaving it.
class PickerPick {
  final String? id;
  final Map<String, double>? split;

  /// The allocation this pick carries when it was made on a plan under a card
  /// rather than on the card itself. Null is a complete answer too: not every
  /// purchase on a card belongs to a plan, so the plan is a refinement, not a
  /// gate.
  final String? planId;
  const PickerPick.id(this.id, {this.planId}) : split = null;
  const PickerPick.split(this.split) : id = null, planId = null;
  bool get isSplit => split != null;
}

/// Kept for the pickers that only report the tap; the split ones hand back a
/// [PickerPick] instead.
const String kPickerAction = '__picker_action__';

class EmberPickerFrame extends StatefulWidget {
  final String title;
  final String searchHint;
  final int itemCount;
  final Widget Function(BuildContext context, String query) body;
  final int searchFrom;

  /// A thing this picker can also do to the entry it was opened from - the
  /// split, which belongs beside the list rather than on a chip below the
  /// form. It closes the sheet with [kPickerAction] before it runs.
  final String? actionLabel;
  final IconData? actionIcon;

  /// Runs the action inside this sheet instead of closing it. A picker that
  /// carries its own work keeps it: the sheet stays open until the work is
  /// done.
  final VoidCallback? onAction;

  /// The title can change while the sheet stays open, so the work it switched
  /// into names itself.
  final String? titleOverride;

  /// Pinned under the list: the running total and the button that finishes.
  final Widget? footer;

  /// Sits under the title, above the search: the mode row and what is left.
  final Widget? header;

  const EmberPickerFrame({
    super.key,
    required this.title,
    required this.searchHint,
    required this.itemCount,
    required this.body,
    this.searchFrom = 8,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
    this.titleOverride,
    this.footer,
    this.header,
  });

  @override
  State<EmberPickerFrame> createState() => _EmberPickerFrameState();
}

class _EmberPickerFrameState extends State<EmberPickerFrame> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final showSearch = widget.itemCount >= widget.searchFrom;
    // A picker is a pop-up like any other: it sits on the frosted page, not on
    // a flat panel with the form sharp behind it.
    return EmberFloatCard(
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Ember.lineStrong,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 6, bottom: 10),
              child: Text(
                widget.titleOverride ?? widget.title,
                style: const TextStyle(
                  color: Ember.text,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (widget.actionLabel != null) ...[
              // The thing this picker can also do to the entry, beside the
              // list it was opened for.
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 6, bottom: 10),
                child: EmberPill(
                  key: const Key('pickerSplitAction'),
                  label: widget.actionLabel!,
                  icon: widget.actionIcon ?? Icons.call_split_rounded,
                  accent: Ember.accent,
                  compact: true,
                  onTap: widget.onAction ??
                      () => Navigator.of(context)
                          .pop(const PickerPick.id(kPickerAction)),
                ),
              ),
            ],
            if (widget.header != null) widget.header!,
            if (showSearch) ...[
              // One surface: the magnifier and the placeholder sit inside the
              // same rounded field, so there is no box inside a box.
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                decoration: BoxDecoration(
                  color: Ember.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Ember.line),
                ),
                padding: const EdgeInsetsDirectional.only(start: 12, end: 12),
                child: Row(
                  children: [
                    const Icon(Icons.search_rounded,
                        size: 19, color: Ember.muted),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _ctrl,
                        onChanged: (_) => setState(() {}),
                        style: const TextStyle(
                            color: Ember.text,
                            fontSize: 15,
                            fontWeight: FontWeight.w600),
                        cursorColor: Ember.accent,
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(
                                  color: Ember.accent, width: 1.4)),
                          disabledBorder: InputBorder.none,
                          errorBorder: InputBorder.none,
                          focusedErrorBorder: InputBorder.none,
                          filled: false,
                          isDense: true,
                          hintText: widget.searchHint,
                          hintStyle: const TextStyle(color: Ember.faint),
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 13),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
        ],
      ),
      children: [
            Flexible(child: widget.body(context, _ctrl.text.trim())),
            if (widget.footer != null) ...[
              const SizedBox(height: 10),
              widget.footer!,
            ],
      ],
    );
  }
}

/// The account picker in the Ember language: one row per account, balance on
/// the right, the chosen one marked in the accent.
/// The account picker in the Ember language: one row per account, balance on
/// the right, the chosen one marked in the accent. With [splitTotal] it can
/// also split the entry across accounts without closing: he marks the
/// accounts, gives each its amount, sees what is left, and finishes here.
/// The icon that names an account's kind at a glance.
IconData accountTypeIcon(String? type) {
  switch (type) {
    case 'bank':
      return Icons.account_balance_rounded;
    case 'cash':
      return Icons.payments_rounded;
    case 'wallet':
      return Icons.wallet_rounded;
    case 'credit':
      return Icons.credit_card_rounded;
    case 'debit':
      return Icons.credit_card_outlined;
    case 'prepaid':
      return Icons.card_giftcard_rounded;
    default:
      return Icons.account_balance_wallet_rounded;
  }
}

Future<PickerPick?> showEmberAccountSheet(
  BuildContext context, {
  required List<dynamic> accounts,
  required String? selectedId,
  required String title,
  String Function(dynamic account)? subtitle,
  String? searchHint,
  String? actionLabel,
  double? splitTotal,
  Map<String, double>? initialSplit,
  required String Function(double value) splitFormat,
  List<dynamic>? plans,
  String? planId,
  String Function(dynamic plan)? planSubtitle,
}) {
  return showGlassSheet<PickerPick>(
    context,
    builder: (ctx) => _EmberAccountPicker(
      accounts: accounts,
      selectedId: selectedId,
      title: title,
      subtitle: subtitle,
      searchHint: searchHint,
      actionLabel: actionLabel,
      splitTotal: splitTotal,
      initialSplit: initialSplit,
      splitFormat: splitFormat,
      plans: plans,
      planId: planId,
      planSubtitle: planSubtitle,
    ),
  );
}

/// The amount a small field inside a sheet holds: digits and a dot, whatever
/// the keyboard or the numerals setting left around them.
double emberParseAmount(String text) {
  final cleaned = text.replaceAll(RegExp(r'[^0-9.]'), '');
  return double.tryParse(cleaned) ?? 0.0;
}

/// The same amount written back without a trailing .00, so a prefilled field
/// reads as he would type it.
String emberAmountText(double value) {
  final s = value.toStringAsFixed(2);
  final plain = s.endsWith('.00') ? s.substring(0, s.length - 3) : s;
  // Grouped the way the app writes every other figure, so a card seeded with
  // an amount reads "5,000" beside one seeded from a formatted string that
  // already carried the comma - and the keypad, which groups what is typed,
  // does not change the number's shape the moment the person touches it.
  return groupThousandsText(plain);
}

class _EmberAccountPicker extends StatefulWidget {
  final List<dynamic> accounts;
  final String? selectedId;
  final String title;
  final String Function(dynamic account)? subtitle;
  final String? searchHint;
  final String? actionLabel;
  final double? splitTotal;
  final Map<String, double>? initialSplit;

  /// The app's own money formatter, required for the same reason the category
  /// picker requires it: a sheet that printed a figure its own way is one
  /// caller away from Latin digits on an Arabic screen.
  final String Function(double value) splitFormat;

  /// The instalment plans that bill a card. They are allocations of the card
  /// above them, not accounts of their own, so they are drawn inside it.
  final List<dynamic>? plans;

  /// The plan already chosen for this entry, so the tree opens on it.
  final String? planId;

  /// What a plan row says under its name, usually what is still to be paid.
  final String Function(dynamic plan)? planSubtitle;

  const _EmberAccountPicker({
    required this.splitFormat,
    required this.accounts,
    required this.selectedId,
    required this.title,
    this.subtitle,
    this.searchHint,
    this.actionLabel,
    this.splitTotal,
    this.initialSplit,
    this.plans,
    this.planId,
    this.planSubtitle,
  });

  @override
  State<_EmberAccountPicker> createState() => _EmberAccountPickerState();
}

class _EmberAccountPickerState extends State<_EmberAccountPicker> {
  bool _split = false;
  final Map<String, TextEditingController> _amounts = {};

  @override
  void initState() {
    super.initState();
    final start = widget.initialSplit;
    if (start != null && start.isNotEmpty) {
      _split = true;
      start.forEach((id, value) {
        _amounts[id] = TextEditingController(text: emberAmountText(value));
      });
    }
  }

  @override
  void dispose() {
    for (final c in _amounts.values) {
      c.dispose();
    }
    super.dispose();
  }

  double get _total => widget.splitTotal ?? 0;
  double get _allocated =>
      _amounts.values.fold(0.0, (sum, c) => sum + emberParseAmount(c.text));
  double get _left => _total - _allocated;
  /// A line counts only while it carries something: set it back to zero and
  /// the row stops being marked, instead of staying marked at nothing.
  bool _marked(String id) {
    final c = _amounts[id];
    return c != null && emberParseAmount(c.text) > 0;
  }

  int get _markedCount => _amounts.keys.where(_marked).length;

  bool get _ready =>
      _markedCount >= 2 && _total > 0 && _left.abs() < 0.01;
  String _fmt(double v) => widget.splitFormat(v);

  void _toggleSplitRow(String id) {
    AppHaptics.tap(context, HapticStrength.selection);
    setState(() {
      final existing = _amounts.remove(id);
      if (existing != null) {
        existing.dispose();
        return;
      }
      final left = _left;
      if (left > 0.005) {
        // What is still unallocated goes to the line he just marked.
        _amounts[id] = TextEditingController(text: emberAmountText(left));
        return;
      }
      // Nothing left to hand out: the new line takes half of the biggest one,
      // so marking two gives an even split instead of a line at zero.
      var biggestValue = 0.0;
      TextEditingController? biggestCtrl;
      for (final ctrl in _amounts.values) {
        final v = emberParseAmount(ctrl.text);
        if (v > biggestValue) {
          biggestValue = v;
          biggestCtrl = ctrl;
        }
      }
      final half = biggestValue / 2;
      biggestCtrl?.text = emberAmountText(half);
      _amounts[id] = TextEditingController(text: emberAmountText(half));
    });
  }



  void _finishSplit() {
    if (!_ready) return;
    final out = <String, double>{};
    _amounts.forEach((id, c) => out[id] = emberParseAmount(c.text));
    AppHaptics.tap(context, HapticStrength.light);
    Navigator.of(context).pop(PickerPick.split(out));
  }

  Widget _amountField(String id, TextEditingController ctrl) {
    return SizedBox(
      width: 108,
      child: TextField(
        key: Key('splitAmount_$id'),
        controller: ctrl,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textAlign: TextAlign.end,
        onChanged: (_) => setState(() {}),
        style: const TextStyle(
            color: Ember.text, fontSize: 14, fontWeight: FontWeight.w700),
        cursorColor: Ember.accent,
        decoration: InputDecoration(
          isDense: true,
          filled: false,
          fillColor: Colors.transparent,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide:
                  const BorderSide(color: Ember.accent, width: 1.4)),
          hintText: '0',
          hintStyle: const TextStyle(color: Ember.faint, fontSize: 13),
          contentPadding: const EdgeInsets.symmetric(vertical: 4),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final q = (String s) => s.toLowerCase();
    return EmberPickerFrame(
      title: widget.title,
      searchHint: widget.searchHint ?? l10n.picker_search,
      itemCount: widget.accounts.length,
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          pickerModeRow(
            context,
            l10n,
            multiple: _split,
            onMultiple: () => setState(() => _split = true),
            onSingle: () => setState(() {
              _split = false;
              for (final c in _amounts.values) {
                c.dispose();
              }
              _amounts.clear();
            }),
            canFinish: _ready,
            onDone: _finishSplit,
          ),
          if (_split)
            pickerLeftLine(l10n, _fmt(_left < 0 ? -_left : _left),
                over: _left < -0.01)
          else if (_amounts.isNotEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 6, bottom: 8),
              child: Text(
                l10n.picker_voidWarning,
                key: const Key('pickerVoidWarning'),
                style: const TextStyle(
                    color: Ember.accentSoft,
                    fontSize: 11,
                    fontWeight: FontWeight.w600),
              ),
            ),
        ],
      ),
      body: (context, query) {
        final shown = query.isEmpty
            ? widget.accounts
            : widget.accounts
                .where((a) => q(a.name as String).contains(q(query)))
                .toList();
        // Grouped by what the account is, and ordered by name inside a group,
        // so a card can never sit above the wallet it belongs to and the list
        // reads instead of being a pile.
        const order = [
          'cash',
          'bank',
          'savings',
          'wallet',
          'cards',
          'gold',
        ];
        String headerFor(String kind) {
          switch (kind) {
            case 'cash':
              return l10n.acct_groupCash;
            case 'bank':
              return l10n.acct_groupBanks;
            case 'savings':
              return l10n.acct_groupSavings;
            case 'wallet':
              return l10n.acct_groupWallets;
            case 'cards':
              return l10n.acct_groupCards;
            case 'paylater':
              return l10n.acct_groupPaylater;
            case 'gold':
              return l10n.acct_groupGold;
            default:
              return '';
          }
        }

        const cardTypes = {'credit', 'debit', 'prepaid', 'paylater'};
        String groupKey(dynamic a) {
          final t = (a.type as String?) ?? 'other';
          return cardTypes.contains(t) ? 'cards' : t;
        }

        final groups = <String, List<dynamic>>{};
        for (final a in shown) {
          groups.putIfAbsent(groupKey(a), () => []).add(a);
        }

        // A card is drawn inside the account it draws on, not beside it: the
        // bank, and under it the card that spends from it. Only the cards whose
        // account is on screen nest; a card naming no account, or one whose
        // account the search left out, keeps its own place in the list. Nothing
        // disappears because a link is missing - a picker that hides an account
        // he owns is worse than one that shows it flat.
        final onScreen = {for (final a in shown) a.id as String: a};

        // A bank whose debit card stands for it is the branch that card hangs
        // from, not something to pick: picking the bank and picking its card
        // would put the same money in the ledger twice. It stays on screen as
        // the account the card belongs to, and only the card is selectable.
        final debitParents = <String>{
          for (final a in widget.accounts)
            if ((a.type as String?) == 'debit' &&
                ((a.linkedAccountId as String?) ?? '').isNotEmpty)
              a.linkedAccountId as String,
        };
        bool branchOnly(dynamic a) =>
            (a.type as String?) == 'bank' &&
            !((a.dontLinkToCard as bool?) ?? false) &&
            debitParents.contains(a.id as String);
        final allIds = {for (final a in widget.accounts) a.id as String: a};
        bool isCard(dynamic a) => cardTypes.contains(a.type as String?);
        bool nests(dynamic a) {
          final parent = a.linkedAccountId as String?;
          return isCard(a) && parent != null && onScreen.containsKey(parent);
        }

        final childrenOf = <String, List<dynamic>>{};
        for (final a in shown.where(nests)) {
          childrenOf.putIfAbsent(a.linkedAccountId as String, () => []).add(a);
        }
        for (final kids in childrenOf.values) {
          kids.sort((a, b) => (a.name as String)
              .toLowerCase()
              .compareTo((b.name as String).toLowerCase()));
        }

        // The plans that bill a card are the instalment entries on that
        // account. A plan whose card is gone still shows, under its own quiet
        // heading, so nothing he is paying for drops out of the list.
        final allPlans = (widget.plans ?? const [])
            .where((p) => (p.recurringType as String?) == 'installment')
            .toList();
        final plansFor = <String, List<dynamic>>{};
        for (final p in allPlans) {
          final card = p.accountId as String?;
          if (card != null && allIds.containsKey(card)) {
            plansFor.putIfAbsent(card, () => []).add(p);
          }
        }
        for (final list in plansFor.values) {
          list.sort((a, b) => (a.name as String)
              .toLowerCase()
              .compareTo((b.name as String).toLowerCase()));
        }
        final orphanPlans = allPlans
            .where((p) => !allIds.containsKey(p.accountId as String?))
            .toList();

        // What the row reads. A card under an account is drawn as that
        // account's card - parent, kind, last four - so a card that inherited
        // its parent's name does not appear as a second row with the same
        // word on it. Any other child keeps its own label after the parent's.
        String drawnName(dynamic a) {
          final parent = a.linkedAccountId as String?;
          if (parent == null || parent.isEmpty) return a.name as String;
          final p = allIds[parent];
          if (p == null) return a.name as String;
          final pn = ((p.name as String?) ?? '').trim();
          if (pn.isEmpty) return a.name as String;
          final t = a.type as String?;
          if (cardTypes.contains(t)) {
            final kind = cardKindLabel(t ?? '');
            final last4 = ((a.cardNumberLast4 as String?) ?? '').trim();
            return last4.isEmpty
                ? '$pn $kind Card'
                : '$pn $kind Card ***$last4';
          }
          return '$pn ${a.name}';
        }

        Widget accountRow(dynamic a, {bool nested = false}) {
          final id = a.id as String;
          final branch = branchOnly(a);
          final inSplit = _amounts.containsKey(id);
          final marked = _marked(id);
          final selected = branch
              ? false
              : (_split ? marked : id == widget.selectedId);
          final color = Color(a.colorValue as int);
          return Padding(
            padding: EdgeInsetsDirectional.only(
                start: nested ? 0 : 0, bottom: nested ? 4 : 6),
            child: GestureDetector(
              key: Key('accountRow_$id'),
              behavior: HitTestBehavior.opaque,
              onTap: branch
                  ? null
                  : () {
                      if (_split) {
                        _toggleSplitRow(id);
                      } else {
                        Navigator.of(context).pop(PickerPick.id(id));
                      }
                    },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                decoration: BoxDecoration(
                  color: branch
                      ? Colors.transparent
                      : (selected
                          ? Ember.tint(Ember.accent, 0.12)
                          : (nested ? Colors.transparent : Ember.surface)),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: branch
                          ? Colors.transparent
                          : (nested
                              ? Colors.transparent
                              : (selected ? Ember.accent : Ember.line))),
                ),
                child: Row(
                  children: [
                    // The shape says the type, the colour still says which
                    // account it is: a dot told him nothing about either.
                    Icon(
                      accountTypeIcon(a.type as String?),
                      size: 16,
                      color: color,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        drawnName(a),
                        style: TextStyle(
                          color: branch ? Ember.muted : Ember.text,
                          fontSize: branch ? 14 : 15.5,
                          fontWeight:
                              branch ? FontWeight.w700 : FontWeight.w700,
                        ),
                      ),
                    ),
                    if (inSplit)
                      _amountField(id, _amounts[id]!)
                    else if (selected)
                      const Icon(Icons.check_rounded,
                          size: 20, color: Ember.accent),
                  ],
                ),
              ),
            ),
          );
        }

        Widget planRow(dynamic card, dynamic p) {
          final planKey = p.id as String;
          final chosen = widget.planId == planKey;
          final sub = widget.planSubtitle?.call(p);
          final subText = sub;
          return GestureDetector(
            key: Key('planRow_$planKey'),
            behavior: HitTestBehavior.opaque,
            onTap: () {
              AppHaptics.tap(context, HapticStrength.selection);
              Navigator.of(context).pop(
                  PickerPick.id(card.id as String, planId: planKey));
            },
            child: Container(
              margin: const EdgeInsets.only(top: 4),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color:
                    chosen ? Ember.tint(Ember.accent, 0.12) : Ember.surfaceSunken,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: chosen ? Ember.accent : Ember.line),
              ),
              child: Row(
                children: [
                  const Icon(Icons.receipt_long_rounded,
                      size: 15, color: Ember.faint),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.name as String,
                          style: const TextStyle(
                              color: Ember.text,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600),
                        ),
                        if (subText != null && subText.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: EmberMoney(
                              subText,
                              size: 12.5,
                              color: Ember.muted,
                              weight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (chosen)
                    const Icon(Icons.check_rounded,
                        size: 18, color: Ember.accent),
                ],
              ),
            ),
          );
        }

        /// A card sits inside its account's own panel, and its plans sit inside
        /// the card's, so the three levels read as depth rather than as a flat
        /// list that happens to be indented.
        Widget nestPanel(List<Widget> kids) {
          return Container(
            margin: const EdgeInsetsDirectional.only(start: 16, bottom: 8),
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Ember.surfaceSunken,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Ember.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: kids,
            ),
          );
        }

        Widget cardWithPlans(dynamic card) {
          // Picking an account is not browsing one: a card is a single row
          // here, never a list of the instalments that bill it.
          final kids = const [];
          final row = accountRow(card, nested: true);
          if (kids.isEmpty || _split) {
            return Container(
              margin: const EdgeInsets.only(bottom: 6),
              decoration: BoxDecoration(
                color: Ember.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: card.id == widget.selectedId
                        ? Ember.accent
                        : Ember.line),
              ),
              child: row,
            );
          }
          // The card and the plans that bill it are one block: the plans are
          // sunk inside the card's own panel and indented past its edge, so
          // the eye reads card, then what is being paid off on it, and never
          // mistakes a plan for a sibling of the bank above.
          return Container(
            margin: const EdgeInsets.only(bottom: 6),
            decoration: BoxDecoration(
              color: Ember.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: card.id == widget.selectedId
                      ? Ember.accent
                      : Ember.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                row,
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                      start: 10, end: 6, bottom: 6),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
                    decoration: BoxDecoration(
                      color: Ember.surfaceSunken,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsetsDirectional.only(
                              start: 4, bottom: 2),
                          child: Text(
                            l10n.recurring_installments(
                                Numerals.count(kids.length)),
                            key: Key('planGroup_${card.id}'),
                            style: const TextStyle(
                                color: Ember.faint,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700),
                          ),
                        ),
                        for (final p in kids) planRow(card, p),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        final kinds = [
          ...order.where(groups.containsKey),
          ...groups.keys.where((k) => !order.contains(k)),
        ];
        final items = <Widget>[];
        for (final kind in kinds) {
          final list = groups[kind]!;
          if (list.isEmpty) continue;
          list.sort((a, b) => (a.name as String)
              .toLowerCase()
              .compareTo((b.name as String).toLowerCase()));
          // A heading with nothing under it reads as an empty group: the
          // accounts it would have held are already inside the branch above.
          if (list.every(nests)) continue;
          final header = headerFor(kind);
          if (header.isNotEmpty) {
            items.add(Padding(
              padding: EdgeInsetsDirectional.only(
                  start: 6, top: items.isEmpty ? 0 : 12, bottom: 6),
              child: Text(
                header,
                key: Key('acctGroup_$kind'),
                style: const TextStyle(
                    color: Ember.faint,
                    fontSize: 11,
                    fontWeight: FontWeight.w700),
              ),
            ));
          }
          for (final a in list) {
            if (nests(a)) continue;
            final kids = childrenOf[a.id as String];
            if (kids == null || kids.isEmpty) {
              items.add(accountRow(a));
            } else {
              items.add(accountRow(a));
              items.add(nestPanel([
                for (final c in kids) cardWithPlans(c),
              ]));
            }
          }
        }
        if (orphanPlans.isNotEmpty && !_split) {
          items.add(Padding(
            padding: const EdgeInsetsDirectional.only(
                start: 6, top: 12, bottom: 6),
            child: Text(
              l10n.recurring_installments(
                  Numerals.count(orphanPlans.length)),
              key: const Key('acctGroup_orphanPlans'),
              style: const TextStyle(
                  color: Ember.faint,
                  fontSize: 11,
                  fontWeight: FontWeight.w700),
            ),
          ));
          for (final p in orphanPlans) {
            final planKey = p.id as String;
            final sub = widget.planSubtitle?.call(p);
            final subText = sub;
            items.add(Container(
              key: Key('planRow_$planKey'),
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: Ember.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Ember.line),
              ),
              child: Row(
                children: [
                  const Icon(Icons.receipt_long_rounded,
                      size: 15, color: Ember.faint),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      p.name as String,
                      style: const TextStyle(
                          color: Ember.muted,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                  if (subText != null && subText.isNotEmpty)
                    EmberMoney(
                      subText,
                      size: 11.5,
                      color: Ember.faint,
                      weight: FontWeight.w600,
                    ),
                ],
              ),
            ));
          }
        }

        return ListView(
          shrinkWrap: true,
          children: items,
        );
      },
    );
  }
}

/// The two ways through a picker, at the top of the sheet, with the button
/// that finishes beside them.
Widget pickerModeRow(
  BuildContext context,
  AppLocalizations l10n, {
  required bool multiple,
  required VoidCallback onMultiple,
  required VoidCallback onSingle,
  required bool canFinish,
  required VoidCallback onDone,
}) {
  return Padding(
    padding: const EdgeInsetsDirectional.only(start: 6, bottom: 8),
    child: Row(
      children: [
        EmberPill(
          key: const Key('pickerModeMultiple'),
          label: l10n.picker_modeMultiple,
          selected: multiple,
          compact: true,
          plain: true,
          onTap: onMultiple,
        ),
        const SizedBox(width: 8),
        EmberPill(
          key: const Key('pickerModeSingle'),
          label: l10n.picker_modeSingle,
          selected: !multiple,
          compact: true,
          plain: true,
          onTap: onSingle,
        ),
        const Spacer(),
        if (multiple)
          EmberPill(
            key: const Key('pickerSplitDone'),
            label: l10n.picker_done,
            icon: Icons.check_rounded,
            selected: canFinish,
            onTap: canFinish ? onDone : null,
          ),
      ],
    ),
  );
}

/// The quiet running figure under the mode row: what is still unallocated.
Widget pickerLeftLine(
  AppLocalizations l10n,
  String text, {
  required bool over,
}) {
  return Padding(
    padding: const EdgeInsetsDirectional.only(start: 6, bottom: 8),
    child: Row(
      children: [
        Text(
          l10n.picker_leftShort,
          style: const TextStyle(
              color: Ember.faint, fontSize: 11, fontWeight: FontWeight.w600),
        ),
        const SizedBox(width: 6),
        Text(
          text,
          key: const Key('pickerSplitLeft'),
          style: TextStyle(
              color: over ? Ember.accentSoft : Ember.muted,
              fontSize: 11.5,
              fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}

/// The small popup a subcategory opens: one amount, typed, finished.
Future<double?> showEmberAmountSheet(
  BuildContext context, {
  required String title,
  double? initial,
  String? currency,
}) {
  final ctrl = TextEditingController(
      text: initial == null || initial == 0 ? '' : emberAmountText(initial));
  return showGlassSheet<double>(
    context,
    builder: (ctx) {
      final l10n = AppLocalizations.of(ctx)!;
      return EmberPage(
        ground: false,
        glow: false,
        child: Container(
          decoration: glassDecoration(base: Ember.surfaceSunken),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Ember.lineStrong,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text(title,
                  style: const TextStyle(
                      color: Ember.text,
                      fontSize: 16,
                      fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              TextField(
                key: const Key('pickerAmountField'),
                controller: ctrl,
                autofocus: true,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(
                    color: Ember.text, fontSize: 20, fontWeight: FontWeight.w800),
                cursorColor: Ember.accent,
                decoration: InputDecoration(
                  hintText: l10n.picker_amount,
                  hintStyle: const TextStyle(color: Ember.faint),
                  suffixText: currency,
                  suffixStyle: const TextStyle(color: Ember.muted, fontSize: 12),
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Ember.line)),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide:
                          const BorderSide(color: Ember.accent, width: 1.6)),
                ),
              ),
              const SizedBox(height: 14),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: EmberPill(
                  key: const Key('pickerAmountDone'),
                  label: l10n.picker_done,
                  icon: Icons.check_rounded,
                  selected: true,
                  onTap: () {
                    final v = emberParseAmount(ctrl.text);
                    Navigator.of(ctx).pop(v);
                  },
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// The line a split sheet finishes on: what is left to allocate, the way back
/// to a plain pick, and the button that hands the split back to the form. It
/// lives inside the sheet, so nothing closes and no other screen opens.
Widget splitSheetFooter(
  BuildContext context,
  AppLocalizations l10n,
  double left,
  String Function(double value) fmt,
  bool ready,
  VoidCallback onDone,
  VoidCallback onBack,
) {
  final over = left < -0.01;
  return Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.picker_leftToAllocate,
              style: const TextStyle(
                  color: Ember.muted,
                  fontSize: 11,
                  fontWeight: FontWeight.w600),
            ),
            Text(
              fmt(over ? -left : left),
              key: const Key('pickerSplitLeft'),
              style: TextStyle(
                color: over ? Ember.danger : Ember.text,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
      TextButton(
        key: const Key('pickerSplitBack'),
        onPressed: onBack,
        child: Text(l10n.picker_backToPick,
            style: const TextStyle(color: Ember.muted, fontSize: 12)),
      ),
      EmberPill(
        key: const Key('pickerSplitDone'),
        label: l10n.picker_applySplit,
        icon: Icons.check_rounded,
        selected: ready,
        accent: Ember.accent,
        onTap: ready ? onDone : null,
      ),
    ],
  );
}

/// A frosted, rounded card used for the keypad tray.
class EmberTray extends StatelessWidget {
  final Widget child;
  const EmberTray({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          decoration: const BoxDecoration(
            color: Color(0xF0070506),
            border: Border(top: BorderSide(color: Ember.line)),
          ),
          child: child,
        ),
      ),
    );
  }
}


/// A day and a time written as one phrase in the language the app is in, so
/// a mirrored layout never reorders its parts. Arabic months and the ص/م
/// marker are spelled here rather than through intl's locale data, and the
/// digits stay the Latin ones the rest of the app uses.
String emberDateTime(
  DateTime when,
  String localeName, {
  bool withWeekday = false,
}) {
  final isArabic = localeName.toLowerCase().startsWith('ar');
  final hour12 = when.hour % 12 == 0 ? 12 : when.hour % 12;
  final minute = when.minute.toString().padLeft(2, '0');
  final time = isArabic
      ? '$hour12:$minute ${when.hour < 12 ? 'ص' : 'م'}'
      : AppDate('h:mm a').format(when);
  if (isArabic) {
    const months = [
      'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
      'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
    ];
    const weekdays = [
      'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس',
      'الجمعة', 'السبت', 'الأحد',
    ];
    final day = Numerals.digits(
        '${when.day} ${months[when.month - 1]} ${when.year}');
    final weekday = weekdays[when.weekday - 1];
    return withWeekday
        ? '$weekday، $day · ${Numerals.digits(time)}'
        : '$day · ${Numerals.digits(time)}';
  }
  // The same long form the rest of the app writes: the weekday spelled out,
  // the month named, the day unpadded. "Sat, 19 Dec 2026" was a third shape.
  final day = withWeekday
      ? AppDate('EEEE, d MMMM yyyy').format(when)
      : AppDate('d MMMM yyyy').format(when);
  return '$day · $time';
}

/// The same phrase without the year, for a row that has less width.
/// Day and month only, in the same shape [emberDateTimeShort] uses.
/// A whole date with its year, spelled in the language the app is in: the
/// month is named in Arabic rather than left Latin on an Arabic page, and the
/// day stays in front of it instead of being carried to the end of the line by
/// bidi. English keeps the shape the app already writes, and [pattern] is how
/// a caller asks for the long month.
///
/// The locale is a parameter, not the global `Intl.defaultLocale`: a ledger
/// header and the row under it have to read the same language even if the two
/// are built at different moments.
String emberDateLong(DateTime when, String localeName,
    {String pattern = 'd MMM yyyy'}) {
  final isArabic = localeName.toLowerCase().startsWith('ar');
  if (!isArabic) return AppDate(pattern).format(when);
  const months = [
    'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
    'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
  ];
  return Numerals.digits(
      '${when.day} ${months[when.month - 1]} ${when.year}');
}

/// A day header: "Tuesday, 22 December" or "الثلاثاء، ٢٢ ديسمبر".
///
/// The weekday is the app's word like the month is, and the figures are the
/// app's numeral set, so a header cannot read English on an Arabic screen or
/// write Latin digits above Arabic-Indic amounts. The locale is a parameter for
/// the same reason it is on [emberDateLong]: the header is told the language of
/// the screen it sits on, not the language of whatever loaded last.
String emberWeekdayDate(DateTime when, String localeName) {
  final isArabic = localeName.toLowerCase().startsWith('ar');
  if (!isArabic) return AppDate('EEEE, d MMMM', 'en').format(when);
  const weekdays = [
    'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد',
  ];
  const months = [
    'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
    'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
  ];
  return Numerals.digits(
      '${weekdays[when.weekday - 1]}، ${when.day} ${months[when.month - 1]}');
}

String emberDateOnlyShort(DateTime when, String localeName) {
  // One shape in both languages: the day and the short month, "22 Dec" and
  // "٢٢ ديسمبر". The Arabic side used to print "٢٢/١٢" and the same field read
  // two different ways depending on the language of the screen.
  return AppDate('d MMM', localeName).format(when);
}

String emberDateTimeShort(DateTime when, String localeName) {
  final isArabic = localeName.toLowerCase().startsWith('ar');
  final hour12 = when.hour % 12 == 0 ? 12 : when.hour % 12;
  final minute = when.minute.toString().padLeft(2, '0');
  final time = isArabic
      ? '$hour12:$minute ${when.hour < 12 ? 'ص' : 'م'}'
      : AppDate('h:mm a').format(when);
  if (isArabic) {
    // The month is the app's word; the digits are the app's numeral set, the
    // same one the amount beside this date is written in. Writing Latin digits
    // here whatever the set was left one row disagreeing with itself: an
    // Arabic-Indic amount next to a Latin day.
    const months = [
      'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
      'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
    ];
    return Numerals.digits('${when.day} ${months[when.month - 1]} · $time');
  }
  return '${AppDate('d MMM').format(when)} · $time';
}

/// How much of an amount is the point of the screen.
///
/// [plain] is the default and what every row, list, chip, sub-line, tile and
/// total uses: one size, one weight, nothing dimmed. [hero] is only for the
/// one big number a card or screen is built around - the entry amount, safe to
/// spend, net worth, the day headline and the month projected balance - and
/// draws the fraction beside the integer smaller and dimmer. It is not for
/// every headline: an account's own balance, the Home accounts total and the
/// goals total print one figure at one size and colour, because on a small
/// card the shrunken fraction reads badly (D-003).
enum EmberMoneyVariant { plain, hero }

/// A formatted amount drawn the way [EmberAmountDisplay] draws the entry's
/// figure: the integer at the row's own size, the fraction beside it smaller
/// and dimmer, the currency with them. Every amount the app prints goes
/// through this or through the entry display, so a plan row, a transaction row
/// and a total read as the same figure instead of three treatments.
/// Arabic-Indic digits, which draw a zero as a dot.
final RegExp _arabicDigits = RegExp(r'[\u0660-\u0669]');

/// The action button on a sheet: the app's own accent, in both languages, so
/// the sheet belongs to the page behind it rather than to the theme's default
/// primary. One style for every sheet that saves, applies or confirms.
ButtonStyle sheetActionStyle({Color? background, Color? foreground}) =>
    FilledButton.styleFrom(
      backgroundColor: background ?? Ember.saveExpense,
      foregroundColor: foreground ?? Ember.saveText,
      minimumSize: const Size.fromHeight(46),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    );

class EmberMoney extends StatelessWidget {
  /// The app's own formatted amount, as [formatAmount] writes it:
  /// "2,480.00 EGP", "٢,٤٨٠.٠٠ ج.م", "-1,234.56 EGP".
  ///
  /// The separators are the ASCII comma and period in both languages, per the
  /// ruling recorded in Numerals: the Arabic marks U+066C and U+066B were
  /// tried and dropped. An example written with them here is how the next
  /// person comes to build a second formatter.
  final String text;
  final double size;

  /// Null means the colour of the text around it, so a figure dropped into a
  /// row or a tile keeps the colour that row already chose.
  final Color? color;
  final FontWeight weight;

  /// A figure that is the whole of a centred line needs to say so; the rest
  /// take the alignment of the line they sit on.
  final TextAlign? textAlign;

  /// [EmberMoneyVariant.plain] unless this figure is the one big number its
  /// card is built around. See [EmberMoneyVariant].
  final EmberMoneyVariant variant;

  const EmberMoney(
    this.text, {
    super.key,
    this.size = 14,
    this.color,
    this.weight = FontWeight.w700,
    this.variant = EmberMoneyVariant.plain,
    this.textAlign,
  });

  @override
  Widget build(BuildContext context) {
    final raw = text.trim();
    // The run is two pieces - the figure and its unit - and which one comes
    // first is the builder's business, not this widget's: Arabic puts the unit
    // on the left, English on the right. So the pieces are found by what they
    // are (the one with digits is the figure), and the spans are laid out in
    // the order the builder wrote them, which is the order the renderer
    // measured. A sign stays with the figure it belongs to.
    final cut = raw.lastIndexOf(' ');
    var figure = cut < 0 ? raw : raw.substring(0, cut);
    var unit = cut < 0 ? '' : raw.substring(cut + 1);
    final hasDigits = RegExp(r'[0-9\u0660-\u0669]');
    final unitFirst = cut >= 0 && !hasDigits.hasMatch(figure);
    if (unitFirst) {
      final swap = figure;
      figure = unit;
      unit = swap;
    }
    final dot = figure.lastIndexOf('.');
    final whole = dot < 0 ? figure : figure.substring(0, dot);
    final frac = dot < 0 ? '' : figure.substring(dot);
    // No tabular figures here: the row gives the amount a fixed column, and
    // fixed-width digits are wider than the shaped ones, which is what pushed
    // the Arabic amount into an ellipsis. Every row draws the figure the same
    // way, so the column still reads as a column.
    const List<FontFeature> figureFeatures = [];
    final hero = variant == EmberMoneyVariant.hero;
    final base = color ??
        DefaultTextStyle.of(context).style.color ??
        Ember.text;
    final figureSpans = <InlineSpan>[
        TextSpan(
            text: whole,
            style: TextStyle(
                color: base,
                fontSize: size,
                fontWeight: weight,
                height: 1.0,
                fontFeatures: figureFeatures)),
        if (frac.isNotEmpty)
          TextSpan(
              text: frac,
              style: TextStyle(
                  // Only a hero figure dims its fraction. Everywhere else the
                  // amount is one figure: one size, one weight, one colour.
                  color: hero ? base.withValues(alpha: 0.62) : base,
                  // In Arabic-Indic numerals the zero is a dot, so a
                  // shrunken ".00" reads as an ellipsis and the figure looks
                  // cut off. There the fraction keeps the figure's size and
                  // only dims; elsewhere it stays smaller as well.
                  fontSize: hero && !_arabicDigits.hasMatch(frac)
                      ? size * 0.72
                      : size,
                  fontWeight: weight,
                  height: 1.0,
                  fontFeatures: figureFeatures)),
    ];
    final unitSpan = TextSpan(
        text: unit,
        style: TextStyle(
            color: base.withValues(alpha: 0.8),
            fontSize: size,
            fontWeight: weight,
            height: 1.0));
    return Text.rich(
      TextSpan(children: unit.isEmpty
          ? figureSpans
          : (unitFirst
              ? <InlineSpan>[
                  unitSpan,
                  const TextSpan(text: ' '),
                  ...figureSpans
                ]
              : <InlineSpan>[
                  ...figureSpans,
                  const TextSpan(text: ' '),
                  unitSpan
                ])),
      textAlign: textAlign,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

/// The amount as the mockup writes it: the whole figure at full size, the
/// decimals beside it smaller and dimmer, the unit after them in the
/// direction's colour. Starting at the leading edge, so it opens from the
/// left in English and from the right in Arabic.
class EmberAmountDisplay extends StatelessWidget {
  final String text;
  final String currency;
  final Color accent;
  final Color wholeColor;
  final double size;
  final String? errorText;
  final String? helperText;

  /// Opens the currency picker when the unit itself is tapped.
  final VoidCallback? onCurrencyTap;

  /// [EmberMoneyVariant.plain] unless this figure is the headline of its
  /// screen - the amount he is typing on the entry screen is.
  final EmberMoneyVariant variant;

  const EmberAmountDisplay({
    super.key,
    required this.text,
    required this.currency,
    required this.accent,
    this.wholeColor = Ember.text,
    this.size = 46,
    this.errorText,
    this.helperText,
    this.onCurrencyTap,
    this.variant = EmberMoneyVariant.plain,
  });

  @override
  Widget build(BuildContext context) {
    final raw = text.trim();
    // An expression ("800 + 50") is shown as typed; only a plain figure gets
    // the quiet decimals, because splitting an expression would misread it.
    final isExpression = RegExp(r'[+\-×÷%]').hasMatch(raw);
    String whole = raw;
    String fraction = '';
    if (!isExpression) {
      final digits = raw.replaceAll(',', '');
      final dot = digits.indexOf('.');
      if (dot < 0) {
        whole = raw;
        fraction = '.00';
      } else {
        final wholePart = raw.substring(0, raw.indexOf('.'));
        var frac = raw.substring(raw.indexOf('.') + 1);
        if (frac.isEmpty) frac = '00';
        if (frac.length == 1) frac = '${frac}0';
        whole = wholePart;
        fraction = '.$frac';
      }
    }
    final isRtl = Directionality.of(context) == ui.TextDirection.rtl;
    // Arabic-Indic digits are drawn from the Arabic family, whose figures sit
    // smaller in the same point size: measured at 80px tall against the Latin
    // figure's 106 at the same 48pt. Scaling them up keeps the number the size
    // he settled on instead of quietly shrinking it.
    final figureSize = Numerals.arabicIndic ? size * 1.33 : size;
    final empty = whole.isEmpty || whole == '0' && fraction == '.00';
    final wholeStyle = TextStyle(
      color: empty ? Ember.faint : wholeColor,
      fontSize: figureSize,
      fontWeight: FontWeight.w800,
      letterSpacing: -1.5,
      height: 1.0,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final hero = variant == EmberMoneyVariant.hero;
    final fractionStyle = TextStyle(
      color: empty ? Ember.faint : Ember.faint.withValues(alpha: 0.75),
      // Only a hero headline splits its figure. Anywhere else the amount is
      // one size and one weight, so the decimals sit with the rest of it.
      // In Arabic-Indic numerals the zero is a dot, so a shrunken ".00"
      // reads as an ellipsis: there the hero fraction keeps its size and
      // only dims.
      fontSize: hero && !Numerals.arabicIndic
          ? figureSize * 0.52
          : figureSize,
      fontWeight: FontWeight.w800,
      height: 1.0,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    final wholeText = Flexible(
      child: Directionality(
        textDirection: ui.TextDirection.ltr,
        child: Text(
          whole.isEmpty ? Numerals.digits('0') : Numerals.digits(whole),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: wholeStyle,
        ),
      ),
    );
    final fractionText = Directionality(
      textDirection: ui.TextDirection.ltr,
      child: Text(Numerals.figure(fraction), style: fractionStyle),
    );

    // The whole number and its dimmed zeros share a baseline, so the run
    // reads as one figure whatever the page direction is.
    // The figure's parts are a number, and a number reads left to right in
    // both languages: without this the page's direction put the dimmed decimals
    // on the far side of the integer, so an Arabic row showed "٠٠. ١٬٨٤٠" and
    // the fraction read as a fragment of another figure.
    final figureRun = Row(
      mainAxisSize: MainAxisSize.min,
      textDirection: ui.TextDirection.ltr,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        wholeText,
        if (fraction.isNotEmpty) fractionText,
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // The figure block reads the way the page does. In Arabic the unit
        // sits at the far left and the figure is one glued run that ends at
        // the card's right edge: 800, then the dimmed zeros. English keeps
        // 800 .00 EGP with the unit at the right. Both keep the digits in
        // their own left-to-right order, so ".00" never jumps to the wrong
        // side of the zeros.
        //
        // The unit sits on the same baseline as the dimmed decimals in both
        // languages: it belongs to the figure's line, not to the middle of it.
        Directionality(
          textDirection: ui.TextDirection.ltr,
          // Arabic-Indic digits are drawn a third larger (their glyphs sit
          // smaller in the same point size), so a figure and its unit can be
          // wider than the card. It shrinks to fit rather than overflowing.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: isRtl
                ? [
                    _currencyTarget(currency, accent, size, onCurrencyTap),
                    const SizedBox(width: 6),
                    figureRun,
                  ]
                : [
                    figureRun,
                    const SizedBox(width: 6),
                    _currencyTarget(currency, accent, size, onCurrencyTap),
                  ],
          ),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 4),
          Text(
            errorText!,
            style: const TextStyle(color: Ember.danger, fontSize: 12),
          ),
        ] else if (helperText != null) ...[
          const SizedBox(height: 4),
          Text(
            helperText!,
            style: const TextStyle(color: Ember.muted, fontSize: 12),
          ),
        ],
      ],
    );
  }
}


/// The unit itself is the target: tapping the word opens the currency
/// picker. It carries no arrow, and the padding gives it a hit area tall
/// enough to land on without moving it on the card.
Widget _currencyTarget(
    String currency, Color accent, double size, VoidCallback? onTap) {
  return GestureDetector(
    key: const Key('entryCurrencyTap'),
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(
        currency,
        style: TextStyle(
          color: accent,
          fontSize: size * 0.32,
          fontWeight: FontWeight.w800,
          height: 1.0,
        ),
      ),
    ),
  );
}

/// The unit as a person reads it: Arabic spells the Egyptian pound out, the
/// rest stay the code the app shows everywhere else.
String emberCurrencyLabel(String code, String localeName) {
  if (code.toUpperCase() == 'EGP' && localeName.toLowerCase().startsWith('ar')) {
    return 'جنيه مصري';
  }
  return code;
}

/// The floating card every pop-up in this batch uses: inset from the edges,
/// all four corners rounded, the content's own height at rest, taller when the
/// header is dragged up, and a drag down past the bottom closes it. The whole
/// header is the drag target so the list's own scrolling never swallows it.
class EmberFloatCard extends StatefulWidget {
  final Widget header;
  final List<Widget> children;
  const EmberFloatCard({
    super.key,
    required this.header,
    required this.children,
  });

  @override
  State<EmberFloatCard> createState() => _EmberFloatCardState();
}

class _EmberFloatCardState extends State<EmberFloatCard> {
  bool _tall = false;

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.of(context).size;
    return Material(
      type: MaterialType.transparency,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            height: _tall ? screen.height * 0.82 : null,
            constraints: BoxConstraints(
              maxHeight: screen.height * 0.82,
              minHeight: 96,
            ),
            decoration: BoxDecoration(
              color: Ember.surfaceSunken,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: Ember.line),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x66000000),
                  blurRadius: 30,
                  spreadRadius: -6,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: _tall ? MainAxisSize.max : MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GestureDetector(
                  key: const Key('popupHeader'),
                  behavior: HitTestBehavior.opaque,
                  onVerticalDragEnd: (d) {
                    final v = d.primaryVelocity ?? 0;
                    if (v < -50) {
                      setState(() => _tall = true);
                    } else if (v > 50) {
                      if (_tall) {
                        setState(() => _tall = false);
                      } else {
                        Navigator.of(context).maybePop();
                      }
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                    child: widget.header,
                  ),
                ),
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: widget.children,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The system's plain surface: the black card every block sits on. One place
/// decides its colour, its radius and its border, so a screen cannot draw a
/// near-copy of it with a slightly different tint.
class EmberSurface extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double radius;

  /// A tint under the surface, for a block whose subject has its own colour.
  final Color? tint;

  const EmberSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.margin,
    this.radius = 18,
    this.tint,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: tint == null ? Ember.surface : Ember.tint(tint!, 0.10),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
            color: tint == null ? Ember.lineStrong : Ember.tint(tint!, 0.35)),
      ),
      child: child,
    );
  }
}

/// A figure on a tile of its own colour: the number a block is about, with the
/// words that say what it is. This is the small form of the entry screen's
/// amount card, and the same idea: the colour belongs to the figure.
class EmberAmountTile extends StatelessWidget {
  /// What the figure is. Null when the line above already says it - a month
  /// title over its own total, for instance - so the same words are not
  /// printed twice.
  final String? label;
  final String amount;
  final Color color;
  final double size;

  /// The words under the figure, when the figure alone would be a number
  /// without a meaning.
  final String? caption;

  const EmberAmountTile({
    super.key,
    this.label,
    required this.amount,
    required this.color,
    this.size = 16,
    this.caption,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 11),
      decoration: BoxDecoration(
        color: Ember.tint(color, 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Ember.tint(color, 0.38)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (label != null) ...[
            Text(
              label!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: Ember.muted),
            ),
            const SizedBox(height: 4),
          ],
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: EmberMoney(amount, size: size, weight: FontWeight.w800, color: color),
          ),
          if (caption != null) ...[
            const SizedBox(height: 2),
            // Two lines: a caption that names its figure ("Overdue, you owe
            // 1,200.00") does not fit across a third of the row, and an
            // ellipsis there cuts the number the caption exists to show.
            Text(caption!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 10.5, color: Ember.muted)),
          ],
        ],
      ),
    );
  }
}

/// The empty state, in the system's words: the icon in a well of the screen's
/// colour, what is missing, and what to do about it.
class EmberEmptyState extends StatelessWidget {
  /// True when the state sits under a heading on a page rather than filling a
  /// list: it takes only its own height instead of centring in the space.
  final bool compact;
  final IconData icon;
  final String message;
  final String? subMessage;
  final Widget? action;
  final Color accent;

  const EmberEmptyState({
    super.key,
    required this.icon,
    this.compact = false,
    required this.message,
    this.subMessage,
    this.action,
    this.accent = Ember.accent,
  });

  @override
  Widget build(BuildContext context) {
    final body = Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Ember.tint(accent, 0.10),
                border: Border.all(color: Ember.tint(accent, 0.22)),
              ),
              child: Icon(icon, size: 38, color: accent),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: Ember.text,
                  fontSize: 16,
                  fontWeight: FontWeight.w700),
            ),
            if (subMessage != null) ...[
              const SizedBox(height: 6),
              Text(
                subMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Ember.muted, fontSize: 12.5, height: 1.35),
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: 16),
              action!,
            ],
          ],
        ),
      );
    return compact ? body : Center(child: body);
  }
}
