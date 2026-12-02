// test/helpers/platform_mocks.dart
// Mocks the platform seams that provider-level backup restores touch in unit
// tests: the SAF secret store (no backup password) and sqflite's database
// factory, whose getDatabasesPath the pre-restore safety snapshot needs.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
// Transitive via sqflite; the app itself talks to the native plugin.
// ignore: depend_on_referenced_packages
import 'package:sqflite_common/sqflite.dart' as sqflite_common;

class _FakeDbFactory implements sqflite_common.DatabaseFactory {
  @override
  Future<String> getDatabasesPath() async =>
      Directory.systemTemp.createTempSync('expensy_test_db').path;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

void mockBackupPlatformChannels() {
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(
    const MethodChannel('com.ma.expensy/saf'),
    (call) async => null, // no backup password set
  );
  sqflite_common.databaseFactory = _FakeDbFactory();
}
