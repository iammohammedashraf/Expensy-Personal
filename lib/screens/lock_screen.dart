// note: The lock: four dots and a pad over the whole app while it is locked,
// and the same pad for choosing a PIN. The gate draws the app underneath and
// keeps it mounted, so unlocking lands back on the row he was reading instead
// of rebuilding the shell.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../providers/app_provider.dart';
import '../services/app_lock.dart';
import '../theme/ember.dart';
import '../theme/glass.dart';
import '../utils/haptics.dart';
import '../utils/numerals.dart';

/// Wraps the shell. The app is built whether or not the lock is up, so a
/// return from the background costs a frame, not a rebuild of everything.
class LockGate extends StatefulWidget {
  final Widget child;
  const LockGate({super.key, required this.child});

  @override
  State<LockGate> createState() => _LockGateState();
}

class _LockGateState extends State<LockGate> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
      case AppLifecycleState.detached:
        AppLock.onPaused();
      case AppLifecycleState.resumed:
        AppLock.onResumed();
      case AppLifecycleState.inactive:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: AppLock.locked,
      builder: (context, locked, _) => Stack(
        children: [
          // Covered is not the same as gone: the app keeps its state under the
          // lock, but while the lock is up it takes no taps and reads nothing
          // to a screen reader, so a balance cannot be spoken over it.
          ExcludeSemantics(
            excluding: locked,
            child: IgnorePointer(ignoring: locked, child: widget.child),
          ),
          if (locked) const Positioned.fill(child: LockScreen()),
        ],
      ),
    );
  }
}

/// The pad itself: nothing under it is reachable while it is up.
class LockScreen extends StatefulWidget {
  const LockScreen({super.key});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  String? _error;

  void _submit(String pin) {
    if (AppLock.verify(pin)) {
      AppHaptics.tap(context, HapticStrength.medium);
      AppLock.unlock();
      return;
    }
    AppHaptics.tap(context, HapticStrength.heavy);
    setState(() => _error = 'wrong');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Ember.bg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.lock_rounded, size: 26, color: Ember.accentSoft),
                const SizedBox(height: 14),
                Text(
                  l10n.lock_title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Ember.text),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.lock_subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12.5, color: Ember.muted),
                ),
                const SizedBox(height: 18),
                PinPad(
                  error: _error == null ? null : l10n.lock_wrong,
                  onCompleted: _submit,
                ),
                const SizedBox(height: 18),
                // The way out, on the screen he is stuck on: the lock is
                // per install, so a forgotten PIN costs a reinstall and a
                // restore, not his data.
                Text(
                  l10n.settings_appLockRecovery,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 10.5,
                      height: 1.45,
                      color: Ember.muted.withValues(alpha: 0.7)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The four dots and the ten keys. It owns the digits it has taken and hands
/// the finished PIN up once; the caller decides what a PIN means, so the same
/// pad unlocks the app and chooses a new PIN.
class PinPad extends StatefulWidget {
  final ValueChanged<String> onCompleted;
  final String? error;
  final bool enabled;

  const PinPad({
    super.key,
    required this.onCompleted,
    this.error,
    this.enabled = true,
  });

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  String _pin = '';

  void _tap(String digit) {
    if (!widget.enabled || _pin.length >= AppLock.pinLength) return;
    AppHaptics.tap(context, HapticStrength.selection);
    setState(() => _pin += digit);
    if (_pin.length == AppLock.pinLength) {
      final entered = _pin;
      // Cleared before the caller runs, so a rejected PIN leaves an empty pad
      // rather than one that is still full.
      setState(() => _pin = '');
      widget.onCompleted(entered);
    }
  }

  void _backspace() {
    if (_pin.isEmpty) return;
    AppHaptics.tap(context, HapticStrength.selection);
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < AppLock.pinLength; i++)
              Container(
                width: 13,
                height: 13,
                margin: const EdgeInsets.symmetric(horizontal: 9),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < _pin.length
                      ? Ember.accent
                      : Colors.transparent,
                  border: Border.all(
                    color: i < _pin.length
                        ? Ember.accent
                        : Ember.muted.withValues(alpha: 0.55),
                    width: 1.3,
                  ),
                ),
              ),
          ],
        ),
        SizedBox(
          height: 26,
          child: widget.error == null
              ? null
              : Center(
                  child: Text(
                    widget.error!,
                    style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Ember.warn),
                  ),
                ),
        ),
        for (final row in const [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
        ])
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [for (final d in row) _key(d)],
          ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(width: 78, height: 62),
            _key('0'),
            _backspaceKey(),
          ],
        ),
      ],
    );
  }

  Widget _key(String digit) {
    return Padding(
      padding: const EdgeInsets.all(3),
      child: SizedBox(
        width: 72,
        height: 56,
        child: Material(
          color: Ember.surfaceAlt,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _tap(digit),
            child: Center(
              child: Text(
                Numerals.count(int.parse(digit)),
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Ember.text),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _backspaceKey() {
    return SizedBox(
      width: 78,
      height: 62,
      child: Center(
        child: IconButton(
          onPressed: _pin.isEmpty ? null : _backspace,
          icon: const Icon(Icons.backspace_outlined),
          color: Ember.muted,
          tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
        ),
      ),
    );
  }
}

/// Chooses a PIN and turns the lock on. The caller gets a hash, never the PIN:
/// the digits he typed are dropped when this sheet closes.
Future<bool> showSetPinSheet(BuildContext context) async {
  final hash = await showGlassSheet<String>(
    context,
    builder: (_) => const _SetPinSheet(),
  );
  if (hash == null) return false;
  if (!context.mounted) return false;
  final app = context.read<AppProvider>();
  app.updateSetting('appLockPinHash', hash);
  // Setting the switch on is what configures the lock and raises it, so there
  // is one place that turns it on rather than two that have to agree.
  app.updateSetting('appLockEnabled', true);
  return true;
}

class _SetPinSheet extends StatefulWidget {
  const _SetPinSheet();

  @override
  State<_SetPinSheet> createState() => _SetPinSheetState();
}

class _SetPinSheetState extends State<_SetPinSheet> {
  String? _first;
  String? _error;

  void _took(String pin) {
    final first = _first;
    if (first == null) {
      setState(() {
        _first = pin;
        _error = null;
      });
      return;
    }
    if (first != pin) {
      setState(() {
        _first = null;
        _error = 'mismatch';
      });
      return;
    }
    Navigator.of(context).pop(AppLock.hashPin(pin));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final confirming = _first != null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Ember.muted.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            confirming ? l10n.lock_confirmTitle : l10n.lock_setTitle,
            style: const TextStyle(
                fontSize: 17, fontWeight: FontWeight.w800, color: Ember.text),
          ),
          const SizedBox(height: 4),
          Text(
            confirming ? l10n.lock_confirmSubtitle : l10n.lock_setSubtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12.5, color: Ember.muted),
          ),
          const SizedBox(height: 14),
          PinPad(
            // A new step starts on an empty pad: the pad keeps its own digits.
            key: ValueKey(confirming),
            error: _error == 'mismatch' ? l10n.lock_mismatch : null,
            onCompleted: _took,
          ),
          const SizedBox(height: 10),
          Text(
            l10n.settings_appLockRecovery,
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 11,
                height: 1.45,
                color: Ember.muted.withValues(alpha: 0.85)),
          ),
        ],
      ),
    );
  }
}
