// The in-app updater hands the downloaded APK to Android's own installer
// through a FileProvider, and a FileProvider only shares directories it has a
// root for. The download used to land in the app's *code* cache, which no root
// covers, so every install since the updater shipped failed with "Failed to
// find configured root that contains .../code_cache/qirsh-update/...".
//
// The installer call itself cannot be exercised off a device, so these tests
// read the two things that decide it: the folder the download lands in, and the
// roots the provider declares. They fail when the folder moves somewhere the
// provider cannot reach, which is exactly the state that shipped.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:expensy/services/update_service.dart';

/// [source] with its comments removed: a comment that names a call is not a
/// call, and the note in update_service.dart deliberately names the one that
/// broke the install.
String _code(String source) {
  var out = source.replaceAll(RegExp(r'/\*[\s\S]*?\*/'), '');
  out = out.replaceAll(RegExp(r'//[^\n]*'), '');
  return out;
}

/// Every root the updater's provider declares, as a path under the app's data
/// directory, with the kind of directory it maps to.
List<String> _declaredRoots() {
  final xml =
      File('android/app/src/main/res/xml/updater_paths.xml').readAsStringSync();
  final out = <String>[];
  for (final m in RegExp(r'<(cache-path|files-path|external-path)\b[^>]*path="([^"]*)"')
      .allMatches(xml)) {
    out.add('${m.group(1)}:${m.group(2)}');
  }
  return out;
}

void main() {
  test('the folder the update lands in has a provider root behind it', () {
    final roots = _declaredRoots();
    expect(
      roots,
      contains('files-path:${UpdateService.updateFolderName}/'),
      reason: 'the APK is shared through this provider; a folder with no root '
          'is a failed install on the device',
    );
  });

  test('the download is taken from the files dir, which the system does not reclaim', () {
    final code = _code(File('lib/services/update_service.dart').readAsStringSync());
    expect(
      code.contains('getApplicationSupportDirectory()'),
      isTrue,
      reason: 'the files directory is what files-path maps to, and the system '
          'does not clear it between the download and the install tap',
    );
    expect(
      code.contains('getTemporaryDirectory()'),
      isFalse,
      reason: 'the cache directory can be reclaimed before he taps install',
    );
    expect(
      code.contains('Directory.systemTemp'),
      isFalse,
      reason: 'systemTemp is code_cache on Android and the provider has no root for it',
    );
  });

  test('a previous download is removed before a new one starts', () {
    final code = _code(File('lib/services/update_service.dart').readAsStringSync());
    expect(
      code.contains("endsWith('.apk')") && code.contains('await entry.delete()'),
      isTrue,
      reason: 'an APK left in the files directory stays until something removes it',
    );
  });

  test('the guard reads code, not comments', () {
    expect(_code('// Directory.systemTemp is code_cache').contains('Directory.systemTemp'),
        isFalse);
    expect(_code('final d = Directory.systemTemp;').contains('Directory.systemTemp'),
        isTrue);
  });
}
