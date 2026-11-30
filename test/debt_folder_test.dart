import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';

void main() {
  test('debt folder survives export/import; old backups without it still load',
      () async {
    final db = AppDatabase(NativeDatabase.memory());
    await db.insertLendedPerson(LendedPerson(
        id: 'p1', name: 'Dad', colorValue: 0xFF112233, folder: 'Family Home'));
    await db.insertLendedPerson(
        LendedPerson(id: 'p2', name: 'Sam', colorValue: 0xFF112233));
    final exported = await db.exportAll();
    final db2 = AppDatabase(NativeDatabase.memory());
    await db2.importAll(exported);
    final people = await db2.getLendedPeople();
    expect(people.firstWhere((p) => p.id == 'p1').folder, 'Family Home');
    expect(people.firstWhere((p) => p.id == 'p2').folder, isNull);

    // An older backup has no "folder" key at all.
    final old = Map<String, dynamic>.from(exported);
    old['lended_people'] = [
      for (final r in (exported['lended_people'] as List))
        Map<String, dynamic>.from(r as Map)..remove('folder')
    ];
    final db3 = AppDatabase(NativeDatabase.memory());
    await db3.importAll(old);
    expect((await db3.getLendedPeople()).length, 2);
    expect((await db3.getLendedPeople()).every((p) => p.folder == null), isTrue);
    await db.close();
    await db2.close();
    await db3.close();
  });
}
