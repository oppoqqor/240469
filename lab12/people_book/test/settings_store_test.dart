import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/data/settings_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('empty store returns default values', () async {
    SharedPreferences.setMockInitialValues({});
    final store = SettingsStore(await SharedPreferences.getInstance());

    expect(store.darkMode, false);
    expect(store.pageSize, 20);
    expect(store.nationalities, isEmpty);
  });

  test('saved page size and nationalities are read back by a second store', () async {
    SharedPreferences.setMockInitialValues({});
    final first = SettingsStore(await SharedPreferences.getInstance());
    await first.setPageSize(50);
    await first.setNationalities(['US', 'GB']);

    final second = SettingsStore(await SharedPreferences.getInstance());
    expect(second.pageSize, 50);
    expect(second.nationalities, ['US', 'GB']);
  });
}
