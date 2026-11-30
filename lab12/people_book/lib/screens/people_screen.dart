import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/people_cubit.dart';
import '../widgets/person_tile.dart';
import 'person_details_screen.dart';

class PeopleScreen extends StatelessWidget {
  const PeopleScreen({super.key});

  void _openPlaceholder(BuildContext context, String title) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text(title)),
          body: Center(child: Text('$title coming soon')),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('People'),
        actions: [
          TextButton(
            onPressed: () => _openPlaceholder(context, 'Favourites'),
            child: const Text('Favourites'),
          ),
          TextButton(
            onPressed: () => _openPlaceholder(context, 'Settings'),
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
          PeopleLoaded(:final people, :final loadingMore) => RefreshIndicator(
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
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => PersonDetailsScreen(person: person),
                      ),
                    ),
                  );
                },
              ),
            ),
        },
      ),
    );
  }
}
