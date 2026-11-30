import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import '../cubit/people_cubit.dart';
import '../cubit/settings_cubit.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const _pageSizes = [10, 20, 50];
  static const _nationalities = ['US', 'GB', 'FR', 'DE', 'ES', 'DK', 'BR', 'NL'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: BlocBuilder<SettingsCubit, Settings>(
        builder: (context, settings) {
          final cubit = context.read<SettingsCubit>();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SwitchListTile(
                title: const Text('Dark mode'),
                value: settings.darkMode,
                onChanged: cubit.setDarkMode,
              ),
              const SizedBox(height: 16),
              Text(
                'People per page',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final size in _pageSizes)
                    ChoiceChip(
                      label: Text('$size'),
                      selected: settings.pageSize == size,
                      onSelected: (_) => cubit.setPageSize(size),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Nationalities (empty = all)',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final code in _nationalities)
                    FilterChip(
                      label: Text(code),
                      selected: settings.nationalities.contains(code),
                      onSelected: (_) => cubit.toggleNationality(code),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              OutlinedButton(
                onPressed: () async {
                  await cubit.reset();
                  if (context.mounted) {
                    context.read<PeopleCubit>().load();
                  }
                },
                child: const Text('Reset settings'),
              ),
            ],
          );
        },
      ),
    );
  }
}
