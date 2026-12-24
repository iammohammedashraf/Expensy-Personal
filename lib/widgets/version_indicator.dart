// note: the dot beside the version, on Home and in Settings. It says where this
// build stands against the newest one the updater has seen: green and "Latest
// version" when this is it, amber and "Update available" one build behind, red
// and "Outdated" two or more. The dot pulses while there is something to do
// about it, and holds still when there is not. Tapping it asks the feed now,
// past the six-hour window: that tap is the manual check the app did not have.
import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../services/update_service.dart';
import '../theme/ember.dart';
import '../utils/build_flags.dart';
import 'update_card.dart';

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
  bool _checking = false;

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
    if (!kSelfUpdaterEnabled || _checking) return;
    setState(() => _checking = true);
    final check = await _service.check(manual: true);
    if (!mounted) return;
    setState(() {
      _checking = false;
      if (check.newestVersion != null) {
        _status = versionStatusFor(check.newestVersion);
      }
    });
    _pulseFor(_status);
    final release = check.release;
    if (release == null) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Padding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: UpdateSheet(service: _service, release: release),
      ),
    );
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
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
        child: row,
      ),
    );
  }
}
