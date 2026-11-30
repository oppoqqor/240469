import 'package:material_ui/material_ui.dart';
import '../models/person.dart';

class PersonTile extends StatelessWidget {
  const PersonTile({
    super.key,
    required this.person,
    required this.onTap,
  });

  final Person person;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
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
      subtitle: Text('${person.city}, ${person.country} · ${person.nat}'),
      onTap: onTap,
    );
  }
}
