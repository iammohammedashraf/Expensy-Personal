// test/home_widget_providers_test.dart
//
// The home-screen widgets are drawn by Android providers declared in the
// Kotlin namespace, while the app installs under its own applicationId.
// home_widget resolves a bare `name:` against the applicationId, so the name
// the app passes has to be the fully qualified class the manifest declares.
// Build 117 moved the applicationId and both widgets went quiet: the call threw
// ClassNotFoundException, the catch around it swallowed the throw, and the
// widget kept whatever it last drew.
//
// This reads the sources, like the date and width guards do: the defect is a
// name in a call, and no device is needed to watch the two drift apart.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:expensy/services/home_widget_service.dart';

String _read(String path) => File(path).readAsStringSync();

/// [source] with its comments removed: a comment that names a call is not a
/// call.
String _code(String source) {
  var out = source.replaceAll(RegExp(r'/\*[\s\S]*?\*/'), '');
  out = out.replaceAll(RegExp(r'//[^\n]*'), '');
  return out;
}

/// A `key = "value"` setting from the app's Gradle file.
String? _gradleValue(String gradle, String key) =>
    RegExp('$key\\s*=\\s*"([^"]+)"').firstMatch(gradle)?.group(1);

/// Every receiver the manifest declares for the widget update broadcast: the
/// classes Android instantiates when a launcher draws a widget.
List<String> _widgetReceivers(String manifest) {
  final found = <String>[];
  for (final block in RegExp(r'<receiver\b[\s\S]*?</receiver>').allMatches(manifest)) {
    final text = block.group(0)!;
    if (!text.contains('android.appwidget.action.APPWIDGET_UPDATE')) continue;
    final name = RegExp(r'android:name="([^"]+)"').firstMatch(text)?.group(1);
    if (name != null) found.add(name);
  }
  return found;
}

/// Every class the app's Kotlin sources declare, as `package.Class`.
Set<String> _kotlinClasses(String root) {
  final classes = <String>{};
  final dir = Directory(root);
  if (!dir.existsSync()) return classes;
  for (final file in dir.listSync(recursive: true).whereType<File>()) {
    if (!file.path.endsWith('.kt')) continue;
    final source = _code(file.readAsStringSync());
    final pkg = RegExp(r'^\s*package\s+([\w.]+)', multiLine: true)
        .firstMatch(source)
        ?.group(1);
    if (pkg == null) continue;
    final declarations = RegExp(
      r'^\s*(?:open\s+|abstract\s+|internal\s+|final\s+)*class\s+(\w+)',
      multiLine: true,
    );
    for (final m in declarations.allMatches(source)) {
      classes.add('$pkg.${m.group(1)}');
    }
  }
  return classes;
}

/// Calls to `HomeWidget.updateWidget(` in [source] whose arguments do not name
/// the provider in full.
List<String> _bareWidgetCalls(String source) {
  final found = <String>[];
  for (final m in RegExp(r'HomeWidget\.updateWidget\(').allMatches(source)) {
    var depth = 0;
    var i = m.end - 1;
    final args = StringBuffer();
    while (i < source.length) {
      final c = source[i];
      if (c == '(') depth++;
      if (c == ')') {
        depth--;
        if (depth == 0) break;
      }
      if (depth >= 1) args.write(c);
      i++;
    }
    if (!args.toString().contains('qualifiedAndroidName')) {
      found.add('${m.group(0)}${args.toString()})');
    }
  }
  return found;
}

void main() {
  final gradle = _read('android/app/build.gradle');
  final manifest = _read('android/app/src/main/AndroidManifest.xml');
  final namespace = _gradleValue(gradle, 'namespace');
  final applicationId = _gradleValue(gradle, 'applicationId');
  final receivers = _widgetReceivers(manifest);
  final kotlin = _kotlinClasses('android/app/src/main/kotlin');

  test('the guard catches a bare name, and passes a qualified one', () {
    // If this stops matching, the guard below has gone quiet and is worth
    // nothing.
    expect(
      _bareWidgetCalls("HomeWidget.updateWidget(name: 'AccountsWidgetProvider')"),
      isNotEmpty,
    );
    expect(
      _bareWidgetCalls(
        "HomeWidget.updateWidget(qualifiedAndroidName: 'com.ma.expensy.AccountsWidgetProvider')",
      ),
      isEmpty,
    );
  });

  test('the widget package is the Kotlin namespace, and it is not the applicationId', () {
    expect(namespace, isNotNull);
    expect(applicationId, isNotNull);
    expect(kWidgetProviderPackage, namespace);
    // While these two differ, every widget call has to name its provider in
    // full. If they ever match, this guard and the qualified names can be
    // simplified together.
    expect(namespace, isNot(applicationId));
  });

  test('every widget receiver the manifest declares is a class the app compiles', () {
    expect(receivers, isNotEmpty);
    for (final name in receivers) {
      final qualified = name.startsWith('.') ? '$namespace$name' : name;
      expect(
        kotlin,
        contains(qualified),
        reason: 'the manifest declares $name, but no Kotlin class answers to $qualified',
      );
    }
  });

  test('the two data widgets point at providers the manifest declares', () {
    final declared = receivers
        .map((name) => name.startsWith('.') ? '$namespace$name' : name)
        .toSet();
    for (final provider in [kAccountsWidgetProvider, kBudgetWidgetProvider]) {
      expect(declared, contains(widgetProviderClassName(provider)));
    }
  });

  test('each data key the app writes is the key its provider reads', () {
    final dir = 'android/app/src/main/kotlin/${kWidgetProviderPackage.replaceAll('.', '/')}';
    final accounts = _read('$dir/$kAccountsWidgetProvider.kt');
    final budgets = _read('$dir/$kBudgetWidgetProvider.kt');
    expect(accounts, contains('"$kAccountsWidgetDataKey"'));
    expect(budgets, contains('"$kBudgetWidgetDataKey"'));
  });

  test('no widget call names its provider by bare class name', () {
    final offenders = <String>[];
    for (final file in Directory('lib').listSync(recursive: true).whereType<File>()) {
      if (!file.path.endsWith('.dart')) continue;
      for (final call in _bareWidgetCalls(_code(file.readAsStringSync()))) {
        offenders.add('${file.path}: $call');
      }
    }
    expect(
      offenders,
      isEmpty,
      reason: 'home_widget resolves a bare name against the applicationId '
          '($applicationId) and the providers live in $namespace, so a bare '
          'name finds no class and the redraw is lost',
    );
  });
}
