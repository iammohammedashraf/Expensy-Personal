// lib/screens/bank_reader_screen.dart
//
// Where he tells the app whose messages are the bank's.
//
// The reader only ever reads messages from senders he lists here, and it asks
// for the phone's permission at the moment he switches it on rather than at
// launch: an app that asks for the inbox before it has explained why gets the
// refusal it deserves. The list is the whole configuration - a sender id like
// CIB, or a number the bank writes from - and everything else about the reader
// follows from it.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../providers/app_provider.dart';
import '../services/bank_sms.dart';
import '../theme/app_theme.dart';
import '../utils/haptics.dart';
import 'bank_review_screen.dart';

class BankReaderScreen extends StatefulWidget {
  const BankReaderScreen({super.key});

  @override
  State<BankReaderScreen> createState() => _BankReaderScreenState();
}

class _BankReaderScreenState extends State<BankReaderScreen> {
  final _senderController = TextEditingController();
  bool _hasPermission = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    BankSms.hasPermission().then((v) {
      if (mounted) setState(() => _hasPermission = v);
    });
  }

  @override
  void dispose() {
    _senderController.dispose();
    super.dispose();
  }

  Future<void> _allow() async {
    AppHaptics.tap(context, HapticStrength.selection);
    final granted = await BankSms.requestPermission();
    if (!mounted) return;
    setState(() => _hasPermission = granted);
    if (!granted) await BankSms.openSettings();
  }

  Future<void> _addSender() async {
    final raw = _senderController.text.trim();
    if (raw.isEmpty) return;
    final app = context.read<AppProvider>();
    final list = List<String>.from(app.settings.bankSenders);
    if (list.any((s) => s.toLowerCase() == raw.toLowerCase())) {
      _senderController.clear();
      return;
    }
    list.add(raw);
    app.updateSetting('bankSenders', list);
    _senderController.clear();
    setState(() {});
  }

  Future<void> _removeSender(String s) async {
    AppHaptics.tap(context, HapticStrength.selection);
    final app = context.read<AppProvider>();
    final list = List<String>.from(app.settings.bankSenders)..remove(s);
    app.updateSetting('bankSenders', list);
    setState(() {});
  }

  Future<void> _scan() async {
    final app = context.read<AppProvider>();
    if (!_hasPermission) {
      await _allow();
      return;
    }
    setState(() => _busy = true);
    final added = await app.scanBankMessages();
    if (!mounted) return;
    setState(() => _busy = false);
    final l10n = AppLocalizations.of(context)!;
    if (added == 0 && app.bankScanNote == 'nothing_new') {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.bank_scanNothingNew)));
      return;
    }
    if (!mounted) return;
    Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => const BankReviewScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final senders = app.settings.bankSenders;
    final pending = app.bankPending.length;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.bank_title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Icon(Icons.sms_outlined, color: cs.primary, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(l10n.bank_introTitle,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 14)),
                  ),
                ]),
                const SizedBox(height: 8),
                Text(l10n.bank_introBody,
                    style: TextStyle(
                        fontSize: 12.5,
                        height: 1.5,
                        color: cs.onSurface.withValues(alpha: 0.72))),
                const SizedBox(height: 10),
                Text(l10n.bank_introLimit,
                    style: TextStyle(
                        fontSize: 12,
                        height: 1.5,
                        color: cs.onSurface.withValues(alpha: 0.55))),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.bank_permissionTitle,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 14)),
                const SizedBox(height: 6),
                Text(
                  _hasPermission
                      ? l10n.bank_permissionOn
                      : l10n.bank_permissionOff,
                  style: TextStyle(
                      fontSize: 12,
                      height: 1.45,
                      color: _hasPermission
                          ? cs.onSurface.withValues(alpha: 0.65)
                          : cs.error.withValues(alpha: 0.9)),
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FilledButton.tonalIcon(
                    key: const Key('bank_permission_button'),
                    onPressed: _hasPermission ? null : _allow,
                    icon: Icon(_hasPermission
                        ? Icons.check_circle_outline
                        : Icons.lock_open_outlined),
                    label: Text(_hasPermission
                        ? l10n.bank_permissionGranted
                        : l10n.bank_allow),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.bank_sendersTitle,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 14)),
                const SizedBox(height: 4),
                Text(l10n.bank_sendersSub,
                    style: TextStyle(
                        fontSize: 12,
                        height: 1.45,
                        color: cs.onSurface.withValues(alpha: 0.6))),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(
                    child: TextField(
                      key: const Key('bank_sender_field'),
                      controller: _senderController,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _addSender(),
                      decoration: InputDecoration(
                        isDense: true,
                        hintText: l10n.bank_senderHint,
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    key: const Key('bank_sender_add'),
                    onPressed: _addSender,
                    icon: const Icon(Icons.add),
                    tooltip: l10n.bank_addSender,
                  ),
                ]),
                const SizedBox(height: 10),
                if (senders.isEmpty)
                  Text(l10n.bank_noSenders,
                      style: TextStyle(
                          fontSize: 12,
                          color: cs.onSurface.withValues(alpha: 0.5)))
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final s in senders)
                        InputChip(
                          label: Text(s),
                          onDeleted: () => _removeSender(s),
                          deleteIcon: const Icon(Icons.close, size: 16),
                        ),
                    ],
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            key: const Key('bank_scan'),
            onPressed: _busy ? null : _scan,
            icon: Icon(_busy ? Icons.hourglass_top : Icons.download_outlined),
            label: Text(_busy ? l10n.bank_scanning : l10n.bank_scanNow),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const BankReviewScreen())),
            child: Text(pending > 0
                ? l10n.bank_reviewWithCount(pending)
                : l10n.bank_reviewAll),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.32),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.4)),
      ),
      child: child,
    );
  }
}
