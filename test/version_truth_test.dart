// A frame names its own build in exactly one place: the version chip in the
// About block. That makes the chip the one thing in a picture a reader can
// check, and a picture that names the wrong build is worse than no picture.
// These two keep it honest: the number the app displays has to be the number
// it was built as, and no render test may hand its frame a version of its own.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:expensy/utils/app_version.dart';

/// A mock written as a literal, and not a pubspec read: `startsWith('version:')`
/// is how every one of these files finds the build number, and it is not a
/// version of its own.
final RegExp _literalMock =
    RegExp(r'''^\s*(version|buildNumber):\s*['"]''', multiLine: true);

void main() {
  test('the literal check sees a mock and not a pubspec read', () {
    expect(_literalMock.hasMatch("      version: '1.10.22',"), isTrue);
    expect(_literalMock.hasMatch("      buildNumber: '67',"), isTrue);
    expect(
        _literalMock
            .hasMatch("firstWhere((l) => l.startsWith('version:'))"),
        isFalse);
  });

  test('the display version is the version and the build it was built as', () {
    final line = File('pubspec.yaml')
        .readAsLinesSync()
        .firstWhere((l) => l.startsWith('version:'));
    final spec = line.split(':').last.trim(); // 1.22.1+132
    final pubspecVersion = spec.split('+').first;
    final buildNumber = spec.split('+').last;

    final groups = kAppVersion.split('.'); // 1.A.B.C.D
    expect(groups.length, 5,
        reason: 'the display version is 1.A.B.C.D, got "$kAppVersion"');
    expect(groups.take(3).join('.'), pubspecVersion,
        reason: 'the first three groups are the pubspec version');
    expect(groups.last, buildNumber,
        reason: 'the last group is the install counter, '
            'which is the pubspec build number');
  });

  test('no frame mocks a version of its own', () {
    final offenders = <String>[];
    final literal = _literalMock;
    for (final entity in Directory('test').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final text = entity.readAsStringSync();
      // This file carries the samples the rule test feeds the check, so it is
      // not a frame and cannot mock a build.
      if (entity.path.endsWith('version_truth_test.dart')) continue;
      if (!text.contains('PackageInfo.setMockInitialValues')) continue;
      if (literal.hasMatch(text)) offenders.add(entity.path);
    }
    expect(offenders, isEmpty,
        reason: 'fill the mock from kAppVersion and pubspec.yaml instead of a '
            'literal, so a frame cannot draw a build it was not drawn from');
  });
}
