import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/changelog.dart' as tool;

const String sample = '''
# Changelog

<!-- works
one-figure:
  en: One Figure
  ar: رقم واحد
  opened: 1.22.0.0
-->

## [1.22.1.2.132] - 2026-12-22 · one-figure

### Added
- **The updater installs again.** It lands in the app's files directory now.

## [1.22.1.2.131] - 2026-12-21 · one-figure

### Fixed
- **The accounts row carries both.** The balance is the row's figure again.

<!-- ar -->
# سجل التغيير

<!-- works
one-figure:
  en: One Figure
  ar: رقم واحد
  opened: 1.22.0.0
-->

## [1.22.1.2.132] - 2026-12-22 · one-figure

### جديد
- **المحدّث بيرجع يثبّت.** بينزل في فولدر التطبيق دلوقتي.

## [1.22.1.2.131] - 2026-12-21 · one-figure

### اتصلح
- **سطر الحساب بقى شايل الاتنين.** الرصيد رجع هو رقم السطر.
''';

void main() {
  test('one entry per build, newest first, both languages paired', () {
    final record = tool.parseRecord(sample);
    tool.validate(record);

    expect(record.entries.length, 2);
    expect(record.latest.version, '1.22.1.2.132');
    expect(record.latest.build, '132');
    expect(record.latest.releaseVersion, '1.22.1.2');
    expect(record.latest.tag, 'v1.22.1.2.132');
    expect(record.latest.lines.first.title, 'The updater installs again');
    expect(record.latest.lines.first.detail, contains('files directory'));
    expect(record.latest.lines.first.titleAr, contains('المحدّث'));
  });

  test('a name used by two works is refused', () {
    final broken = sample.replaceAll('en: One Figure\n  ar: رقم واحد\n  opened: 1.22.0.0\n-->\n\n## [1.22.1.2.132]',
        'en: One Figure\n  ar: رقم واحد\n  opened: 1.22.0.0\nother:\n  en: One Figure\n  ar: تاني\n  opened: 1.22.0.0\n-->\n\n## [1.22.1.2.132]');
    expect(() => tool.parseRecord(broken), throwsA(isA<tool.ChangelogException>()));
  });

  test('an Arabic half with a missing line is refused', () {
    final broken = sample.replaceFirst('- **سطر الحساب بقى شايل الاتنين.** الرصيد رجع هو رقم السطر.\n', '');
    expect(() => tool.parseRecord(broken), throwsA(isA<tool.ChangelogException>()));
  });

  test('versions that are not strictly newest-first are refused', () {
    final record = tool.parseRecord(sample);
    final swapped = tool.Record(record.works, record.entries.reversed.toList());
    expect(() => tool.validate(swapped), throwsA(isA<tool.ChangelogException>()));
  });

  test('a line pointing at a work the table has not got is refused', () {
    final broken = sample.replaceFirst('The balance is the row\'s figure again.',
        'The balance is the row\'s figure again. <!-- work: ghost -->');
    expect(() => tool.parseRecord(broken), throwsA(isA<tool.ChangelogException>()));
  });

  test('the committed generated file matches the record, or the gate fails', () {
    final record = tool.parseRecord(File('CHANGELOG.md').readAsStringSync());
    tool.validate(record);
    final want = tool.generateDart(record);
    final have = File('lib/generated/changelog.g.dart').readAsStringSync();
    expect(have, want, reason: 'run: dart run tool/changelog.dart');
  });

  test('the four version places agree with the record', () {
    final record = tool.parseRecord(File('CHANGELOG.md').readAsStringSync());
    final latest = record.latest;

    final appVersion = File('lib/utils/app_version.dart').readAsStringSync();
    expect(appVersion, contains("kAppVersion = '${latest.version}'"));
    expect(appVersion, contains('kAppBuild = ${latest.build}'));

    final pubspec = File('pubspec.yaml').readAsStringSync();
    final three = latest.version.split('.').take(3).join('.');
    expect(pubspec, contains('version: $three+${latest.build}'));

    final gradle = File('android/app/build.gradle').readAsStringSync();
    expect(gradle, contains('versionName = "${latest.version}"'));

    final settings = File('lib/screens/settings_screen.dart').readAsStringSync();
    expect(settings, contains("'v\$kAppVersion · b\$kAppBuild'"));
  });

  test('the release body and the asset names come from the same record', () {
    final record = tool.parseRecord(sample);
    final body = tool.generateReleaseBody(record, record.latest);
    expect(body, contains('## One Figure'));
    expect(body, contains('`1.22.1.2.132`'));
    expect(body, contains('### Added'));
    // Both halves, split by the marker the app reads. The Arabic half's own
    // heading is content: nothing cuts the body at a heading any more.
    final halves = body.split('<!-- ar -->');
    expect(halves.length, 2, reason: 'the body carries one marker, not zero or two');
    expect(halves[1], contains('رقم واحد'));
    expect(halves[1], contains('### مضاف'));
    expect(halves[1], contains('المحدّث'));
    expect(halves[0], isNot(contains('المحدّث')),
        reason: 'the English half carries no Arabic');

    final out = tool.outputs(record);
    expect(out['tag'], 'v1.22.1.2.132');
    expect(out['name'], 'Qirsh 1.22.1.2 · One Figure');
    expect(out['asset'], 'Qirsh-v1.22.1.2.132.apk');
  });

  test('every heading in the committed record is one of the four kinds', () {
    // The Arabic half used to carry English headings, and the old Arabic
    // spellings, so an Arabic screen read English. They are his four words
    // now, for every entry already in the record, not only for new ones.
    final record = File('CHANGELOG.md').readAsStringSync();
    final halves = record.split('<!-- ar -->');
    expect(halves.length, 2);
    final arHeadings = RegExp(r'^### (.+)$', multiLine: true)
        .allMatches(halves[1])
        .map((m) => m.group(1)!.trim())
        .toSet();
    expect(arHeadings, isNotEmpty);
    expect(arHeadings.difference(tool.kKindAr.values.toSet()), isEmpty,
        reason: 'an Arabic heading is not one of his four words');
    final enHeadings = RegExp(r'^### (.+)$', multiLine: true)
        .allMatches(halves[0])
        .map((m) => m.group(1)!.trim())
        .toSet();
    expect(enHeadings.difference(tool.kKinds.toSet()), isEmpty);
    // The old spellings still parse, so nothing written before this build is
    // lost if it ever comes back.
    expect(tool.kKindArOld['اتصلح'], 'Fixed');
  });

  test('a bold lead-in keeps its own punctuation, in both languages', () {
    const comma = '''
# Changelog

<!-- works
one-figure:
  en: One Figure
  ar: رقم واحد
  opened: 1.22.0.0
-->

## [1.22.1.2.132] - 2026-12-22 · one-figure

### Changed
- **About prints the number once**, in the short form, with the counter read as a counter.

<!-- ar -->
# سجل التغيير

<!-- works
one-figure:
  en: One Figure
  ar: رقم واحد
  opened: 1.22.0.0
-->

## [1.22.1.2.132] - 2026-12-22 · one-figure

### اتغير
- **About بيطبع الرقم مرة واحدة**، بالشكل القصير، والعدّاد بيتقرا عدّاد.
''';
    final record = tool.parseRecord(comma);
    tool.validate(record);
    final line = record.latest.lines.first;
    expect(line.title, 'About prints the number once');
    expect(line.detail, startsWith('in the short form'));
    expect(line.detail, isNot(startsWith(',')));
    expect(line.sep, ', ');
    expect(line.titleAr, 'About بيطبع الرقم مرة واحدة');
    expect(line.detailAr, startsWith('بالشكل القصير'));
    expect(line.sepAr, '، ');

    final body = tool.generateReleaseBody(record, record.latest);
    expect(body, contains('- About prints the number once, in the short form'));
    expect(body, isNot(contains('once. ,')));
    expect(body, isNot(contains('واحدة ،')));
  });
}
