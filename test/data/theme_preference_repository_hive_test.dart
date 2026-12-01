import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:shopping_list/data/repositories/theme_preference/theme_preference_repository_hive.dart';
import 'package:shopping_list/domain/models/theme_preference.dart';

void main() {
  late Directory directory;
  late Box<String> box;
  late ThemePreferenceRepositoryHive repository;

  setUp(() async {
    directory = Directory.systemTemp.createTempSync('theme_preference_test');
    Hive.init(directory.path);
    box = await Hive.openBox<String>(ThemePreferenceRepositoryHive.boxName);
    repository = ThemePreferenceRepositoryHive(box);
  });

  tearDown(() async {
    await Hive.deleteBoxFromDisk(ThemePreferenceRepositoryHive.boxName);
    await Hive.close();
    directory.deleteSync(recursive: true);
  });

  test('reads system on a device that never chose', () {
    expect(repository.readNow(), ThemePreference.system);
  });

  test('gives back the last choice', () async {
    await repository.save(ThemePreference.dark);
    expect(repository.readNow(), ThemePreference.dark);

    await repository.save(ThemePreference.light);
    expect(repository.readNow(), ThemePreference.light);
    expect(box.length, 1);
  });

  test('survives being reopened', () async {
    await repository.save(ThemePreference.dark);
    await box.close();

    final reopened = await Hive.openBox<String>(ThemePreferenceRepositoryHive.boxName);

    expect(ThemePreferenceRepositoryHive(reopened).readNow(), ThemePreference.dark);
  });

  test('stores the bare api value', () async {
    await repository.save(ThemePreference.dark);

    expect(box.get('current'), 'dark');
  });

  test('reads system when the stored value is unknown', () async {
    await box.put('current', 'sepia');

    expect(repository.readNow(), ThemePreference.system);
  });
}
