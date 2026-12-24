// The one writer of everything that carries a version or a change.
//
// Source of truth: CHANGELOG.md (the record). From it this tool writes
//   1. lib/generated/changelog.g.dart  - the record the app reads, both languages
//   2. lib/utils/app_version.dart      - kAppVersion, kAppVersionName, kAppBuild
//   3. pubspec.yaml                    - version: a.b.c+build
//   4. android/app/build.gradle        - versionName
//   5. lib/screens/settings_screen.dart- the About string, short form once
//   6. the release body and the tag / asset names, when asked
//
// `--check` writes nothing: it recomputes every one of those and fails (exit 1)
// when any of them disagrees with the record, so the gate cannot pass on drift.
//
// Pure dart:io. No packages, no network.
import 'dart:io';

const String kSource = 'CHANGELOG.md';
const String kGenerated = 'lib/generated/changelog.g.dart';
const String kAppVersionFile = 'lib/utils/app_version.dart';
const String kPubspec = 'pubspec.yaml';
const String kGradle = 'android/app/build.gradle';
const String kSettings = 'lib/screens/settings_screen.dart';
const List<String> kKinds = <String>['Added', 'Changed', 'Fixed', 'Removed'];
const Map<String, String> kKindAr = <String, String>{
  'Added': 'مضاف',
  'Changed': 'متغير',
  'Fixed': 'مصلح',
  'Removed': 'محذوف',
};

/// The Arabic headings the record used before this build. They are accepted so
/// the history keeps parsing, and they are never written again.
const Map<String, String> kKindArOld = <String, String>{
  'جديد': 'Added',
  'اتغير': 'Changed',
  'اتصلح': 'Fixed',
  'اتشال': 'Removed',
};

class ChangelogException implements Exception {
  ChangelogException(this.message);
  final String message;
  @override
  String toString() => message;
}

class Work {
  Work(this.key, this.en, this.ar, this.opened);
  final String key;
  final String en;
  final String ar;
  final String opened;
}

class Line {
  Line(this.kind, this.title, this.detail, this.titleAr, this.detailAr,
      this.work, this.sep, this.sepAr);
  final String kind;
  final String title;
  final String detail;
  final String titleAr;
  final String detailAr;
  final String? work;

  /// What joins the bold lead-in to its sentence in the source: ', ', '. ' or
  /// ' '. The record writes "**A thing**, and what it does", and the release
  /// body has to read that way too - not "A thing. , and what it does".
  final String sep;

  /// The same join in the Arabic half, which writes its own comma.
  final String sepAr;
}

class Entry {
  Entry(this.version, this.date, this.work, this.lines) : card = work;
  final String version;
  final String date;
  final String work;
  final List<Line> lines;

  /// The card this build sits in: the work key of the build that started the
  /// subject. Its own key unless the record's cards table says otherwise, so a
  /// build that refined a subject draws inside that subject's card while
  /// keeping its own name as the section's name.
  String card;

  String get releaseVersion => version.split('.').take(4).join('.');
  String get build => version.split('.').last;
  /// The tag names the build, not only the release: the workflow reads the
  /// version name and the version code from it, and a four-part tag cannot
  /// carry the build number. The release number is still the first four
  /// groups; the tag is just the one place that says which build it is.
  String get tag => 'v$version';
}

class Record {
  Record(this.works, this.entries);
  final Map<String, Work> works;
  final List<Entry> entries; // newest first
  Entry get latest => entries.first;
  Entry? byVersion(String v) {
    for (final e in entries) {
      if (e.version == v) return e;
    }
    return null;
  }
}

// ---------------------------------------------------------------- parsing

Record parseRecord(String text) {
  final arSplit = text.split('<!-- ar -->');
  final en = arSplit[0];
  final ar = arSplit.length > 1 ? arSplit[1] : '';

  final works = <String, Work>{};
  final worksMatch =
      RegExp(r'<!--\s*works([\s\S]*?)-->', multiLine: true).firstMatch(en);
  if (worksMatch == null) {
    throw ChangelogException('$kSource: the works table is missing.');
  }
  String? key;
  final fields = <String, String>{};
  void flush() {
    if (key == null) return;
    for (final f in <String>['en', 'ar', 'opened']) {
      if ((fields[f] ?? '').isEmpty) {
        throw ChangelogException('$kSource: work "$key" has no $f.');
      }
    }
    works[key!] = Work(key!, fields['en']!, fields['ar']!, fields['opened']!);
    fields.clear();
  }

  for (final raw in worksMatch.group(1)!.split('\n')) {
    final line = raw.trimRight();
    if (line.trim().isEmpty) continue;
    if (!line.startsWith(' ')) {
      flush();
      key = line.trim().replaceAll(':', '');
      if (works.containsKey(key)) {
        throw ChangelogException('$kSource: work key "$key" is written twice.');
      }
      continue;
    }
    final parts = line.trim().split(':');
    if (parts.length < 2) {
      throw ChangelogException('$kSource: cannot read "$line" in the works table.');
    }
    fields[parts.first.trim()] = parts.skip(1).join(':').trim();
  }
  flush();

  // The cards table: which builds sit in one card, and which card names them.
  // It lists versions, not work keys, because a subject can be opened again
  // later: 135 and 136 continue One Ledger, and 124 is still its own build.
  // A card is named for the build that started it, so the card key is the work
  // key of one of the versions it lists. A build not named here is its own card.
  final cardOfVersion = <String, String>{};
  final cardsMatch =
      RegExp(r'<!--\s*cards([\s\S]*?)-->', multiLine: true).firstMatch(en);
  if (cardsMatch != null) {
    for (final raw in cardsMatch.group(1)!.split('\n')) {
      final line = raw.trim();
      if (line.isEmpty) continue;
      final parts = line.split(':');
      if (parts.length < 2) {
        throw ChangelogException('$kSource: cannot read "$line" in the cards table.');
      }
      final cardKey = parts.first.trim();
      final members = parts
          .skip(1)
          .join(':')
          .trim()
          .split(RegExp(r'\s+'))
          .where((m) => m.isNotEmpty)
          .toList();
      if (!works.containsKey(cardKey)) {
        throw ChangelogException(
            '$kSource: card "$cardKey" is not a work in the works table.');
      }
      for (final m in members) {
        final prior = cardOfVersion[m];
        if (prior != null && prior != cardKey) {
          throw ChangelogException(
              '$kSource: build $m sits in two cards: $prior and $cardKey.');
        }
        cardOfVersion[m] = cardKey;
      }
    }
  }

  final seenNames = <String, String>{};
  for (final w in works.values) {
    final prior = seenNames[w.en.toLowerCase()];
    if (prior != null) {
      throw ChangelogException(
          '$kSource: "${w.en}" names both $prior and ${w.key}. One name, one work.');
    }
    seenNames[w.en.toLowerCase()] = w.key;
  }

  List<Entry> readEntries(String body) {
    final out = <Entry>[];
    final header = RegExp(r'^## \[([0-9.]+)\] - (\S+)(?: · (\S+))?\s*$');
    Entry? current;
    String? kind;
    final buffer = <String>[];
    void closeLine() {
      if (buffer.isEmpty) return;
      final raw = buffer.join(' ').trim();
      buffer.clear();
      String? work;
      final workTag = RegExp(r'<!--\s*work:\s*([a-z0-9-]+)\s*-->').firstMatch(raw);
      var text = raw;
      if (workTag != null) {
        work = workTag.group(1);
        text = text.replaceAll(workTag.group(0)!, '').trim();
      }
      if (!text.startsWith('- ')) {
        throw ChangelogException('$kSource: a line under $kind does not start with "- ".');
      }
      text = text.substring(2).trim();
      final bold = RegExp(r'^\*\*(.+?)\*\*(\s*)');
      final m = bold.firstMatch(text);
      String title;
      String detail;
      String sep;
      if (m != null) {
        title = m.group(1)!.trim();
        final endedWithStop = title.endsWith('.');
        if (endedWithStop) title = title.substring(0, title.length - 1);
        var rest = text.substring(m.end).trimLeft();
        // The punctuation after the lead-in belongs between the lead-in and
        // the sentence, wherever it was written: inside the bold, or after it.
        if (rest.startsWith(',') || rest.startsWith('،')) {
          sep = '${rest[0]} ';
          rest = rest.substring(1).trimLeft();
        } else if (rest.startsWith('.')) {
          sep = '. ';
          rest = rest.substring(1).trimLeft();
        } else if (endedWithStop) {
          sep = '. ';
        } else {
          sep = ' ';
        }
        detail = rest;
      } else {
        title = text;
        detail = '';
        sep = '';
      }
      if (title.isEmpty) {
        throw ChangelogException('$kSource: an empty line under $kind.');
      }
      if (detail.endsWith('.')) detail = detail.substring(0, detail.length - 1);
      if (work != null && !works.containsKey(work)) {
        throw ChangelogException(
            '$kSource: a line points at work "$work", which the works table has not got.');
      }
      current!.lines.add(Line(kind!, title, detail, '', '', work, sep, sep));
    }

    for (final raw in body.split('\n')) {
      final line = raw.trimRight();
      final h = header.firstMatch(line);
      if (h != null) {
        closeLine();
        current = Entry(h.group(1)!, h.group(2)!, h.group(3) ?? '', <Line>[]);
        out.add(current!);
        kind = null;
        continue;
      }
      if (line.startsWith('### ')) {
        closeLine();
        final k = line.substring(4).trim();
        final canon = kKinds.contains(k)
            ? k
            : (kKindAr.entries
                    .where((e) => e.value == k)
                    .map((e) => e.key)
                    .firstOrNull ??
                kKindArOld[k]);
        if (canon == null) {
          throw ChangelogException(
              '$kSource: "$k" is not one of ${kKinds.join(', ')}.');
        }
        kind = canon;
        continue;
      }
      if (line.startsWith('# ') || line.startsWith('[')) {
        closeLine();
        kind = null;
        continue;
      }
      if (line.trim().isEmpty) {
        closeLine();
        continue;
      }
      if (kind == null) {
        if (line.startsWith('- ')) {
          throw ChangelogException('$kSource: a line sits outside a kind section.');
        }
        continue;
      }
      // A bullet starts a line; anything else that is not blank continues the
      // one before it. Without this, consecutive bullets with no blank line
      // between them run together into one line, which is how three separate
      // changes became a single sentence.
      if (line.startsWith('- ')) closeLine();
      buffer.add(line.trim());
    }
    closeLine();
    return out;
  }

  final enEntries = readEntries(en);
  final arEntries = readEntries(ar);
  if (enEntries.isEmpty) throw ChangelogException('$kSource: no versions.');
  if (enEntries.length != arEntries.length) {
    throw ChangelogException(
        '$kSource: ${enEntries.length} versions in English and ${arEntries.length} in Arabic.');
  }
  for (var i = 0; i < enEntries.length; i++) {
    final e = enEntries[i];
    final a = arEntries[i];
    if (e.version != a.version) {
      throw ChangelogException(
          '$kSource: Arabic has ${a.version} where English has ${e.version}.');
    }
    if (e.lines.length != a.lines.length) {
      throw ChangelogException(
          '$kSource: ${e.version} has ${e.lines.length} lines in English and ${a.lines.length} in Arabic.');
    }
    final merged = <Line>[];
    for (var j = 0; j < e.lines.length; j++) {
      final line = e.lines[j];
      final arLine = a.lines[j];
      if (line.kind != arLine.kind) {
        throw ChangelogException(
            '$kSource: ${e.version} line ${j + 1} is under ${line.kind} in English and ${arLine.kind} in Arabic.');
      }
      merged.add(Line(line.kind, line.title, line.detail, arLine.title,
          arLine.detail, line.work, line.sep, arLine.sep));
    }
    enEntries[i] = Entry(e.version, e.date, e.work, merged);
  }
  for (final e in enEntries) {
    e.card = cardOfVersion[e.version] ?? e.work;
  }
  for (final cardKey in cardOfVersion.values.toSet()) {
    final named = enEntries.any(
        (e) => e.version == cardKey || (e.card == cardKey && e.work == cardKey));
    if (!named) {
      throw ChangelogException(
          '$kSource: card "$cardKey" is not named by any build it holds.');
    }
  }
  return Record(works, enEntries);
}

void validate(Record record) {
  final dateRe = RegExp(r'^\d{4}-\d{2}-\d{2}$');
  for (var i = 0; i < record.entries.length; i++) {
    final e = record.entries[i];
    if (e.version.split('.').length != 5) {
      throw ChangelogException(
          '$kSource: ${e.version} is not five groups. One entry per build, full number.');
    }
    if (!dateRe.hasMatch(e.date) && e.date != 'undated') {
      throw ChangelogException(
          '$kSource: ${e.version} has no YYYY-MM-DD date and is not marked undated.');
    }
    if (!record.works.containsKey(e.work)) {
      throw ChangelogException('$kSource: ${e.version} names work "${e.work}", which is not in the works table.');
    }
    if (e.lines.isEmpty) {
      throw ChangelogException('$kSource: ${e.version} has no lines.');
    }
    if (i > 0) {
      final prior = record.entries[i - 1].version;
      if (compareVersions(e.version, prior) >= 0) {
        throw ChangelogException(
            '$kSource: ${e.version} is not older than $prior. Newest first, no repeats.');
      }
    }
  }
}

int compareVersions(String a, String b) {
  final pa = a.split('.').map(int.parse).toList();
  final pb = b.split('.').map(int.parse).toList();
  for (var i = 0; i < 5; i++) {
    if (pa[i] != pb[i]) return pa[i] < pb[i] ? -1 : 1;
  }
  return 0;
}

// ---------------------------------------------------------------- emitting

String dartString(String s) =>
    "'${s.replaceAll(r'\', r'\\').replaceAll("'", r"\'").replaceAll('\n', ' ')}'";

String generateDart(Record record) {
  final b = StringBuffer();
  b.writeln('// GENERATED FILE - do not edit.');
  b.writeln('// Source: $kSource. Writer: dart run tool/changelog.dart');
  b.writeln('// The gate runs it with --check, so this file cannot drift from the record.');
  b.writeln('// ignore_for_file: lines_longer_than_80_chars');
  b.writeln();
  b.writeln('class ChangelogWork {');
  b.writeln('  const ChangelogWork(this.key, this.en, this.ar, this.opened);');
  b.writeln('  final String key;');
  b.writeln('  final String en;');
  b.writeln('  final String ar;');
  b.writeln('  final String opened;');
  b.writeln('}');
  b.writeln();
  b.writeln('class ChangelogLine {');
  b.writeln('  const ChangelogLine(this.kind, this.title, this.detail, this.titleAr, this.detailAr, this.work);');
  b.writeln('  final String kind;');
  b.writeln('  final String title;');
  b.writeln('  final String detail;');
  b.writeln('  final String titleAr;');
  b.writeln('  final String detailAr;');
  b.writeln('  final String? work;');
  b.writeln('}');
  b.writeln();
  b.writeln('class ChangelogEntry {');
  b.writeln('  const ChangelogEntry(this.version, this.date, this.work, this.card, this.lines);');
  b.writeln('  final String version;');
  b.writeln('  final String date;');
  b.writeln('  final String work;');
  b.writeln('  final String card;');
  b.writeln('  final List<ChangelogLine> lines;');
  b.writeln('  String get release => version.split(\'.\').take(4).join(\'.\');');
  b.writeln('  String get build => version.split(\'.\').last;');
  b.writeln('}');
  b.writeln();
  b.writeln('const String kChangelogVersion = ${dartString(record.latest.version)};');
  b.writeln('const String kChangelogBuild = ${dartString(record.latest.build)};');
  b.writeln('const String kChangelogWork = ${dartString(record.latest.work)};');
  b.writeln('const String kChangelogVersionName = ${dartString(record.works[record.latest.work]!.en)};');
  b.writeln();
  b.writeln('const Map<String, ChangelogWork> kChangelogWorks = <String, ChangelogWork>{');
  for (final w in record.works.values) {
    b.writeln('  ${dartString(w.key)}: ChangelogWork(${dartString(w.key)}, ${dartString(w.en)}, ${dartString(w.ar)}, ${dartString(w.opened)}),');
  }
  b.writeln('};');
  b.writeln();
  b.writeln('const List<ChangelogEntry> kChangelog = <ChangelogEntry>[');
  for (final e in record.entries) {
    b.writeln('  ChangelogEntry(${dartString(e.version)}, ${dartString(e.date)}, ${dartString(e.work)}, ${dartString(e.card)}, <ChangelogLine>[');
    for (final l in e.lines) {
      b.writeln('    ChangelogLine(${dartString(l.kind)}, ${dartString(l.title)}, ${dartString(l.detail)}, ${dartString(l.titleAr)}, ${dartString(l.detailAr)}, ${l.work == null ? 'null' : dartString(l.work!)}),');
    }
    b.writeln('  ]),');
  }
  b.writeln('];');
  return b.toString();
}

/// The release body: the English half, then the marker the app already reads,
/// then the Arabic half.
///
/// The marker is structure and the headings are content, which is the whole
/// point. The old extractor stopped at the next line beginning with `## `, so
/// it cut every body at its Arabic heading and published English only - and an
/// Arabic reader saw no notes at all, because the app prints nothing rather
/// than mangled English. Nothing scans headings here: the body is written whole
/// from the record, in both languages, and the app splits it on the marker.
String generateReleaseBody(Record record, Entry e) {
  final work = record.works[e.work]!;

  String half({required bool ar}) {
    final b = StringBuffer();
    b.writeln('## ${ar ? work.ar : work.en}');
    b.writeln();
    b.writeln('`${e.version}` · ${e.date}');
    b.writeln();
    for (final kind in kKinds) {
      final lines = e.lines.where((l) => l.kind == kind).toList();
      if (lines.isEmpty) continue;
      b.writeln('### ${ar ? kKindAr[kind] : kind}');
      for (final l in lines) {
        final title = ar && l.titleAr.isNotEmpty ? l.titleAr : l.title;
        final detail = ar && l.detailAr.isNotEmpty ? l.detailAr : l.detail;
        final sep = ar && l.titleAr.isNotEmpty ? l.sepAr : l.sep;
        b.writeln('- $title${detail.isEmpty ? '' : '$sep$detail'}');
      }
      b.writeln();
    }
    return b.toString().trimRight();
  }

  return '${half(ar: false)}\n\n<!-- ar -->\n\n${half(ar: true)}\n';
}

String rewriteAppVersion(String original, Record record) {
  final e = record.latest;
  final name = record.works[e.work]!.en;
  var out = original.replaceAllMapped(
      RegExp(r"const String kAppVersion = '[^']*';"),
      (_) => "const String kAppVersion = '${e.version}';");
  if (!out.contains('const int kAppBuild')) {
    out = out.replaceAllMapped(RegExp(r"const String kAppVersionName = '[^']*';"),
        (_) => "const String kAppVersionName = '$name';\nconst int kAppBuild = ${e.build};");
  } else {
    out = out.replaceAllMapped(RegExp(r"const String kAppVersionName = '[^']*';"),
        (_) => "const String kAppVersionName = '$name';");
    out = out.replaceAllMapped(RegExp(r'const int kAppBuild = \d+;'),
        (_) => 'const int kAppBuild = ${e.build};');
  }
  return out;
}

String rewritePubspec(String original, Record record) {
  final e = record.latest;
  final three = e.version.split('.').take(3).join('.');
  return original.replaceAllMapped(RegExp(r'^version: .*$', multiLine: true),
      (_) => 'version: $three+${e.build}');
}

String rewriteGradle(String original, Record record) =>
    original.replaceAllMapped(RegExp(r'versionName = "[^"]*"'),
        (_) => 'versionName = "${record.latest.version}"');

String rewriteSettings(String original, Record record) => original
    .replaceAllMapped(RegExp(r"\? 'v\$kAppVersion [^']*'"),
        (_) => "? 'v\$kAppVersion · b\$kAppBuild'");

Map<String, String> outputs(Record record) {
  final e = record.latest;
  final work = record.works[e.work]!;
  return <String, String>{
    'version': e.version,
    'build': e.build,
    'release_version': e.releaseVersion,
    'tag': e.tag,
    'name': 'Qirsh ${e.releaseVersion} · ${work.en}',
    'asset': 'Qirsh-v${e.version}.apk',
  };
}

// ---------------------------------------------------------------- main

void main(List<String> args) {
  final check = args.contains('--check');
  String? notesOut;
  String? githubOutput;
  for (var i = 0; i < args.length; i++) {
    if (args[i] == '--notes' && i + 1 < args.length) notesOut = args[i + 1];
    if (args[i] == '--github-output' && i + 1 < args.length) {
      githubOutput = args[i + 1];
    }
  }
  try {
    final source = File(kSource);
    if (!source.existsSync()) {
      throw ChangelogException('$kSource not found. Run from the repository root.');
    }
    final record = parseRecord(source.readAsStringSync());
    validate(record);

    final wanted = <String, String>{
      kGenerated: generateDart(record),
      kAppVersionFile: rewriteAppVersion(File(kAppVersionFile).readAsStringSync(), record),
      kPubspec: rewritePubspec(File(kPubspec).readAsStringSync(), record),
      kGradle: rewriteGradle(File(kGradle).readAsStringSync(), record),
      kSettings: rewriteSettings(File(kSettings).readAsStringSync(), record),
    };

    if (check) {
      final drift = <String>[];
      wanted.forEach((path, want) {
        final f = File(path);
        final have = f.existsSync() ? f.readAsStringSync() : '';
        if (have != want) drift.add(path);
      });
      if (drift.isNotEmpty) {
        stderr.writeln('The record and these files disagree:');
        for (final p in drift) {
          stderr.writeln('  - $p');
        }
        stderr.writeln('Run: dart run tool/changelog.dart');
        exit(1);
      }
      stdout.writeln('Record and generated files agree (${record.latest.version}).');
      return;
    }

    wanted.forEach((path, content) {
      final f = File(path);
      final have = f.existsSync() ? f.readAsStringSync() : '';
      if (have == content) return;
      f.writeAsStringSync(content);
      stdout.writeln('wrote $path');
    });

    if (notesOut != null) {
      File(notesOut).writeAsStringSync(generateReleaseBody(record, record.latest));
      stdout.writeln('wrote $notesOut');
    }
    if (githubOutput != null) {
      final b = StringBuffer();
      outputs(record).forEach((k, v) => b.writeln('$k=$v'));
      File(githubOutput).writeAsStringSync(b.toString());
      stdout.writeln('wrote $githubOutput');
    }
  } on ChangelogException catch (e) {
    stderr.writeln(e.message);
    exit(1);
  }
}
