import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import '../cubit/favourites_cubit.dart';
import '../widgets/person_tile.dart';
import 'person_details_screen.dart';

class FavouritesScreen extends StatefulWidget {
  const FavouritesScreen({super.key});

  @override
  State<FavouritesScreen> createState() => _FavouritesScreenState();
}

class _FavouritesScreenState extends State<FavouritesScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FavouritesCubit, FavouritesState>(
      builder: (context, state) {
        final cubit = context.read<FavouritesCubit>();
        return Scaffold(
          appBar: AppBar(title: Text('Favourites (${state.totalCount})')),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Search by name',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: cubit.search,
                ),
              ),
              Expanded(
                child: state.people.isEmpty
                    ? const Center(child: Text('No favourites yet'))
                    : ListView.builder(
                        itemCount: state.people.length,
                        itemBuilder: (context, index) {
                          final person = state.people[index];
                          return Dismissible(
                            key: ValueKey(person.uuid),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              color: Colors.red,
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              child: const Icon(
                                Icons.delete,
                                color: Colors.white,
                              ),
                            ),
                            onDismissed: (_) => cubit.remove(person.uuid),
                            child: PersonTile(
                              person: person,
                              isFavourite: true,
                              note: person.note,
                              onToggleFavourite: () => cubit.toggle(person),
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      PersonDetailsScreen(person: person),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
