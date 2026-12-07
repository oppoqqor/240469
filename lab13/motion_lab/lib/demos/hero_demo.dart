import 'package:material_ui/material_ui.dart';

class HeroDemo extends StatelessWidget {
  const HeroDemo({super.key});

  static const _items = [
    (label: 'Red', color: Colors.red),
    (label: 'Green', color: Colors.green),
    (label: 'Blue', color: Colors.blue),
    (label: 'Amber', color: Colors.amber),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shared element (Hero)')),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16),
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        children: [
          for (final (i, item) in _items.indexed)
            GestureDetector(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => HeroDetail(
                    tag: 'box-$i',
                    titleTag: 'title-$i',
                    label: item.label,
                    color: item.color,
                  ),
                ),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'box-$i',
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Container(color: item.color),
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomLeft,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Hero(
                        tag: 'title-$i',
                        child: Material(
                          color: Colors.transparent,
                          child: Text(
                            item.label,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class HeroDetail extends StatelessWidget {
  const HeroDetail({
    super.key,
    required this.tag,
    required this.titleTag,
    required this.label,
    required this.color,
  });

  final String tag;
  final String titleTag;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tag)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Stack(
              children: [
                Hero(
                  tag: tag,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Container(height: 260, color: color),
                  ),
                ),
                Positioned(
                  left: 16,
                  bottom: 16,
                  child: Hero(
                    tag: titleTag,
                    child: Material(
                      color: Colors.transparent,
                      child: Text(
                        label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Same tag on two routes: Flutter flies the widget between them.'),
          ),
        ],
      ),
    );
  }
}
