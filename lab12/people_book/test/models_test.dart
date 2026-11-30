import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/models/people_page.dart';
import 'package:people_book/models/person.dart';

void main() {
  test('parses fixture into three people with string postcode and double coordinates', () {
    final raw = File('test/fixtures/people.json').readAsStringSync();
    final page = PeoplePage.fromJson(jsonDecode(raw) as Map<String, dynamic>);

    expect(page.people, hasLength(3));
    expect(page.seed, 'lab12');
    expect(page.page, 1);

    for (final person in page.people) {
      expect(person.postcode, isA<String>());
      expect(person.latitude, isA<double>());
      expect(person.longitude, isA<double>());
      expect(person.birthday, isA<DateTime>());
    }
  });

  test('handles numeric postcode and null id value without crashing', () {
    final map = <String, dynamic>{
      'name': {'first': 'Ada', 'last': 'Lovelace'},
      'location': {
        'city': 'London',
        'country': 'United Kingdom',
        'postcode': 12345,
        'coordinates': {'latitude': '51.5074', 'longitude': '-0.1278'},
      },
      'email': 'ada@example.com',
      'login': {'uuid': 'u-1'},
      'dob': {'date': '1815-12-10T00:00:00.000Z', 'age': 36},
      'phone': '123-456',
      'id': {'name': 'NI', 'value': null},
      'picture': {
        'thumbnail': 'https://example.com/t.jpg',
        'large': 'https://example.com/l.jpg',
      },
      'nat': 'GB',
    };

    final person = Person.fromJson(map);

    expect(person.postcode, '12345');
    expect(person.idValue, isNull);
    expect(person.latitude, 51.5074);
    expect(person.longitude, -0.1278);
  });
}
