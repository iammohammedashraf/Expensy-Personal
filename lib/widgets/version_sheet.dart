// note: the version sheet. A long press on the version copies the release
// identity; a tap opens this, which says what is running, what it is called,
// which build it is, and where it stands against the newest one the feed
// knows. It asks the feed once when it opens, so the answer on screen is the
// answer now rather than the one the app happened to have at launch. The
// number itself is an identifier and stays Latin in every language (D-002).
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_localizations.dart';
import '../services/update_service.dart';
import '../theme/ember.dart';
import '../utils/app_version.dart';
import '../utils/numerals.dart';
import '../utils/snackbar.dart';
import 'update_card.dart';

/// The line a long press puts on the clipboard: the release identity, the
/// name and the build, with the build printed once.
String versionCopyLine() =>
    'Qirsh $kAppVersion · $kAppVersionName · build $kAppBuild';

/// Copies [versionCopyLine] and says so. Long press, on both places the
/// version is written.
Future<void> copyVersionLine(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  await Clipboard.setData(ClipboardData(text: versionCopyLine()));
  if (!context.mounted) return;
  showAppSnackbar(context, l10n?.version_copied ?? 'Version copied');
}

/// Opens the sheet. One live check runs while it is open.
Future<void> showVersionSheet(BuildContext context,
    {UpdateService? service}) async {
  final svc = service ?? UpdateService.shared;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: VersionSheet(service: svc),
    ),
  );
}

class VersionSheet extends StatefulWidget {
  final UpdateService service;

  /// A state to draw instead of asking, for a frame test.
  final UpdateCheck? previewCheck;
  const VersionSheet({super.key, required this.service, this.previewCheck});

  @override
  State<VersionSheet> createState() => _VersionSheetState();
}

class _VersionSheetState extends State<VersionSheet> {
  bool _checking = true;
  UpdateCheck? _check;
  String? _lastSeen;

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    final preview = widget.previewCheck;
    if (preview != null) {
      setState(() {
        _check = preview;
        _checking = false;
      });
      return;
    }
    final seen = await widget.service.newestVersionSeen();
    if (!mounted) return;
    setState(() => _lastSeen = seen);
    final check = await widget.service.check(manual: true);
    if (!mounted) return;
    final newest = check.newestVersion ?? seen;
    setState(() {
      _check = check;
      _lastSeen = newest;
      _checking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final newest = _check?.newestVersion ?? _lastSeen;
    final status = versionStatusFor(newest);
    return EmberFloatCard(
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.info_outline_rounded,
                size: 20, color: Ember.accentSoft),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.version_sheetTitle,
                key: const Key('versionSheetTitle'),
                style: const TextStyle(
                    color: Ember.text,
                    fontSize: 17,
                    fontWeight: FontWeight.w800),
              ),
            ),
            IconButton(
              key: const Key('versionSheetClose'),
              icon: const Icon(Icons.close_rounded, size: 18),
              color: Ember.muted,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ]),
          const SizedBox(height: 2),
          // The identifier, always Latin: a card number, not a count.
          Text(
            kAppVersion,
            key: const Key('versionSheetRunning'),
            style: const TextStyle(fontSize: 12, color: Ember.muted),
          ),
        ],
      ),
      children: [
        _row(l10n.version_sheetName, kAppVersionName),
        const SizedBox(height: 8),
        _row(l10n.version_sheetBuild, '$kAppBuild'),
        const SizedBox(height: 12),
        _statusBlock(context, l10n, status, newest),
      ],
    );
  }

  Widget _row(String label, String value) => Row(children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Ember.muted)),
        const Spacer(),
        Text(value,
            style: const TextStyle(
                fontSize: 12.5,
                color: Ember.text,
                fontWeight: FontWeight.w700)),
      ]);

  Widget _statusBlock(
      BuildContext context, AppLocalizations l10n, VersionStatus status, String? newest) {
    if (_checking) {
      return Row(children: [
        const SizedBox(
            width: 12,
            height: 12,
            child: CircularProgressIndicator(strokeWidth: 2)),
        const SizedBox(width: 8),
        Text(l10n.update_checking,
            key: const Key('versionSheetChecking'),
            style: const TextStyle(fontSize: 12, color: Ember.muted)),
      ]);
    }
    final failed = _check?.error != null && (_check?.newestVersion == null);
    if (status == VersionStatus.unknown) {
      return Column(
        key: const Key('versionSheetCouldNotCheck'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.cloud_off_rounded, size: 15, color: Ember.warn),
            const SizedBox(width: 6),
            Expanded(
              child: Text(l10n.version_sheetCouldNotCheck,
                  style: const TextStyle(fontSize: 12, color: Ember.text)),
            ),
          ]),
          if (_lastSeen != null) ...[
            const SizedBox(height: 4),
            Text(
              l10n.version_sheetLastSeen('${buildNumberOf(_lastSeen!)}'),
              style: const TextStyle(fontSize: 11, color: Ember.muted),
            ),
          ],
        ],
      );
    }
    final behind = buildsBehind(kAppVersion, newest!);
    if (behind == 0) {
      return Row(
        key: const Key('versionSheetLatest'),
        children: [
          const Icon(Icons.check_circle_rounded, size: 15, color: Ember.ok),
          const SizedBox(width: 6),
          Text(l10n.version_stateLatest,
              style: const TextStyle(
                  fontSize: 12.5,
                  color: Ember.text,
                  fontWeight: FontWeight.w700)),
        ],
      );
    }
    final release = _check?.release;
    return Column(
      key: const Key('versionSheetBehind'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(children: [
          const Icon(Icons.arrow_circle_up_rounded,
              size: 15, color: Ember.accent),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              l10n.version_sheetBehind(Numerals.count(behind)),
              style: const TextStyle(
                  fontSize: 12.5,
                  color: Ember.text,
                  fontWeight: FontWeight.w700),
            ),
          ),
        ]),
        if (failed) ...[
          const SizedBox(height: 4),
          Text(l10n.version_sheetCouldNotCheck,
              style: const TextStyle(fontSize: 11, color: Ember.muted)),
        ],
        if (release != null) ...[
          const SizedBox(height: 10),
          FilledButton.icon(
            key: const Key('versionSheetUpdate'),
            style: sheetActionStyle(),
            onPressed: () async {
              final navigator = Navigator.of(context);
              navigator.pop();
              await showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => Padding(
                  padding: EdgeInsets.only(
                      bottom: MediaQuery.of(context).viewInsets.bottom),
                  child: UpdateSheet(
                      service: widget.service, release: release),
                ),
              );
            },
            icon: const Icon(Icons.download_rounded, size: 17),
            label: Text(l10n.update_now),
          ),
        ],
      ],
    );
  }
}
