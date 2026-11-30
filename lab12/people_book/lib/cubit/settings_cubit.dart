import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/settings_store.dart';

class Settings {
  const Settings({
    required this.darkMode,
    required this.pageSize,
    required this.nationalities,
  });

  final bool darkMode;
  final int pageSize;
  final List<String> nationalities;
}

class SettingsCubit extends Cubit<Settings> {
  SettingsCubit(this._store)
      : super(
          Settings(
            darkMode: _store.darkMode,
            pageSize: _store.pageSize,
            nationalities: _store.nationalities,
          ),
        );

  final SettingsStore _store;

  Future<void> setDarkMode(bool value) async {
    await _store.setDarkMode(value);
    emit(
      Settings(
        darkMode: value,
        pageSize: state.pageSize,
        nationalities: state.nationalities,
      ),
    );
  }

  Future<void> setPageSize(int value) async {
    await _store.setPageSize(value);
    emit(
      Settings(
        darkMode: state.darkMode,
        pageSize: value,
        nationalities: state.nationalities,
      ),
    );
  }

  Future<void> toggleNationality(String code) async {
    final next = List<String>.from(state.nationalities);
    if (next.contains(code)) {
      next.remove(code);
    } else {
      next.add(code);
    }
    await _store.setNationalities(next);
    emit(
      Settings(
        darkMode: state.darkMode,
        pageSize: state.pageSize,
        nationalities: next,
      ),
    );
  }

  Future<void> reset() async {
    await _store.reset();
    emit(
      Settings(
        darkMode: _store.darkMode,
        pageSize: _store.pageSize,
        nationalities: _store.nationalities,
      ),
    );
  }
}
