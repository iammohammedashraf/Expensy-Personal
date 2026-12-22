import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:expensy/services/auto_backup_service.dart';
import 'package:expensy_saf/expensy_saf.dart';
import 'package:expensy/services/backup_encryption_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AutoBackupService.nextRunAt calculation', () {
    test('schedules for 2:00 AM today if current time is before 2:00 AM', () {
      final now = DateTime(2026, 10, 20, 1, 15);
      final next = AutoBackupService.nextRunAt(now);
      expect(next.year, 2026);
      expect(next.month, 10);
      expect(next.day, 20);
      expect(next.hour, 2);
      expect(next.minute, 0);
      expect(next.isAfter(now), isTrue);
    });

    test('schedules for 2:00 AM tomorrow if current time is at or after 2:00 AM', () {
      final now = DateTime(2026, 10, 20, 2, 0);
      final next = AutoBackupService.nextRunAt(now);
      expect(next.year, 2026);
      expect(next.month, 10);
      expect(next.day, 21);
      expect(next.hour, 2);
      expect(next.minute, 0);
      expect(next.isAfter(now), isTrue);
    });

    test('schedules for 2:00 AM tomorrow if current time is late night', () {
      final now = DateTime(2026, 10, 20, 23, 45);
      final next = AutoBackupService.nextRunAt(now);
      expect(next.year, 2026);
      expect(next.month, 10);
      expect(next.day, 21);
      expect(next.hour, 2);
      expect(next.minute, 0);
    });
  });

  group('BackupEncryptionService', () {
    test('encrypts and decrypts payload successfully with correct password', () async {
      const plaintext = '{"version":25,"app":"expensy","tables":{"accounts":[{"id":"1","name":"Main"}]}}';
      const password = 'CorrectPassword123!';

      final encBytes = await BackupEncryptionService.encrypt(
        jsonStr: plaintext,
        password: password,
      );

      expect(BackupEncryptionService.isEncrypted(encBytes), isTrue);
      expect(encBytes.length, greaterThan(plaintext.length));

      final decryptedText = await BackupEncryptionService.decrypt(
        bytes: encBytes,
        password: password,
      );

      expect(decryptedText, equals(plaintext));
    });

    test('fails decryption when given an incorrect password', () async {
      const plaintext = 'Secret Data';

      final encBytes = await BackupEncryptionService.encrypt(
        jsonStr: plaintext,
        password: 'RightPassword',
      );

      expect(
        () async => await BackupEncryptionService.decrypt(
          bytes: encBytes,
          password: 'WrongPassword',
        ),
        throwsA(isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('Incorrect password'),
        )),
      );
    });

    test('isEncrypted returns false for plain JSON data and throws on decrypt', () async {
      final plainJsonBytes = Uint8List.fromList(utf8.encode('{"version":25}'));
      expect(BackupEncryptionService.isEncrypted(plainJsonBytes), isFalse);

      expect(
        () async => await BackupEncryptionService.decrypt(
          bytes: plainJsonBytes,
          password: 'any',
        ),
        throwsA(isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('File is corrupted or too short'),
        )),
      );

      final unencryptedLongBytes = Uint8List.fromList(List.filled(100, 65));
      expect(BackupEncryptionService.isEncrypted(unencryptedLongBytes), isFalse);
      expect(
        () async => await BackupEncryptionService.decrypt(
          bytes: unencryptedLongBytes,
          password: 'any',
        ),
        throwsA(isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('Invalid or unrecognized backup format'),
        )),
      );
    });
  });

  group('AutoBackupService retention', () {
    SafFileEntry file(String name, DateTime written) => SafFileEntry(
          name: name,
          uri: 'content://backups/$name',
          modified: written.millisecondsSinceEpoch,
          size: 4096,
        );

    test('an old-name file and a new-name file count as one set', () {
      final files = [
        file('expensy_auto_20261201_020000.json', DateTime(2026, 12, 1, 2)),
        file('expensy_auto_20261210_020000.json', DateTime(2026, 12, 10, 2)),
        file('qirsh_auto_20261220_020000.json', DateTime(2026, 12, 20, 2)),
        file('qirsh_auto_20261222_020000.json', DateTime(2026, 12, 22, 2)),
      ];
      final pruned = AutoBackupService.filesToPrune(files, 3);
      expect(pruned.map((f) => f.name).toList(),
          ['expensy_auto_20261201_020000.json']);
    });

    test('the newest file is kept even when it carries the old name', () {
      final files = [
        file('qirsh_auto_20261220_020000.json', DateTime(2026, 12, 20, 2)),
        file('qirsh_auto_20261219_020000.json', DateTime(2026, 12, 19, 2)),
        // Written last, just before the rename. Sorted by name it would fall
        // below both qirsh files, and the one file past the limit would be
        // the newest backup on the device.
        file('expensy_auto_20261221_020000.json', DateTime(2026, 12, 21, 2)),
      ];
      final pruned = AutoBackupService.filesToPrune(files, 2);
      expect(pruned.map((f) => f.name).toList(),
          ['qirsh_auto_20261219_020000.json']);
    });

    test('a set inside the limit loses nothing', () {
      final files = [
        file('expensy_auto_20261221_020000.json', DateTime(2026, 12, 21, 2)),
        file('qirsh_auto_20261222_020000.json', DateTime(2026, 12, 22, 2)),
      ];
      expect(AutoBackupService.filesToPrune(files, 7), isEmpty);
    });
  });
}
