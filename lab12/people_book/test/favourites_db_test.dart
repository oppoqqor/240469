import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/data/favourites_db.dart';
import 'package:people_book/models/person.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Person _makePerson(String uuid, String first, String last) => Person(
      uuid: uuid,
      firstName: first,
      lastName: last,
      email: '$first@example.com',
      phone: '123-456',
      city: 'London',
      country: 'United Kingdom',
      postcode: 'SW1A 1AA',
      nat: 'GB',
      age: 30,
      birthday: DateTime.utc(1996, 5, 10),
      latitude: 51.5074,
      longitude: -0.1278,
      idValue: 'ID-$uuid',
      thumbnail: 'https://example.com/$uuid-t.jpg',
      picture: 'https://example.com/$uuid-l.jpg',
    );

void main() {
  sqfliteFfiInit();

  late FavouritesDb db;

  setUp(() async {
    db = await FavouritesDb.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
  });

  tearDown(() async {
    await db.close();
  });

  test('all returns newest first and duplicate add keeps count at 2', () async {
    final first = _makePerson('u1', 'Ada', 'Lovelace');
    final second = _makePerson('u2', 'Alan', 'Turing');

    await db.add(first, savedAt: 1000);
    await db.add(second, savedAt: 2000);

    final list = await db.all();
    expect(list.map((p) => p.uuid).toList(), ['u2', 'u1']);
    expect(await db.count(), 2);

    await db.add(first, savedAt: 3000);
    expect(await db.count(), 2);
  });

  test('after remove isFavourite is false', () async {
    final person = _makePerson('u1', 'Ada', 'Lovelace');
    await db.add(person, savedAt: 1000);
    expect(await db.isFavourite('u1'), true);

    await db.remove('u1');
    expect(await db.isFavourite('u1'), false);
  });

  test('search handles apostrophe safely and updateNote saves note', () async {
    final person = _makePerson('u3', 'Conan', "O'Brien");
    await db.add(person, savedAt: 1000);

    final found = await db.search("O'Brien");
    expect(found, hasLength(1));
    expect(found.first.uuid, 'u3');

    await db.updateNote('u3', 'met at conf');
    final updated = await db.all();
    expect(updated.first.note, 'met at conf');
  });
}
