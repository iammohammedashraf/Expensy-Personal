// The notification, on a device, through the app's own notifier.
//
// This runs inside the "Emulator tests" job, driven by tool/emulator_checks.sh:
// the script watches this test's output, reads the shade back with
// `dumpsys notification`, taps the notice with `input tap`, and the test then
// asserts that the card the tap asks for is on the screen. Nothing here is
// assumed: the post is proven by the shade, and the tap by the sheet.
import 'dart:isolate';

import 'package:expensy/main.dart' as app;
import 'package:expensy/services/update_notifier.dart';
import 'package:expensy/services/update_service.dart';
import 'package:expensy/widgets/update_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

/// The version the harness tells the app about. Higher than any real build, so
/// the notifier treats it as newer without the network being involved.
const String kSyntheticVersion = '99.0.0.0.999';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the notice posts to the shade, and its tap opens the card',
      (tester) async {
    app.main();
    final deadline = DateTime.now().add(const Duration(minutes: 2));
    while (find.byType(app.ExpensyApp).evaluate().isEmpty) {
      if (DateTime.now().isAfter(deadline)) {
        fail('ExpensyApp did not appear within 2 minutes of launch');
      }
      await tester.pump(const Duration(milliseconds: 500));
    }
    // Bounded pumps, not pumpAndSettle: the live app keeps scheduling frames,
    // and pumpAndSettle waits for a quiet tree that never comes. A slow frame
    // must not read as a failure here.
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 250));
    }

    // Breadcrumbs. The first device run that tried this sat silent for seven
    // minutes and named no call, so every step from here on prints before it
    // waits. The lines are the only thing that tells a hang from a slow frame.
    debugPrint('QIRSH_STEP test: isolate ${Isolate.current.debugName ?? 'unnamed'}');

    final notifier = UpdateNotifier.instance;
    // The app wires the tap channel at startup; this is the same call, so the
    // tap the harness sends lands on the real listener.
    debugPrint('QIRSH_STEP test: asking notifier.initialize');
    await notifier.initialize().timeout(const Duration(seconds: 30),
        onTimeout: () {
      debugPrint('QIRSH_STEP test: notifier.initialize did not return in 30s');
      return false;
    });
    debugPrint('QIRSH_STEP test: notifier.initialize returned');

    // The app asks the system for POST_NOTIFICATIONS from its own launch
    // check, and that dialog is answered from outside this process: the
    // harness grants the permission or taps Allow. Asking a second time from
    // here would sit behind the first request and never come back, so wait for
    // the answer instead of racing it. This is the hang that cost two runs.
    var allowed = await notifier.announcer.hasPermission();
    final permissionDeadline = DateTime.now().add(const Duration(minutes: 2));
    while (!allowed && DateTime.now().isBefore(permissionDeadline)) {
      await tester.pump(const Duration(milliseconds: 500));
      allowed = await notifier.announcer.hasPermission();
    }
    debugPrint('QIRSH_STEP test: notifications allowed=$allowed');
    expect(allowed, isTrue,
        reason: 'the device reports notifications disabled: the harness grants '
            'POST_NOTIFICATIONS and answers the system dialog, so a false here '
            'means the grant did not reach the app');

    debugPrint('QIRSH_STEP test: handing the answer to notifier.run');
    final result = await notifier.run(
      answer: UpdateCheck(
        release: UpdateRelease(
          version: kSyntheticVersion,
          notes: 'A newer build is ready.',
          assetName: 'Qirsh-v$kSyntheticVersion.apk',
          assetUrl: Uri.parse(
              'https://github.com/iammohammedashraf/qirsh/releases/download/qirsh/Qirsh-v$kSyntheticVersion.apk'),
          assetSize: 1,
        ),
      ),
    ).timeout(const Duration(seconds: 120), onTimeout: () {
      debugPrint('QIRSH_STEP test: notifier.run did not return in 120s');
      return const UpdateNoticeResult();
    });
    debugPrint('QIRSH_STEP test: notifier.run returned '
        'posted=${result.posted} needsPermission=${result.needsPermission}');

    // Path one: the post itself. If the permission is missing the notifier
    // says so instead of posting, and the harness reads that here.
    expect(result.needsPermission, isFalse,
        reason: 'the harness grants POST_NOTIFICATIONS before this runs');
    expect(result.posted, isTrue,
        reason: 'the notice was posted (posted=${result.posted}, '
            'needsPermission=${result.needsPermission}, '
            'alreadyAnnounced=${result.alreadyAnnounced}, '
            'version=${result.version})');
    // The harness reads the shade after this line and fails the job when the
    // text is not in it.
    debugPrint('QIRSH_NOTICE_POSTED $kSyntheticVersion');

    // Path two and three: the tap the harness sends, and the card it opens.
    // The app answers a tap by showing the update card; this waits for it.
    final tapDeadline = DateTime.now().add(const Duration(minutes: 3));
    var opened = false;
    while (DateTime.now().isBefore(tapDeadline)) {
      await tester.pump(const Duration(milliseconds: 500));
      if (find.byType(UpdateSheet).evaluate().isNotEmpty) {
        opened = true;
        break;
      }
    }
    expect(opened, isTrue,
        reason: 'the tap on the notice did not open the update card');
    debugPrint('QIRSH_NOTICE_TAPPED');
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 250));
    }
  });
}
