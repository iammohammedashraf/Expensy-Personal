// lib/screens/assets_screen.dart
import 'package:flutter/material.dart';
import '../widgets/flash_on_target.dart';
import '../widgets/motion.dart';
import '../utils/snackbar.dart';
import '../l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import '../theme/glass.dart';
import '../widgets/entry_card.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/fintech_components.dart';
import '../widgets/app_numeric_keypad.dart';
import '../utils/haptics.dart';

class AssetsScreen extends StatelessWidget {
  const AssetsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final cs = Theme.of(context).colorScheme;
    final total = app.totalAssetsValue;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.assets_assets, style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: Column(children: [
        // ── Summary card ────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(children: [
            FintechSummaryChip(
              label: l10n.assets_totalAssets,
              value: formatAmount(total, app.settings.currency),
              color: kAssetsColor,
            ),
            const SizedBox(width: 8),
            FintechSummaryChip(
              label: l10n.assets_items,
              value: '${app.assets.length}',
              color: cs.primary,
            ),
          ]),
        ),

        // ── Asset list ──────────────────────────────────────────────────
        Expanded(
          child: app.assets.isEmpty
              ? EmptyState(
                  icon: Icons.inventory_2_outlined,
                  message: l10n.assets_noAssetsYet,
                  subMessage: l10n.assets_noAssetsYetSub,
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 110),
                  itemCount: app.assets.length,
                  itemBuilder: (_, i) => FadeSlideIn(
                      index: i,
                      // A tap from the activity log names this asset by id,
                      // and its row says "I am here" once.
                      child: FlashOnTarget(
                        kind: 'asset',
                        id: app.assets[i].id,
                        radius: 18,
                        child: _AssetCard(
                          asset: app.assets[i],
                          mainCurrency: app.settings.currency,
                          convertedValue:
                              app.assets[i].currency != app.settings.currency
                                  ? app.convertToMain(
                                      app.assets[i].value,
                                      app.assets[i].currency)
                                  : null,
                        ),
                      )),
                ),
        ),
      ]),
      floatingActionButton: FintechFab(
        tooltip: l10n.assets_addAsset,
        color: kAssetsColor,
        onPressed: () => openAssetSheet(context),
      ),
    );
  }

  /// Opens the add/edit sheet. Public so Net Worth can offer the same entry
  /// point now that the Assets card is gone from the More hub.
  static void openAssetSheet(BuildContext ctx, {AssetItem? existing}) {
    showGlassSheet(
      ctx,
      builder: (_) => _AssetSheet(existing: existing),
    );
  }
}

// ── Asset card ────────────────────────────────────────────────────────────────
class _AssetCard extends StatelessWidget {
  final AssetItem asset;
  final String mainCurrency;
  final double? convertedValue;

  const _AssetCard({
    required this.asset,
    required this.mainCurrency,
    this.convertedValue,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const assetColor = kAssetsColor;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: cs.surfaceContainer.withValues(alpha: isDark ? 0.35 : 0.55),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.04),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          // Icon container
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: assetColor.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.inventory_2_outlined,
                color: assetColor, size: 22),
          ),
          const SizedBox(width: 12),
          // Name + notes
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(asset.name, style: const TextStyle(
                  fontWeight: FontWeight.w700, fontSize: 15)),
              if (asset.notes.isNotEmpty)
                Text(asset.notes, maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11,
                        color: cs.onSurface.withValues(alpha: 0.5))),
            ],
          )),
          // Value + converted
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            EmberMoney(
              formatAmount(asset.value, asset.currency),
              size: 15,
              weight: FontWeight.w800,
              color: assetColor,
            ),
            if (convertedValue != null)
              Text(
                '≈ ${formatAmount(convertedValue!, mainCurrency)}',
                style: TextStyle(fontSize: 10,
                    color: cs.onSurface.withValues(alpha: 0.5)),
              ),
          ]),
          // Actions
          Column(children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 18),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              visualDensity: VisualDensity.compact,
              onPressed: () => AssetsScreen.openAssetSheet(context, existing: asset),
            ),
            IconButton(
              icon: Icon(Icons.delete_outline_rounded, size: 18,
                  color: cs.error),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              visualDensity: VisualDensity.compact,
              onPressed: () async {
                AppHaptics.tap(context, HapticStrength.medium);
                final undo = await context
                    .read<AppProvider>()
                    .deleteAssetWithUndo(asset.id);
                if (context.mounted) {
                  showAppSnackbar(
                      context, l10n.common_itemDeleted(asset.name),
                      onUndo: undo);
                }
              },
            ),
          ]),
        ]),
      ),
    );
  }
}

// ── Add / Edit sheet ──────────────────────────────────────────────────────────
class _AssetSheet extends StatefulWidget {
  final AssetItem? existing;
  const _AssetSheet({this.existing});

  @override
  State<_AssetSheet> createState() => _AssetSheetState();
}

class _AssetSheetState extends State<_AssetSheet> {
  final _nameCtrl  = TextEditingController();
  final _valueCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _currency = 'EGP';
  bool _submitted  = false;
  bool _showKeypad = true;

  bool get isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final app = context.read<AppProvider>();
    _currency = app.settings.currency;
    final e = widget.existing;
    if (e != null) {
      _nameCtrl.text  = e.name;
      _valueCtrl.text = e.value.toStringAsFixed(2);
      _notesCtrl.text = e.notes;
      _currency       = e.currency;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _valueCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _submitted = true);
    if (_nameCtrl.text.trim().isEmpty) return;
    final value = parseAmountText(_valueCtrl.text);
    if (value == null || value < 0) return;
    final app = context.read<AppProvider>();

    if (isEdit) {
      await app.updateAsset(widget.existing!.copyWith(
        name: _nameCtrl.text.trim(),
        value: value,
        currency: _currency,
        notes: _notesCtrl.text.trim(),
      ));
    } else {
      await app.addAsset(AssetItem(
        id: app.newId(),
        name: _nameCtrl.text.trim(),
        value: value,
        currency: _currency,
        notes: _notesCtrl.text.trim(),
      ));
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeName = Localizations.localeOf(context).languageCode;
    // The keypad belongs to the amount, so it is up while the figure is being
    // typed and gives its room back the moment the device keyboard opens.
    final kbOpen = MediaQuery.viewInsetsOf(context).bottom > 100;
    final showPad = _showKeypad && !kbOpen;
    final value = parseAmountText(_valueCtrl.text);
    final valueBad = _submitted && (value == null || value < 0);

    return EntryCard(
      title: isEdit ? l10n.assets_editAsset : l10n.assets_addAsset,
      hero: EntryAmountHero(
        controller: _valueCtrl,
        currencyLabel: emberCurrencyLabel(_currency, localeName),
        eyebrow: l10n.assets_value,
        accent: Ember.transfer,
        dotColor: Ember.transfer,
        onTapAmount: () {
          FocusScope.of(context).unfocus();
          setState(() => _showKeypad = true);
        },
        onTapCurrency: () async {
          final picked = await showCurrencyPicker(context, current: _currency);
          if (picked != null && mounted) setState(() => _currency = picked);
        },
        errorText: valueBad ? l10n.error_required : null,
      ),
      rows: [
        EntryTextRow(
          icon: Icons.inventory_2_outlined,
          label: l10n.assets_productAssetName,
          controller: _nameCtrl,
          hint: l10n.assets_productAssetName,
          showRequiredError: _submitted,
          onChanged: (_) => setState(() {}),
        ),
        EntryTextRow(
          icon: Icons.sticky_note_2_outlined,
          label: l10n.assets_notesOptional,
          controller: _notesCtrl,
          hint: l10n.assets_notesOptional,
          maxLines: 2,
          onChanged: (_) => setState(() {}),
        ),
      ],
      keypad: showPad
          ? AppNumericKeypad(
              ember: true,
              compact: true,
              controller: _valueCtrl,
              onChanged: (_) => setState(() {}),
            )
          : null,
      saveLabel: isEdit ? l10n.assets_saveChanges : l10n.assets_addAsset,
      saveKey: const Key('assetSave'),
      saveColor: Ember.saveTransfer,
      onSave: () {
        AppHaptics.tap(context, HapticStrength.light);
        _submit();
      },
    );
  }
}
