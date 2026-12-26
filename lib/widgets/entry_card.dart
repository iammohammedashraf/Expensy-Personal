// One entry card, for every entry form.
//
// He ruled it on Dec 22: "one entry card for every entry form". The card is
// the frame, not the fields: a title, the figure the form is about at the top
// when it has one, the fields as rows that each open their own editor, and one
// action under them. What a form collects stays its own - a budget asks for a
// category and a period, a wish asks for a priority - but it asks on the same
// card, in the same order, with the same amount at the top.
//
// The rules the card carries, so a form cannot forget them:
// - The amount is the hero: full size, quiet decimals, the unit after it.
// - Every field is a row: a label on the leading side, the value on the
//   trailing side, one chevron, and the tap opens the editor. A row never
//   carries a bare text box: the box belongs in the small sheet, where the
//   caret is visible and the keyboard has room (his typing-indicator rule).
// - One action, at the bottom, pinned under the scroll so it cannot fall off
//   a phone screen behind the keypad.
// - The card sits on the glass sheet (showGlassSheet + SheetShell), so its
//   background is the blurred page and its edges blend into it.

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/ember.dart';
import '../theme/glass.dart';
import 'shared_widgets.dart';

/// The frame. Every entry form draws its contents through this widget.
class EntryCard extends StatefulWidget {
  /// The form's name, at the top of the card.
  final String title;

  /// A control on the title line - the delete action on an edit, today.
  final Widget? titleAction;

  /// The figure the form is about, drawn as the hero. Null for a form that
  /// collects no amount (a name, a date, a colour).
  final Widget? hero;

  /// Pinned above the scroll: the figure and the line under it stay put while
  /// the fields beneath are filled in. When set, the card's title moves into
  /// the pinned strip with it, so the sheet does not open with its title
  /// scrolled under its own answer.
  final Widget? pinnedTop;

  /// Sits directly under the hero, before the fields: the choice that says
  /// what kind of record this is, the way the entry screen's three type pills
  /// sit under its tabs.
  final List<Widget> underHero;

  /// The fields, in order. Each is an [EmberRow] (or an [EntryTextRow], which
  /// builds one) and the group draws the hairlines between them.
  final List<Widget> rows;

  /// Controls that are not rows: the pill choices, a preview, the squares.
  final List<Widget> extras;

  /// The keypad, when the form types a figure. Under the rows, above the
  /// action, so the amount and the keys are never on different screens.
  final Widget? keypad;

  final String saveLabel;
  final VoidCallback? onSave;

  /// The key a test (or the harness) finds the action by.
  final Key? saveKey;

  final Color saveColor;
  final Color saveLabelColor;

  /// Whether the action stays pinned under the scroll. True everywhere the
  /// form can grow past a phone: the budget form already had to pin it.
  final bool pinnedSave;

  const EntryCard({
    super.key,
    required this.title,
    this.titleAction,
    this.hero,
    this.pinnedTop,
    this.underHero = const <Widget>[],
    this.rows = const <Widget>[],
    this.extras = const <Widget>[],
    this.keypad,
    required this.saveLabel,
    this.onSave,
    this.saveKey,
    this.saveColor = Ember.saveExpense,
    this.saveLabelColor = Ember.text,
    this.pinnedSave = true,
  });

  @override
  State<EntryCard> createState() => _EntryCardState();
}

class _EntryCardState extends State<EntryCard> {
  /// How tall the pinned strip turned out to be. The scroll gets that much
  /// padding under its last row, so no form can end with a control sitting
  /// under the action - the wishlist's priority pills did, and the fix belongs
  /// in the card rather than in each of the eighteen forms still to come.
  double _pinnedInset = 0;
  final GlobalKey _pinnedKey = GlobalKey();

  void _measurePinned() {
    final box = _pinnedKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final h = box.size.height;
    if ((h - _pinnedInset).abs() > 0.5 && mounted) {
      setState(() => _pinnedInset = h);
    }
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _measurePinned());
    final action = EmberSaveButton(
      key: widget.saveKey,
      label: widget.saveLabel,
      onPressed: widget.onSave,
      color: widget.saveColor,
      labelColor: widget.saveLabelColor,
      radius: 22,
    );
    // The keypad and the action live under the scroll, not inside it: a keypad
    // that scrolls loses its last row under the action, which is the one thing
    // on this card he would see first. The entry screen has always pinned both
    // this way, and the card does the same.
    final pinned = <Widget>[];
    if (widget.keypad != null) {
      pinned.add(widget.keypad!);
      pinned.add(const SizedBox(height: 10));
    }
    final pinAction = widget.pinnedSave || widget.keypad != null;
    if (pinAction) pinned.add(action);

    final pinTop = widget.pinnedTop;
    final titleRow = Row(
      children: [
        Expanded(
          child: Text(
            widget.title,
            style: const TextStyle(
              color: Ember.text,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        if (widget.titleAction != null) widget.titleAction!,
      ],
    );
    return SheetShell(
      showHandle: true,
      pinnedTop: pinTop == null
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [titleRow, const SizedBox(height: 14), pinTop],
            ),
      // Taller than a plain sheet: the card carries a hero, the rows, the
      // keypad and the action, and a phone should not have to scroll to see
      // the pills that belong to the field above them.
      maxHeightFactor: 0.94,
      // A card whose fields run past the viewport ends under the action; the
      // fade says there is more instead of cutting a row of swatches in half.
      fadeAtRest: true,
      // One continuous card: no rule between the fields and the action.
      pinnedDivider: false,
      pinnedBottom: pinned.isEmpty
          ? null
          : Column(
              key: _pinnedKey,
              mainAxisSize: MainAxisSize.min,
              children: pinned,
            ),
      children: [
        if (pinTop == null) titleRow,
        if (widget.hero != null) ...[
          const SizedBox(height: 14),
          widget.hero!,
        ],
        if (widget.underHero.isNotEmpty) ...[
          const SizedBox(height: 12),
          ...widget.underHero,
        ],
        if (widget.rows.isNotEmpty) ...[
          const SizedBox(height: 14),
          EmberGroup(children: widget.rows),
        ],
        if (widget.extras.isNotEmpty) ...[
          const SizedBox(height: 14),
          ...widget.extras,
        ],
        // The scroll ends a little above the action: scrolled to the bottom,
        // the last control used to sit flush against the strip and read as a
        // row cut in half - the colour swatches in the person editor.
        if (pinAction) const SizedBox(height: 10),
        // The pinned strip sits under the scroll, not over it, so the scroll
        // needs no room reserved for it: a short card that reserved it showed
        // a blank band the height of the keypad between its last row and the
        // keypad.

        if (!pinAction) ...[
          const SizedBox(height: 18),
          action,
        ],
      ],
    );
  }
}

/// The figure the form is about, at the top of the card.
///
/// The same object the transaction entry has drawn since Ember: the type or
/// the thing the figure belongs to above it, the number at full size with its
/// decimals quiet, and one line under it that says when - or what it applies
/// to. Tapping the number opens the keypad; tapping the line under it opens
/// whatever the form uses to change it.
class EntryAmountHero extends StatelessWidget {
  final TextEditingController controller;

  /// The unit as the card writes it: "EGP", or "جنيه مصري" in Arabic.
  final String currencyLabel;

  /// What the figure is, on the line above it.
  final String eyebrow;

  /// The line under the figure. Empty draws no line.
  final String? meta;

  final Color accent;
  final Color dotColor;
  final String? errorText;
  final String? helperText;
  final VoidCallback onTapAmount;
  final VoidCallback? onTapMeta;

  /// Opens the currency picker when the unit itself is tapped.
  final VoidCallback? onTapCurrency;

  /// A control at the far end of the top line.
  final Widget? corner;

  /// The line under the amount, inside the card: a fee chip, say.
  final Widget? underAmount;

  final double size;

  const EntryAmountHero({
    super.key,
    required this.controller,
    required this.currencyLabel,
    required this.eyebrow,
    required this.accent,
    required this.onTapAmount,
    this.meta,
    this.dotColor = Ember.accent,
    this.errorText,
    this.helperText,
    this.onTapMeta,
    this.onTapCurrency,
    this.corner,
    this.underAmount,
    this.size = 42,
  });

  @override
  Widget build(BuildContext context) {
    // The badge beside the figure already says the currency. A caller that
    // seeded its controller from a formatted amount ("1,800.00 EGP") used to
    // print it twice, on this card and on two others before it, so the figure
    // is stripped of the label and of a trailing code here, once, and no card
    // can repeat the bug.
    //
    // This strip is a clean-up, not the guard that stops a formatted amount
    // from printing its currency twice: `moneyAmount` wraps its whole run in
    // U+2066 at the front and U+2069 at the end, so a formatted string ends
    // with the isolate terminator and an endsWith on the label or the code
    // never matches it. The order inside that run differs by script: Latin is
    // figure then unit, and Arabic-Indic puts the unit first so the unit is
    // not dragged between the sign and the digits. Whichever order, the string
    // still ends on U+2069. Seed this hero from the bare figure, never from
    // `formatAmount` or `moneyAmount`, or the badge doubles the unit and this
    // strip will not catch it.
    var figure = controller.text.trim();
    for (final suffix in [currencyLabel, 'EGP', 'USD', 'EUR', 'SAR', 'AED']) {
      if (suffix.isEmpty) continue;
      if (figure.toLowerCase().endsWith(suffix.toLowerCase())) {
        figure = figure.substring(0, figure.length - suffix.length).trim();
      }
    }
    return EmberHero(
      dotColor: dotColor,
      eyebrow: eyebrow,
      accent: accent,
      corner: corner,
      meta: meta ?? '',
      onMetaTap: onTapMeta,
      underAmount: underAmount,
      amount: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTapAmount,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: EmberAmountDisplay(
              variant: EmberMoneyVariant.hero,
              text: figure,
              currency: currencyLabel,
              accent: accent,
              size: size,
              errorText: errorText,
              helperText: helperText,
              onCurrencyTap: onTapCurrency,
            ),
          ),
        ),
      ),
    );
  }
}

/// A field on the card that holds text.
///
/// The row shows what the field holds; the tap opens the one-line sheet, whose
/// field is focused with a visible caret and the keyboard up. An empty field
/// says what it wants in the faint colour, so a row never reads as broken.
class EntryTextRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final TextEditingController controller;

  /// What the row says while the field is empty.
  final String hint;

  /// How many lines the editor gives the field.
  final int maxLines;

  final Color accent;

  /// When the form has been submitted and this field is empty, the row says so
  /// in the danger colour rather than looking untouched.
  final bool showRequiredError;

  final Key? rowKey;
  final ValueChanged<String>? onChanged;

  const EntryTextRow({
    super.key,
    required this.icon,
    required this.label,
    required this.controller,
    required this.hint,
    this.maxLines = 1,
    this.accent = Ember.accent,
    this.showRequiredError = false,
    this.rowKey,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = controller.text.trim();
    final empty = text.isEmpty;
    return EmberRow(
      key: rowKey,
      icon: icon,
      label: label,
      // An empty field draws no value at all: the label owns the row, so a
      // long field name is never cut to make room for a placeholder that says
      // the same thing. The hint belongs in the sheet the tap opens, beside
      // the caret.
      value: empty
          ? (showRequiredError ? l10n.error_required : null)
          : text.replaceAll('\n', ' '),
      valueColor: empty ? Ember.danger : Ember.text,
      accent: accent,
      hugValue: true,
      labelMaxLines: 2,
      onTap: () async {
        final picked = await showEmberTextSheet(
          context,
          title: label,
          initial: controller.text,
          hint: hint,
          maxLines: maxLines,
        );
        if (picked == null) return;
        controller.text = picked;
        onChanged?.call(picked);
      },
    );
  }
}

/// A row that holds a choice the form makes on another sheet or in place.
///
/// It exists so a choice row cannot drift: the label, the value and the
/// chevron are the same as every other row, and an unset choice reads in the
/// faint colour instead of the empty string.
class EntryChoiceRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? value;
  final String placeholder;
  final Color accent;
  final VoidCallback? onTap;
  final Widget? trailing;

  /// The row itself, for a test that has to find this one row.
  final Key? rowKey;

  /// How many lines the value may take. Two by default: a choice's name is
  /// often longer than a figure, and "None (Top-Level ..." says nothing.
  final int valueMaxLines;

  const EntryChoiceRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.placeholder,
    this.accent = Ember.accent,
    this.onTap,
    this.trailing,
    this.rowKey,
    this.valueMaxLines = 2,
  });

  @override
  Widget build(BuildContext context) {
    final empty = value == null || value!.isEmpty;
    return EmberRow(
      key: rowKey,
      icon: icon,
      label: label,
      value: empty ? placeholder : value,
      valueColor: empty ? Ember.faint : Ember.text,
      accent: accent,
      hugValue: true,
      labelMaxLines: 2,
      valueMaxLines: valueMaxLines,
      onTap: onTap,
      trailing: trailing,
    );
  }
}

/// The small choices a form makes in place, as pills on the card.
///
/// A pill is a tap, not a row: the choice is short and belongs beside the
/// field it changes, the way the three entry types sit above the amount.
class EntryPills extends StatelessWidget {
  /// The line above the pills. Null when the pills say it themselves - the
  /// two sides of a record's type need no heading to be read.
  final String? label;
  final List<EntryPillOption> options;
  final Color accent;

  const EntryPills({
    super.key,
    this.label,
    required this.options,
    this.accent = Ember.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null)
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
          child: Text(
            label!,
            style: const TextStyle(
              color: Ember.muted,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
            ),
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in options)
              EmberPill(
                label: option.label,
                icon: option.icon,
                selected: option.selected,
                accent: option.color ?? accent,
                compact: true,
                plain: true,
                onTap: option.onTap,
              ),
          ],
        ),
      ],
    );
  }
}

/// One pill in an [EntryPills] row.
class EntryPillOption {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? color;
  final IconData? icon;

  const EntryPillOption({
    required this.label,
    required this.selected,
    required this.onTap,
    this.color,
    this.icon,
  });
}

/// A short list of choices, on the same glass card every other picker uses.
///
/// A row on an entry card opens its own editor; for a choice with a handful of
/// options that editor is a list, not a keyboard. Returns the value picked, or
/// null when the sheet is dismissed.
Future<T?> showEmberOptionSheet<T>(
  BuildContext context, {
  required String title,
  required List<(String, T)> options,
  T? selected,
}) {
  return showGlassSheet<T>(
    context,
    builder: (ctx) => EmberFloatCard(
      header: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                  color: Ember.text, fontSize: 15, fontWeight: FontWeight.w800),
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.close_rounded, size: 18, color: Ember.faint),
            onPressed: () => Navigator.of(ctx).pop(),
          ),
        ],
      ),
      children: [
        Flexible(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final option in options)
                  EmberRow(
                    icon: option.$2 == selected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_unchecked_rounded,
                    label: option.$1,
                    value: '',
                    accent: Ember.accent,
                    onTap: () => Navigator.of(ctx).pop(option.$2),
                  ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
