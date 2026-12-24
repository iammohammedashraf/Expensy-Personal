// The notification, on a device, through the app's own notifier.
//
// This runs inside the "Emulator tests" job, driven by tool/emulator_checks.sh:
// the script watches this test's output, reads the shade back with
// `dumpsys notification`, taps the notice with `input tap`, and the test then
// asserts that the card the tap asks for is on the screen. Nothing here is
// assumed: the post is proven by the shade, and the tap by the sheet.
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

    final notifier = UpdateNotifier.instance;
    // The app wires the tap channel at startup; this is the same call, so the
    // tap the harness sends lands on the real listener.
    await notifier.initialize();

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
    );

    // Path one: the post itself. If the permission is missing the notifier
    // says so instead of posting, and the harness reads that here.
    expect(result.needsPermission, isFalse,
        reason: 'the harness grants POST_NOTIFICATIONS before this runs');
    expect(result.posted, isTrue, reason: 'the notice was posted');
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
