// The templates screen: every template he keeps, in his own order, with the
// ledger's filter pills on top and the same row anatomy as the ledger. It is
// where "See all" on the Home strip lands and where a template is renamed,
// duplicated, reordered or deleted.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../widgets/flash_on_target.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import '../utils/haptics.dart';
import '../utils/numerals.dart';
import '../utils/snackbar.dart';
import '../widgets/preset_empty_state.dart';
import '../widgets/preset_sheet.dart';

class PresetsScreen extends StatefulWidget {
  const PresetsScreen({super.key});

  @override
  State<PresetsScreen> createState() => _PresetsScreenState();
}

class _PresetsScreenState extends State<PresetsScreen> {
  String _filter = 'all';

  List<TransactionPreset> _visible(AppProvider app) {
    if (_filter == 'all') return app.presets;
    return app.presets.where((p) => p.type == _filter).toList();
  }

  Future<void> _confirmDelete(
      BuildContext context, TransactionPreset preset) async {
    final l10n = AppLocalizations.of(context)!;
    final app = context.read<AppProvider>();
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.presets_deleteTitle),
        content: Text(l10n.presets_deleteBody(preset.title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.common_cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.common_delete),
          ),
        ],
      ),
    );
    if (yes != true || !context.mounted) return;
    await app.deletePreset(preset.id);
    if (!context.mounted) return;
    showAppSnackbar(
      context,
      l10n.presets_presetDeleted,
      onUndo: () => app.addPreset(preset),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final visible = _visible(app);

    return EmberPage(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EmberHeader(
                title: l10n.presets_title,
                subtitle: l10n.presets_count(Numerals.count(app.presets.length)),
                onBack: () => Navigator.pop(context),
                trailing: EmberPill(
                  label: l10n.presets_new,
                  icon: Icons.add_rounded,
                  compact: true,
                  onTap: () {
                    AppHaptics.tap(context, HapticStrength.light);
                    PresetSheet.show(context);
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 10),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final f in const ['all', 'expense', 'income', 'transfer'])
                      EmberPill(
                        label: switch (f) {
                          'expense' => l10n.add_transaction_expense,
                          'income' => l10n.add_transaction_income,
                          'transfer' => l10n.presets_transfer,
                          _ => l10n.presets_filterAll,
                        },
                        plain: true,
                        compact: true,
                        selected: _filter == f,
                        accent: switch (f) {
                          'expense' => Ember.danger,
                          'income' => Ember.income,
                          'transfer' => Ember.accent,
                          _ => Ember.accent,
                        },
                        onTap: () => setState(() => _filter = f),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: app.presets.isEmpty
                    ? ListView(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                        children: [
                          PresetEmptyState(
                            padding: EdgeInsets.zero,
                            onCreated: (preset) {
                              PresetSheet.show(context, existing: preset);
                            },
                          ),
                        ],
                      )
                    : ReorderableListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        itemCount: visible.length,
                        onReorderStart: (_) =>
                            AppHaptics.tap(context, HapticStrength.heavy),
                        onReorderItem: (oldIndex, newIndex) {
                          // The pills filter the list, so a drag is translated
                          // back to the order the templates are stored in.
                          final movedId = visible[oldIndex].id;
                          final targetId = newIndex < visible.length
                              ? visible[newIndex].id
                              : visible.last.id;
                          final from = app.presets
                              .indexWhere((p) => p.id == movedId);
                          final to =
                              app.presets.indexWhere((p) => p.id == targetId);
                          if (from < 0 || to < 0) return;
                          AppHaptics.tap(context, HapticStrength.light);
                          app.reorderPresets(from, to);
                        },
                        itemBuilder: (context, i) {
                          final preset = visible[i];
                          return Padding(
                            key: ValueKey(preset.id),
                            padding: const EdgeInsets.only(bottom: 8),
                            // A tap from the activity log names this preset by
                            // id, and its row says "I am here" once.
                            child: FlashOnTarget(
                              kind: 'preset',
                              id: preset.id,
                              radius: 18,
                              child: _PresetRow(
                              preset: preset,
                              index: i,
                              onTap: () {
                                AppHaptics.tap(
                                    context, HapticStrength.light);
                                PresetSheet.show(context, existing: preset);
                              },
                              onDuplicate: () async {
                                await context
                                    .read<AppProvider>()
                                    .duplicatePreset(preset);
                              },
                              onDelete: () =>
                                  _confirmDelete(context, preset),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PresetRow extends StatelessWidget {
  final TransactionPreset preset;
  final int index;
  final VoidCallback onTap;
  final VoidCallback onDuplicate;
  final VoidCallback onDelete;

  const _PresetRow({
    required this.preset,
    required this.index,
    required this.onTap,
    required this.onDuplicate,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.read<AppProvider>();
    final account = app.accountById(preset.accountId);
    final category = app.categories
        .where((c) => c.id == preset.categoryId)
        .firstOrNull;
    final accent = preset.isTransfer
        ? Ember.accent
        : (preset.type == 'income' ? Ember.income : Color(preset.colorValue));
    final second = [
      if (category != null) category.name,
      if (account != null) account.name,
    ].join(' • ');

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 8, 10),
          decoration: BoxDecoration(
            color: Ember.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Ember.line),
          ),
          child: Row(
            children: [
              EmberIconWell(
                icon: preset.isTransfer
                    ? Icons.swap_horiz_rounded
                    : Icons.bolt_rounded,
                color: accent,
                size: 34,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      preset.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Ember.text,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (second.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          second,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Ember.muted, fontSize: 11.5),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              EmberMoney(
                preset.asksAmount
                    ? l10n.recurring_amountVaries
                    : formatAmount(
                        preset.amount,
                        preset.currency.isNotEmpty
                            ? preset.currency
                            : (account?.currency ?? app.settings.currency)),
                size: 13,
              ),
              ReorderableDragStartListener(
                index: index,
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                  child: Icon(Icons.drag_handle_rounded,
                      size: 18, color: Ember.faint),
                ),
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert_rounded,
                    size: 18, color: Ember.faint),
                onSelected: (v) {
                  if (v == 'duplicate') onDuplicate();
                  if (v == 'delete') onDelete();
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                      value: 'duplicate',
                      child: Text(l10n.presets_duplicate)),
                  PopupMenuItem(
                      value: 'delete', child: Text(l10n.common_delete)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
