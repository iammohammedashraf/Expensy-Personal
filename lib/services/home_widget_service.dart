// lib/services/home_widget_service.dart
//
// The home-screen widgets are drawn by Android providers that live in the
// Kotlin namespace `com.ma.expensy`, while the app installs under the
// applicationId `com.egyqirsh` (build 117). home_widget resolves a bare
// `name:` against the applicationId, so a bare name asks for a class that does
// not exist: the call throws ClassNotFoundException, the catch that wraps it
// swallows the throw, and the widget keeps whatever it last drew. Every call
// here names its provider in full, and test/home_widget_providers_test.dart
// keeps those names, the manifest and the Kotlin classes in step.

import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

/// The Gradle `namespace` in android/app/build.gradle: the package the widget
/// providers are declared in. Not the applicationId, and not interchangeable
/// with it.
const String kWidgetProviderPackage = 'com.ma.expensy';

/// The Accounts widget: the provider class and the data key it reads.
const String kAccountsWidgetProvider = 'AccountsWidgetProvider';
const String kAccountsWidgetDataKey = 'accounts_widget_data';

/// The Budgets widget: the provider class and the data key it reads.
const String kBudgetWidgetProvider = 'BudgetWidgetProvider';
const String kBudgetWidgetDataKey = 'budget_widget_data';

/// The fully qualified class name Android knows [provider] by.
String widgetProviderClassName(String provider) =>
    '$kWidgetProviderPackage.$provider';

/// Writes [data] under [key] and asks Android to redraw [provider].
///
/// Returns whether the redraw was asked for. It never throws: a widget that
/// cannot be redrawn is a line in the log, and the caller goes on to write the
/// next widget's data instead of losing it to this one's failure.
Future<bool> writeHomeWidgetData({
  required String provider,
  required String key,
  required String data,
}) async {
  try {
    await HomeWidget.saveWidgetData(key, data);
    final asked = await HomeWidget.updateWidget(
      qualifiedAndroidName: widgetProviderClassName(provider),
    );
    if (kDebugMode) {
      debugPrint('Qirsh widget: $provider asked to redraw from $key');
    }
    return asked ?? false;
  } catch (e) {
    debugPrint('Qirsh widget: $provider was not redrawn: $e');
    return false;
  }
}
