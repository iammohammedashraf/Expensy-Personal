// note: the update card. It is drawn from [UpdateState] alone, so the same
// widget covers every step: a new build waiting, the download moving, the one
// Android permission it needs, a failure it can retry, and the case where
// Android refuses the package because it was signed with another key.
import 'dart:io';

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../services/update_service.dart';
import '../screens/whats_new_screen.dart';
import '../theme/ember.dart';



/// The marker that separates a release body's two languages: English first,
/// then this line on its own, then Arabic. It is an HTML comment, so the
/// release page on GitHub draws the two halves stacked and hides the marker.
const String kArabicNotesMarker = '<!-- ar -->';

/// The half of a release body a screen can read. An Arabic screen with no
/// Arabic half gets nothing: English body text on an Arabic screen is mangled
/// by the direction and reads as a broken app.
String releaseBodyFor(String body, {required bool isAr}) {
  final at = body.indexOf(kArabicNotesMarker);
  if (!isAr) {
    return (at < 0 ? body : body.substring(0, at)).trimRight();
  }
  if (at < 0) return '';
  return body.substring(at + kArabicNotesMarker.length).trim();
}

/// The release body is written in Markdown for the repository, and this card is
/// the other place it is read. This draws the subset those bodies use - a `##`
/// heading, `**bold**`, inline `code`, `- ` bullets and `[text](url)` links -
/// so the first thing anybody reads about a build is not its asterisks. It
/// takes no styling arguments: the card has one look and the spans carry it.
List<InlineSpan> releaseNoteSpans(String notes) {
  const body = TextStyle(color: Ember.text, fontSize: 12.5, height: 1.45);
  const heading = TextStyle(
      color: Ember.text, fontSize: 13.5, height: 1.45, fontWeight: FontWeight.w800);
  const bold = TextStyle(
      color: Ember.text, fontSize: 12.5, height: 1.45, fontWeight: FontWeight.w800);
  const code = TextStyle(color: Ember.accentSoft, fontSize: 12.5, height: 1.45);

  final spans = <InlineSpan>[];
  final lines = notes.split('\n');
  final inline = RegExp(r'\*\*([^*]+)\*\*|`([^`]+)`');
  final link = RegExp(r'\[([^\]]+)\]\(([^)]+)\)');

  for (var i = 0; i < lines.length; i++) {
    var line = lines[i];
    var lineStyle = body;
    if (line.trimLeft().startsWith('#')) {
      line = line.replaceFirst(RegExp(r'^\s*#+\s*'), '');
      lineStyle = heading;
    } else if (line.trimLeft().startsWith('- ')) {
      line = line.replaceFirst(RegExp(r'^\s*-\s+'), '\u2022 ');
    }
    // A link reads as its own words: the card has no browser to open.
    line = line.replaceAllMapped(link, (m) => m.group(1)!);

    var start = 0;
    for (final m in inline.allMatches(line)) {
      if (m.start > start) {
        spans.add(TextSpan(text: line.substring(start, m.start), style: lineStyle));
      }
      final isBold = m.group(1) != null;
      spans.add(TextSpan(
          text: isBold ? m.group(1) : m.group(2), style: isBold ? bold : code));
      start = m.end;
    }
    if (start < line.length) {
      spans.add(TextSpan(text: line.substring(start), style: lineStyle));
    }
    if (i < lines.length - 1) spans.add(TextSpan(text: '\n', style: lineStyle));
  }
  return spans;
}

/// The small mark the header carries when a newer build exists.
class UpdateMark extends StatelessWidget {
  final VoidCallback onTap;
  const UpdateMark({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: const Key('updateMark'),
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Ember.accent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.arrow_circle_up_rounded,
                size: 13, color: Colors.black),
            const SizedBox(width: 4),
            Text(
              l10n.update_markLabel,
              style: const TextStyle(
                  color: Colors.black,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800),
            ),
          ]),
        ),
      ),
    );
  }
}

/// The card itself, drawn from a state.
class UpdateCardBody extends StatelessWidget {
  final UpdateState state;
  final VoidCallback? onUpdate;
  final VoidCallback? onRetry;
  final VoidCallback? onOpenSettings;
  final VoidCallback? onClose;

  const UpdateCardBody({
    super.key,
    required this.state,
    this.onUpdate,
    this.onRetry,
    this.onOpenSettings,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final release = state.release;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    // The app's own words for a version it knows, and the release's body when
    // it does not: an Arabic screen never prints an English release body.
    // A build the app cannot translate prints no body at all: an English body
    // on an Arabic screen is mangled by bidi, and a broken-looking card reads
    // worse than a build that has no notes yet.
    final translated = release == null
        ? null
        : localizedUpdateNotes(release.version, isAr);
    final notes = release == null
        ? ''
        : (translated ?? releaseBodyFor(release.notes, isAr: isAr));
    return EmberFloatCard(
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.arrow_circle_up_rounded,
                size: 20, color: Ember.accent),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                release == null
                    ? l10n.update_title
                    : l10n.update_titleVersion(release.version),
                key: const Key('updateCardTitle'),
                style: const TextStyle(
                    color: Ember.text,
                    fontSize: 17,
                    fontWeight: FontWeight.w800),
              ),
            ),
            if (onClose != null)
              IconButton(
                key: const Key('updateCardClose'),
                icon: const Icon(Icons.close_rounded, size: 18),
                color: Ember.muted,
                onPressed: onClose,
              ),
          ]),
          const SizedBox(height: 2),
          Text(
            l10n.update_runningVersion(runningVersion),
            style: TextStyle(fontSize: 11, color: Ember.muted),
          ),
        ],
      ),
      children: [
        if (notes.isNotEmpty)
          // Bounded, not merely flexible: a body longer than the screen used to
          // run past the card's bottom edge with the buttons drawn over it.
          ConstrainedBox(
            constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.34),
            child: SingleChildScrollView(
              key: const Key('updateNotes'),
              child: Text.rich(TextSpan(children: releaseNoteSpans(notes))),
            ),
          ),
        const SizedBox(height: 10),
        _stateBlock(context, l10n),
        const SizedBox(height: 10),
        _actions(l10n),
      ],
    );
  }

  Widget _stateBlock(BuildContext context, AppLocalizations l10n) {
    switch (state.stage) {
      case UpdateStage.downloading:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                key: const Key('updateProgress'),
                value: state.progress == 0 ? null : state.progress,
                minHeight: 6,
                backgroundColor: Ember.line,
                valueColor: const AlwaysStoppedAnimation(Ember.accent),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.update_downloading(
                  '${(state.progress * 100).round()}'),
              key: const Key('updateProgressLabel'),
              style: TextStyle(fontSize: 11, color: Ember.muted),
            ),
          ],
        );
      case UpdateStage.readyToInstall:
        return Text(l10n.update_ready,
            key: const Key('updateReady'),
            style: TextStyle(fontSize: 11.5, color: Ember.muted));
      case UpdateStage.needsPermission:
        return Text(l10n.update_permission,
            key: const Key('updatePermission'),
            style: const TextStyle(fontSize: 11.5, color: Ember.accentSoft));
      case UpdateStage.failed:
      case UpdateStage.rejected:
        return Text(
          l10n.update_failed(state.message ?? ''),
          key: const Key('updateFailed'),
          style: const TextStyle(fontSize: 11.5, color: Ember.danger),
        );
      case UpdateStage.refused:
        return Text(l10n.update_refused,
            key: const Key('updateRefused'),
            style: const TextStyle(fontSize: 11.5, color: Ember.danger));
      case UpdateStage.differentApp:
        return Text(l10n.update_differentApp,
            key: const Key('updateDifferentApp'),
            style: const TextStyle(fontSize: 11.5, color: Ember.danger));
      case UpdateStage.idle:
      case UpdateStage.checking:
        return Text(l10n.update_checking,
            style: TextStyle(fontSize: 11.5, color: Ember.muted));
      case UpdateStage.available:
        return Text(l10n.update_systemStep,
            style: TextStyle(fontSize: 11.5, color: Ember.muted));
    }
  }

  Widget _actions(AppLocalizations l10n) {
    final busy = state.stage == UpdateStage.downloading;
    switch (state.stage) {
      case UpdateStage.needsPermission:
        return SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            key: const Key('updateOpenSettings'),
            onPressed: onOpenSettings,
            icon: const Icon(Icons.settings_outlined, size: 17),
            label: Text(l10n.update_openSettings),
          ),
        );
      case UpdateStage.failed:
      case UpdateStage.rejected:
      case UpdateStage.refused:
      case UpdateStage.differentApp:
        return SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            key: const Key('updateRetry'),
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 17),
            label: Text(l10n.update_retry),
          ),
        );
      case UpdateStage.downloading:
      case UpdateStage.readyToInstall:
      case UpdateStage.checking:
      case UpdateStage.idle:
        return SizedBox(
          width: double.infinity,
          child: FilledButton(
            key: const Key('updateBusy'),
            onPressed: null,
            child: Text(busy ? l10n.update_downloadingShort : l10n.update_wait),
          ),
        );
      case UpdateStage.available:
        return SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            key: const Key('updateNow'),
            onPressed: onUpdate,
            icon: const Icon(Icons.download_rounded, size: 17),
            label: Text(l10n.update_now),
          ),
        );
    }
  }
}

/// The card wired to the service: download, permission, hand-off.
class UpdateSheet extends StatefulWidget {
  final UpdateService service;
  final UpdateRelease release;
  final UpdateState? previewState; // used by the frame tests
  const UpdateSheet({
    super.key,
    required this.service,
    required this.release,
    this.previewState,
  });

  @override
  State<UpdateSheet> createState() => _UpdateSheetState();
}

class _UpdateSheetState extends State<UpdateSheet> {
  late UpdateState _state = widget.previewState ??
      UpdateState(UpdateStage.available, release: widget.release);
  File? _file;

  Future<void> _start() async {
    setState(() => _state = UpdateState(UpdateStage.downloading,
        release: widget.release, progress: 0));
    try {
      final file = await widget.service.download(
        widget.release,
        onProgress: (p) {
          if (mounted) {
            setState(() => _state = UpdateState(UpdateStage.downloading,
                release: widget.release, progress: p));
          }
        },
      );
      _file = file;
      if (!mounted) return;
      setState(() => _state =
          UpdateState(UpdateStage.readyToInstall, release: widget.release));
      final allowed = await widget.service.canInstall();
      if (!mounted) return;
      if (!allowed) {
        setState(() => _state =
            UpdateState(UpdateStage.needsPermission, release: widget.release));
        return;
      }
      await widget.service.install(file);
    } on UpdateFailure catch (e) {
      if (!mounted) return;
      setState(() => _state = UpdateState(
          e.message == 'different app'
              ? UpdateStage.differentApp
              : e.message.contains('match') || e.message.contains('size')
                  ? UpdateStage.rejected
                  : UpdateStage.failed,
          release: widget.release,
          message: e.message));
    }
  }

  Future<void> _openSettings() async {
    await widget.service.openInstallSettings();
    // Back from the system screen: try the hand-off again rather than making
    // him press Update a second time.
    if (!mounted) return;
    final allowed = await widget.service.canInstall();
    if (!mounted) return;
    if (allowed && _file != null) {
      setState(() => _state =
          UpdateState(UpdateStage.readyToInstall, release: widget.release));
      try {
        await widget.service.install(_file!);
      } on UpdateFailure {
        if (mounted) {
          setState(() => _state =
              UpdateState(UpdateStage.refused, release: widget.release));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return UpdateCardBody(
      state: _state,
      onUpdate: _start,
      onRetry: _start,
      onOpenSettings: _openSettings,
      onClose: () => Navigator.of(context).maybePop(),
    );
  }
}
