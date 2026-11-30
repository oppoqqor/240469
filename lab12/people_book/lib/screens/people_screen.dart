import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import '../cubit/favourites_cubit.dart';
import '../cubit/people_cubit.dart';
import '../cubit/settings_cubit.dart';
import '../widgets/person_tile.dart';
import 'favourites_screen.dart';
import 'person_details_screen.dart';
import 'settings_screen.dart';

class PeopleScreen extends StatelessWidget {
  const PeopleScreen({super.key});

  bool _sameList(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SettingsCubit, Settings>(
      listenWhen: (prev, curr) =>
          prev.pageSize != curr.pageSize ||
          !_sameList(prev.nationalities, curr.nationalities),
      listener: (context, _) => context.read<PeopleCubit>().load(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('People'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const FavouritesScreen(),
                ),
              ),
              child: const Text('Favourites'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const SettingsScreen(),
                ),
              ),
              child: const Text('Settings'),
            ),
          ],
        ),
        body: BlocBuilder<PeopleCubit, PeopleState>(
          builder: (context, state) => switch (state) {
            PeopleLoading() => const Center(child: CircularProgressIndicator()),
            PeopleError(:final message) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(message, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () => context.read<PeopleCubit>().load(),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            PeopleLoaded(:final people, :final loadingMore) =>
              BlocBuilder<FavouritesCubit, FavouritesState>(
                builder: (context, favState) => RefreshIndicator(
                  onRefresh: () => context.read<PeopleCubit>().refresh(),
                  child: ListView.builder(
                    itemCount: people.length + 1,
                    itemBuilder: (context, index) {
                      if (index == people.length) {
                        return Padding(
                          padding: const EdgeInsets.all(16),
                          child: Center(
                            child: loadingMore
                                ? const CircularProgressIndicator()
                                : OutlinedButton(
                                    onPressed: () =>
                                        context.read<PeopleCubit>().loadMore(),
                                    child: Text(
                                      'Load more (${people.length} shown)',
                                    ),
                                  ),
                          ),
                        );
                      }
                      final person = people[index];
                      return PersonTile(
                        person: person,
                        isFavourite: favState.uuids.contains(person.uuid),
                        onToggleFavourite: () =>
                            context.read<FavouritesCubit>().toggle(person),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => PersonDetailsScreen(person: person),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
          },
        ),
      ),
    );
  }
}
