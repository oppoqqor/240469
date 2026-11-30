import 'package:material_ui/material_ui.dart';
import '../models/person.dart';

class PersonTile extends StatelessWidget {
  const PersonTile({
    super.key,
    required this.person,
    required this.onTap,
    required this.isFavourite,
    required this.onToggleFavourite,
    this.note,
  });

  final Person person;
  final VoidCallback onTap;
  final bool isFavourite;
  final VoidCallback onToggleFavourite;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final locationLine = '${person.city}, ${person.country} · ${person.nat}';
    return ListTile(
      leading: ClipOval(
        child: Image.network(
          person.thumbnail,
          width: 48,
          height: 48,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => const SizedBox(
            width: 48,
            height: 48,
            child: CircleAvatar(child: Icon(Icons.person)),
          ),
        ),
      ),
      title: Text(
        person.fullName,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: note != null && note!.isNotEmpty
          ? Text('$locationLine\n$note')
          : Text(locationLine),
      isThreeLine: note != null && note!.isNotEmpty,
      trailing: IconButton(
        icon: Icon(
          isFavourite ? Icons.star : Icons.star_border,
          color: isFavourite ? Colors.amber : null,
        ),
        onPressed: onToggleFavourite,
      ),
      onTap: onTap,
    );
  }
}
