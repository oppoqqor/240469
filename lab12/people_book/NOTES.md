# Lab 12 Notes

## Part 1

- Running `peek.dart` twice with `seed=lab12` gave the exact same 3 people (Douglas, Ibralina, ایلیا). Removing `seed` gave different people every run. A seed matters because paging needs the same fixed list across page 1, 2, 3, and tests need predictable data.
- In `people.json`:
  - Nested 2 levels deep: `location.coordinates` (or `location.street`, `location.timezone`).
  - Number sent as a string: `location.coordinates.latitude` (`"87.3217"`).
  - Unique id: `login.uuid`.
- With `results=20&nat=us,gb,nl`, postcodes come back as both `int` (US) and `String` (GB, NL).
- Adding `gender=female` with a seed is ignored by randomuser.me because a seed already fixes the generated set.
- `info` has no `total` field, so the app never knows when the list ends. The Load more button just stays available and asks for `page + 1` each time.

## Part 2

- `coordinates.latitude` arrives as a string like `"-69.8246"`. Doing `as double` throws a `TypeError` at runtime. The right call is `double.parse(coords['latitude'].toString())`.
- Ignoring keys we dont need (like `login.password` and hashes) is safer and cleaner: we dont hold sensitive or useless data in memory, and if the API changes or drops those fields our model wont break.

## Part 3

- Retry keeps the same seed because the user just wants to finish loading the list that failed. Pull to refresh changes the seed because the user explicitly wants new people.
- In Lab 11 the list endpoint returned summary items, so details needed a second request by id. Here randomuser.me already returns all fields for each person in the list response, and it has no get-by-id endpoint anyway.

## Part 4

- `shared_preferences` sorting:
  - Theme: belongs there, small bool setting.
  - Login token: does not belong there, shared_preferences is not encrypted.
  - 500 favourite people: does not belong there, structured list that needs querying and sorting (use SQLite).
  - Last seed: belongs there, single short string.
- If you misspell the key in one getter only, the compiler does not complain because keys are just plain strings. The user sees the default value every time even after changing the setting, because writes go to one key and reads look at another.
- In Android Studio Device Explorer, values are stored in `shared_prefs/FlutterSharedPreferences.xml` as XML, and keys get prefixed with `flutter.` (like `flutter.dark_mode`, `flutter.page_size`).
- Uninstalling and reinstalling wipes the app data folder, so all saved settings reset back to defaults.

## Part 5

- For `birthday` I picked `TEXT` (storing ISO-8601 from `toIso8601String()`). Its readable in SQLite tools and converts back cleanly with `DateTime.parse`.
- Interpolating `O'Brien` directly into SQL breaks the query with a syntax error because the apostrophe closes the SQL string early (and opens SQL injection). Using `whereArgs` with `?` sends the value as data, not SQL syntax, so quotes never break the query.
- After adding columns in T16, an existing install fails with `no such column` because `onCreate` only runs when the database file doesnt exist yet. Two ways to fix it: uninstall/wipe the app, or bump the DB `version` and run `ALTER TABLE` in `onUpgrade`. Only `onUpgrade` is acceptable for real users because reinstalling deletes all their saved favourites.
- The table stores the whole person instead of just `uuid` because randomuser.me is read-only and has no endpoint to look up a person by uuid, and favourites must also work offline in airplane mode.
- Running `SELECT nat, COUNT(*) FROM favourites GROUP BY nat` groups saved favourites by nationality code and returns how many favourites belong to each country (for example `US | 1`, `BR | 1`).

## Checkpoint Questions

1. Tracing one person:
   - `String` (raw HTTP body) in `lib/data/people_api.dart` (`_get`)
   - `Map<String, dynamic>` from `jsonDecode` in `lib/data/people_api.dart`, passed to `PeoplePage.fromJson` in `lib/models/people_page.dart`
   - `Person` created in `lib/models/person.dart` (`Person.fromJson`), stored in `PeopleLoaded` state in `lib/cubit/people_cubit.dart`
   - When starred, `Person.toMap()` turns it into a `Map<String, Object?>` row in `lib/models/person.dart` and `FavouritesDb.add` inserts it into SQLite in `lib/data/favourites_db.dart`
   - After restart with no network, `FavouritesDb.all()` queries SQLite rows (`List<Map<String, Object?>>`), `Person.fromMap` turns each row back into a `Person` in `lib/models/person.dart`, `FavouritesCubit.load()` emits `FavouritesState` in `lib/cubit/favourites_cubit.dart`, and `FavouritesScreen` in `lib/screens/favourites_screen.dart` draws it.

2. Three storage places:
   - Network (`randomuser.me`): keeps fresh generated people. Doesnt belong in prefs or SQLite because it generates new remote users on demand.
   - `shared_preferences`: keeps small settings like `darkMode`, `pageSize`, `nationalities`, `seed`. Doesnt belong on the network (API is read-only) or SQLite (overkill to make a table for 4 simple key-value settings).
   - SQLite (`favourites` table): keeps starred people and notes. Doesnt belong on the network (API stores nothing, needs to work offline) or `shared_preferences` (no queries, sorting, searching, or structured rows).

3. `seed` fixes the random generator sequence and `page` selects which slice of that sequence to return. Saving the seed lets the app show the exact same people after a restart instead of randomizing every launch.

4. `onCreate` runs once when the database file is created for the first time. `onUpgrade` runs when an existing database is opened with a higher `version` number. If you fix schema changes by telling users to reinstall, they lose all their saved favourites and notes.

5. Passing SQL values through `?` prevents syntax crashes on characters like `'` (e.g. `O'Brien`) and stops SQL injection. Making preference keys `static const` prevents silent typo bugs where writing to `'page_size'` and reading from `'pagesize'` fails with no compiler error and always returns the default.
