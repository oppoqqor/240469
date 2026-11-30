import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import '../cubit/favourites_cubit.dart';
import '../models/person.dart';

class PersonDetailsScreen extends StatefulWidget {
  const PersonDetailsScreen({super.key, required this.person});
  final Person person;

  @override
  State<PersonDetailsScreen> createState() => _PersonDetailsScreenState();
}

class _PersonDetailsScreenState extends State<PersonDetailsScreen> {
  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    final saved = _findSaved(context.read<FavouritesCubit>().state);
    _noteController = TextEditingController(
      text: saved?.note ?? widget.person.note ?? '',
    );
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Person? _findSaved(FavouritesState state) {
    for (final p in state.people) {
      if (p.uuid == widget.person.uuid) return p;
    }
    return null;
  }

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  @override
  Widget build(BuildContext context) {
    final person = widget.person;
    return BlocBuilder<FavouritesCubit, FavouritesState>(
      builder: (context, favState) {
        final isFav = favState.uuids.contains(person.uuid);
        return Scaffold(
          appBar: AppBar(
            title: Text(person.fullName),
            actions: [
              IconButton(
                icon: Icon(
                  isFav ? Icons.star : Icons.star_border,
                  color: isFav ? Colors.amber : null,
                ),
                onPressed: () =>
                    context.read<FavouritesCubit>().toggle(person),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: ClipOval(
                  child: Image.network(
                    person.picture,
                    width: 140,
                    height: 140,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const SizedBox(
                      width: 140,
                      height: 140,
                      child: CircleAvatar(child: Icon(Icons.person, size: 64)),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  person.fullName,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.email),
                title: const Text('Email'),
                subtitle: Text(person.email),
              ),
              ListTile(
                leading: const Icon(Icons.phone),
                title: const Text('Phone'),
                subtitle: Text(person.phone),
              ),
              ListTile(
                leading: const Icon(Icons.location_on),
                title: const Text('Address'),
                subtitle: Text(
                  '${person.city}, ${person.country} ${person.postcode} (${person.nat})',
                ),
              ),
              ListTile(
                leading: const Icon(Icons.cake),
                title: const Text('Birthday'),
                subtitle: Text(
                  '${_formatDate(person.birthday)} (age ${person.age})',
                ),
              ),
              ListTile(
                leading: const Icon(Icons.public),
                title: const Text('Coordinates'),
                subtitle: Text('${person.latitude}, ${person.longitude}'),
              ),
              if (person.idValue != null)
                ListTile(
                  leading: const Icon(Icons.badge),
                  title: const Text('ID'),
                  subtitle: Text(person.idValue!),
                ),
              if (isFav) ...[
                const SizedBox(height: 16),
                TextField(
                  controller: _noteController,
                  decoration: const InputDecoration(
                    labelText: 'Note',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () async {
                    await context
                        .read<FavouritesCubit>()
                        .updateNote(person.uuid, _noteController.text);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Note saved')),
                      );
                    }
                  },
                  child: const Text('Save note'),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
