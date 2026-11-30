// lib/widgets/home/account_circles.dart
// Accounts as a 2D packed bubble cluster under Net Worth: each circle is sized
// by its balance, shows name + balance + transaction count for the shared
// period, and drifts in a slow orbit that pauses while a finger is on it.
// Tapping a bubble opens the account's details & history (edit lives there).
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../shared_widgets.dart' show accountChildrenByParent;
import '../../providers/app_provider.dart';
import '../../screens/account_detail_screen.dart';
import '../../theme/app_theme.dart';
import '../../utils/haptics.dart';

class AccountCircles extends StatefulWidget {
  const AccountCircles({super.key});

  /// Orbital motion switch. Off in debug builds so widget tests settle
  /// (a repeating ticker never does); on in the release APK the user installs.
  static bool motionEnabled = !kDebugMode;

  @override
  State<AccountCircles> createState() => _AccountCirclesState();
}

class _AccountCirclesState extends State<AccountCircles>
    with SingleTickerProviderStateMixin {
  static const double _minR = 30;
  static const double _maxR = 52;
  static const double _gap = 7;

  late final AnimationController _orbit;
  bool _paused = false;
  int _resumeToken = 0;

  @override
  void initState() {
    super.initState();
    _orbit = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 22),
    );
    if (AccountCircles.motionEnabled) _orbit.repeat();
  }

  @override
  void dispose() {
    _orbit.dispose();
    super.dispose();
  }

  void _pause() {
    if (_paused || !AccountCircles.motionEnabled) return;
    _paused = true;
    _resumeToken++;
    _orbit.stop();
  }

  void _resumeSoon() {
    if (!AccountCircles.motionEnabled) return;
    final token = ++_resumeToken;
    Future.delayed(const Duration(milliseconds: 900), () {
      if (!mounted || token != _resumeToken) return;
      _paused = false;
      _orbit.repeat();
    });
  }

  double _balanceOf(AppProvider app, Account a) =>
      a.type == 'bank' ? app.getBankTotalBalance(a.id) : a.balance;

  int _txCount(AppProvider app, Account a) {
    final range = app.periodRange;
    final from = range.from;
    final to = range.to?.add(const Duration(days: 1));
    var n = 0;
    for (final t in app.transactions) {
      if ((t.paidViaAccountId ?? t.accountId) != a.id) continue;
      if (from != null && t.date.isBefore(from)) continue;
      if (to != null && !t.date.isBefore(to)) continue;
      n++;
    }
    return n;
  }

  double _heightFor(int count) {
    if (count <= 1) return 170;
    if (count <= 2) return 190;
    if (count <= 4) return 250;
    if (count <= 6) return 300;
    if (count <= 9) return 340;
    return 380;
  }

  /// Packs circles (largest first) into [size] with a spiral search. Returns an
  /// empty list when they do not fit, so the caller can shrink and retry.
  List<Offset> _pack(List<double> radii, Size size) {
    final placed = <Offset>[];
    for (var i = 0; i < radii.length; i++) {
      final r = radii[i];
      Offset? spot;
      for (var step = 0; step < 3000; step++) {
        final angle = step * 0.42;
        final dist = 2.2 * step * 0.55;
        final cand = Offset(
          size.width / 2 + dist * math.cos(angle),
          size.height / 2 + dist * 0.8 * math.sin(angle),
        );
        if (cand.dx - r < _gap / 2 || cand.dx + r > size.width - _gap / 2) {
          continue;
        }
        if (cand.dy - r < _gap / 2 || cand.dy + r > size.height - _gap / 2) {
          continue;
        }
        var ok = true;
        for (var j = 0; j < placed.length; j++) {
          if ((cand - placed[j]).distance < r + radii[j] + _gap) {
            ok = false;
            break;
          }
        }
        if (ok) {
          spot = cand;
          break;
        }
      }
      if (spot == null) return const <Offset>[];
      placed.add(spot);
    }
    return placed;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final cs = Theme.of(context).colorScheme;
    final hideBalance = app.settings.hideBalance;

    final allRegular =
        app.accounts.where((a) => !a.isCard && !a.isPaylater).toList();
    final childIds = {
      for (final l in accountChildrenByParent(allRegular).values)
        for (final c in l) c.id
    };
    final accounts =
        allRegular.where((a) => !childIds.contains(a.id)).toList();
    if (accounts.isEmpty) return const SizedBox.shrink();

    final balances = accounts.map((a) => _balanceOf(app, a).abs()).toList();
    final maxBal = balances.fold<double>(0, math.max);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
          child: Text(
            l10n.home_accounts,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final size = Size(
                constraints.maxWidth,
                _heightFor(accounts.length),
              );
              final weights = [
                for (var i = 0; i < accounts.length; i++)
                  maxBal <= 0 ? 0.35 : (balances[i] / maxBal),
              ];
              // Sort by size so the biggest bubbles get the centre spots.
              final order = List<int>.generate(accounts.length, (i) => i)
                ..sort((a, b) => weights[b].compareTo(weights[a]));

              List<Offset> spots = const [];
              List<double> radii = const [];
              for (var attempt = 0; attempt < 7; attempt++) {
                final scale = 1.0 - attempt * 0.11;
                radii = [
                  for (final w in order)
                    (_minR + (_maxR - _minR) * math.sqrt(w)) * scale,
                ];
                spots = _pack(radii, size);
                if (spots.isNotEmpty) break;
              }
              if (spots.isEmpty) return const SizedBox(height: 12);

              final byIndex = <int, int>{};
              for (var k = 0; k < order.length; k++) {
                byIndex[order[k]] = k;
              }

              return Listener(
                onPointerDown: (_) => _pause(),
                onPointerUp: (_) => _resumeSoon(),
                onPointerCancel: (_) => _resumeSoon(),
                child: SizedBox(
                  height: size.height,
                  width: size.width,
                  child: AnimatedBuilder(
                    animation: _orbit,
                    builder: (context, _) {
                      final t = _orbit.value * 2 * math.pi;
                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          for (var i = 0; i < accounts.length; i++)
                            _bubble(
                              context: context,
                              app: app,
                              l10n: l10n,
                              cs: cs,
                              account: accounts[i],
                              balance: balances[i],
                              hideBalance: hideBalance,
                              center: spots[byIndex[i]!],
                              radius: radii[byIndex[i]!],
                              phase: i * 1.7,
                              t: t,
                            ),
                        ],
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _bubble({
    required BuildContext context,
    required AppProvider app,
    required AppLocalizations l10n,
    required ColorScheme cs,
    required Account account,
    required double balance,
    required bool hideBalance,
    required Offset center,
    required double radius,
    required double phase,
    required double t,
  }) {
    // Slow orbital drift; the amplitude stays well inside the packing gap so
    // bubbles never collide.
    final amp = (radius * 0.05).clamp(1.5, 3.5);
    final dx = amp * math.sin(t + phase);
    final dy = amp * math.cos(t * 0.8 + phase * 1.3);
    final d = radius * 2;
    final color = Color(account.colorValue);
    final count = _txCount(app, account);

    return Positioned(
      left: center.dx - radius + dx,
      top: center.dy - radius + dy,
      width: d,
      height: d,
      child: GestureDetector(
        onTap: () {
          AppHaptics.tap(context, HapticStrength.light);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AccountDetailScreen(accountId: account.id),
            ),
          );
        },
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [color.withValues(alpha: 0.9), color],
            ),
            border: Border.all(color: cs.surface, width: 2.5),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.28),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(radius * 0.22),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  account.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: radius > 42 ? 11.5 : 10,
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  hideBalance ? '• • •' : formatAmount(balance, account.currency),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: radius > 44 ? 14 : (radius > 36 ? 12 : 10.5),
                    fontWeight: FontWeight.w900,
                    height: 1.1,
                  ),
                ),
                if (radius >= 38)
                  Text(
                    l10n.home_transactionsCount(count),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.78),
                      fontSize: 8.5,
                      fontWeight: FontWeight.w600,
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
