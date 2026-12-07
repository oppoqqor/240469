import 'package:material_ui/material_ui.dart';

class AnimatedListDemo extends StatefulWidget {
  const AnimatedListDemo({super.key});

  @override
  State<AnimatedListDemo> createState() => _AnimatedListDemoState();
}

class _AnimatedListDemoState extends State<AnimatedListDemo> {
  final _listKey = GlobalKey<AnimatedListState>();
  final _items = <int>[1, 2, 3];
  int _next = 4;

  void _add() {
    _items.insert(0, _next++);
    _listKey.currentState!.insertItem(0, duration: const Duration(milliseconds: 300));
  }

  void _remove(int index) {
    if (index < 0 || index >= _items.length) return;
    final removed = _items.removeAt(index);
    _listKey.currentState!.removeItem(
      index,
      (context, animation) => _buildItem(removed, animation, removing: true),
      duration: const Duration(milliseconds: 300),
    );
  }

  Widget _buildItem(int item, Animation<double> animation, {bool removing = false}) {
    return SizeTransition(
      sizeFactor: animation,
      child: FadeTransition(
        opacity: animation,
        child: Card(
          child: ListTile(
            title: Text('Item $item'),
            trailing: removing
                ? null
                : IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => _remove(_items.indexOf(item)),
                  ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Animated list'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ShoppingListDemo()),
            ),
            child: const Text('Shopping'),
          ),
        ],
      ),
      body: AnimatedList(
        key: _listKey,
        initialItemCount: _items.length,
        itemBuilder: (context, index, animation) => _buildItem(_items[index], animation),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _add,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _ShoppingItem {
  const _ShoppingItem(this.name, this.note);
  final String name;
  final String note;
}

class ShoppingListDemo extends StatefulWidget {
  const ShoppingListDemo({super.key});

  @override
  State<ShoppingListDemo> createState() => _ShoppingListDemoState();
}

class _ShoppingListDemoState extends State<ShoppingListDemo> {
  final _listKey = GlobalKey<AnimatedListState>();
  final _textController = TextEditingController();
  final _items = <_ShoppingItem>[
    const _ShoppingItem('Milk', '2 litres'),
    const _ShoppingItem('Bread', 'whole wheat'),
    const _ShoppingItem('Rice', '1 kg'),
    const _ShoppingItem('Coffee', 'just added'),
  ];
  bool _clearing = false;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _add() {
    final name = _textController.text.trim();
    if (name.isEmpty) return;
    _textController.clear();
    setState(() => _items.insert(0, _ShoppingItem(name, 'just added')));
    _listKey.currentState!.insertItem(0, duration: const Duration(milliseconds: 300));
  }

  void _remove(int index) {
    if (index < 0 || index >= _items.length) return;
    late final _ShoppingItem removed;
    setState(() => removed = _items.removeAt(index));
    _listKey.currentState!.removeItem(
      index,
      (context, animation) => _buildRow(removed, animation, removing: true),
      duration: const Duration(milliseconds: 300),
    );
  }

  Future<void> _clearAll() async {
    if (_clearing || _items.isEmpty) return;
    _clearing = true;
    while (_items.isNotEmpty && mounted) {
      _remove(0);
      await Future<void>.delayed(const Duration(milliseconds: 80));
    }
    _clearing = false;
  }

  Widget _buildRow(
    _ShoppingItem item,
    Animation<double> animation, {
    bool removing = false,
  }) {
    final tile = Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: const Icon(Icons.radio_button_unchecked),
        title: Text(item.name),
        subtitle: Text(removing ? 'removing...' : item.note),
        trailing: removing
            ? null
            : IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => _remove(_items.indexOf(item)),
              ),
      ),
    );

    if (removing) {
      return SizeTransition(
        sizeFactor: animation,
        child: FadeTransition(opacity: animation, child: tile),
      );
    }
    return SlideTransition(
      position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero).animate(
        CurvedAnimation(parent: animation, curve: Curves.easeOut),
      ),
      child: tile,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping list'),
        actions: [
          TextButton(
            onPressed: _items.isEmpty ? null : _clearAll,
            child: const Text('Clear all'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _textController,
                    decoration: const InputDecoration(
                      hintText: 'Add an item...',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onSubmitted: (_) => _add(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(onPressed: _add, child: const Text('Add')),
              ],
            ),
          ),
          Expanded(
            child: AnimatedList(
              key: _listKey,
              initialItemCount: _items.length,
              itemBuilder: (context, index, animation) =>
                  _buildRow(_items[index], animation),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              _items.isEmpty
                  ? 'Your shopping list is empty'
                  : '${_items.length} ${_items.length == 1 ? 'item' : 'items'}',
            ),
          ),
        ],
      ),
    );
  }
}
