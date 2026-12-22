// The backup the app writes carries the app's own name, not the name of the
// app it was forked from. Files already on the device keep their old names and
// still restore, which is why nothing here renames anything on disk.
import 'package:drift/native.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/services/backup_builder.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;

  setUpAll(() async {
    await initializeDateFormatting('en_US');
  });

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
  });

  tearDown(() async {
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  test('a backup is named after the app, then its timestamp', () async {
    final artifact = await BackupBuilder.build(
      settingsJson: const {},
      now: DateTime(2026, 12, 23, 0, 6, 0),
    );
    expect(artifact.fileName, startsWith('qirsh_backup_'));
    expect(artifact.fileName, endsWith('.json'));
  });

  test('the encrypted form keeps the name and takes .enc', () async {
    final artifact = await BackupBuilder.build(
      settingsJson: const {},
      password: 'CorrectHorseBatteryStaple',
      now: DateTime(2026, 12, 23, 0, 6, 0),
    );
    expect(artifact.fileName, startsWith('qirsh_backup_'));
    expect(artifact.fileName, endsWith('.enc'));
  });
}
