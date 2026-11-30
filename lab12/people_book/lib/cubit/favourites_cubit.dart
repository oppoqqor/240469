import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/favourites_db.dart';
import '../models/person.dart';

class FavouritesState {
  const FavouritesState({
    required this.people,
    required this.uuids,
    required this.totalCount,
    this.query = '',
  });

  final List<Person> people;
  final Set<String> uuids;
  final int totalCount;
  final String query;
}

class FavouritesCubit extends Cubit<FavouritesState> {
  FavouritesCubit(this._db)
      : super(
          const FavouritesState(
            people: [],
            uuids: {},
            totalCount: 0,
          ),
        );

  final FavouritesDb _db;
  String _query = '';

  Future<void> load() async {
    final allPeople = await _db.all();
    final total = await _db.count();
    final visible = _query.isEmpty ? allPeople : await _db.search(_query);
    if (isClosed) return;
    emit(
      FavouritesState(
        people: visible,
        uuids: allPeople.map((p) => p.uuid).toSet(),
        totalCount: total,
        query: _query,
      ),
    );
  }

  Future<void> toggle(Person person) async {
    if (await _db.isFavourite(person.uuid)) {
      await _db.remove(person.uuid);
    } else {
      await _db.add(person);
    }
    await load();
  }

  Future<void> remove(String uuid) async {
    await _db.remove(uuid);
    await load();
  }

  Future<void> search(String query) async {
    _query = query.trim();
    await load();
  }

  Future<void> updateNote(String uuid, String note) async {
    final cleaned = note.trim();
    await _db.updateNote(uuid, cleaned.isEmpty ? null : cleaned);
    await load();
  }
}
