// note: the dot beside the version, on Home and in Settings. It says where this
// build stands against the newest one the updater has seen: green and "Latest
// version" when this is it, amber and "Update available" one build behind, red
// and "Outdated" two or more. The dot pulses while there is something to do
// about it, and holds still when there is not. A tap opens the version sheet,
// which asks the feed now, past the six-hour window; a long press copies the
// version line. Both are the same two gestures as the version chip in
// Settings, and both write the same string.
import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../services/update_service.dart';
import '../theme/ember.dart';
import '../utils/build_flags.dart';
import 'version_sheet.dart';

class VersionIndicator extends StatefulWidget {
  final UpdateService? service;

  /// Drawn without the tap, for a place that only reports.
  final bool tappable;
  const VersionIndicator({super.key, this.service, this.tappable = true});

  @override
  State<VersionIndicator> createState() => _VersionIndicatorState();
}

class _VersionIndicatorState extends State<VersionIndicator>
    with SingleTickerProviderStateMixin {
  late final UpdateService _service = widget.service ?? UpdateService.shared;
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );
  VersionStatus _status = VersionStatus.unknown;

  @override
  void initState() {
    super.initState();
    if (kSelfUpdaterEnabled) _read();
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  Future<void> _read() async {
    final newest = await _service.newestVersionSeen();
    if (!mounted) return;
    setState(() => _status = versionStatusFor(newest));
    _pulseFor(_status);
  }

  /// The dot glows and fades whenever it is saying something. The one state it
  /// holds still in is the one where nothing has answered yet: there is no
  /// answer to animate.
  void _pulseFor(VersionStatus status) {
    final wanted = status != VersionStatus.unknown;
    if (wanted && !_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    } else if (!wanted && _pulse.isAnimating) {
      _pulse.stop();
      _pulse.value = 1;
    }
  }

  Future<void> _tap() async {
    if (!kSelfUpdaterEnabled) return;
    await showVersionSheet(context, service: _service);
    if (!mounted) return;
    // The sheet asked the feed while it was open, so the dot behind it may
    // have an answer it did not have before.
    await _read();
  }

  Future<void> _longPress() async {
    if (!kSelfUpdaterEnabled) return;
    await copyVersionLine(context);
  }

  Color get _colour {
    switch (_status) {
      case VersionStatus.latest:
        return Ember.ok;
      case VersionStatus.oneBehind:
        return Ember.warn;
      case VersionStatus.outdated:
        return Ember.bad;
      case VersionStatus.unknown:
        return Ember.faint;
    }
  }

  String _label(AppLocalizations l10n) {
    switch (_status) {
      case VersionStatus.latest:
        return l10n.version_stateLatest;
      case VersionStatus.oneBehind:
        return l10n.version_stateUpdate;
      case VersionStatus.outdated:
        return l10n.version_stateOutdated;
      case VersionStatus.unknown:
        return l10n.version_stateUnknown;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!kSelfUpdaterEnabled) return const SizedBox.shrink();
    // "Not checked yet" is a state with no explanation and no action: it says
    // the app has not looked, which is not news he can use. Nothing is drawn
    // until there is a result to report, and the update mark beside it already
    // says when a newer build exists.
    if (_status == VersionStatus.unknown) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final label = Text(
      _label(l10n),
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: _colour.withValues(alpha: 0.95),
      ),
    );
    final dot = AnimatedBuilder(
      animation: _pulse,
      builder: (context, _) => Opacity(
        opacity: _pulse.isAnimating ? 0.4 + 0.6 * _pulse.value : 1,
        child: Container(
          key: const Key('versionIndicatorDot'),
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: _colour, shape: BoxShape.circle),
        ),
      ),
    );
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [dot, const SizedBox(width: 6), label],
    );
    if (!widget.tappable) {
      return Padding(
        key: Key('versionIndicator_${_status.name}'),
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: row,
      );
    }
    return InkWell(
      key: Key('versionIndicator_${_status.name}'),
      borderRadius: BorderRadius.circular(12),
      onTap: _tap,
      onLongPress: _longPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
        child: row,
      ),
    );
  }
}
