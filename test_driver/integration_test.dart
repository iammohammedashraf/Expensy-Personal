// Host side of the emulator tests: saves screenshots taken by the app tests.
import 'dart:io';
import 'package:integration_test/integration_test_driver_extended.dart';

Future<void> main() async {
  await integrationDriver(
    onScreenshot: (String name, List<int> bytes,
        [Map<String, Object?>? args]) async {
      final f = File('screenshots_out/$name.png');
      await f.create(recursive: true);
      await f.writeAsBytes(bytes);
      return true;
    },
  );
}
