import 'package:material_ui/material_ui.dart';

class ImplicitDemo extends StatefulWidget {
  const ImplicitDemo({super.key});

  @override
  State<ImplicitDemo> createState() => _ImplicitDemoState();
}

class _ImplicitDemoState extends State<ImplicitDemo> {
  bool _big = false;
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Implicit animations')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 240,
              height: 40,
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOutBack,
                alignment: _big ? Alignment.centerRight : Alignment.centerLeft,
                child: const Icon(Icons.circle, color: Colors.teal, size: 20),
              ),
            ),
            AnimatedPadding(
              duration: const Duration(milliseconds: 600),
              padding: EdgeInsets.all(_big ? 20 : 4),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeInOut,
                width: _big ? 220 : 100,
                height: _big ? 220 : 100,
                decoration: BoxDecoration(
                  color: _big ? Colors.teal : Colors.orange,
                  borderRadius: BorderRadius.circular(_big ? 48 : 8),
                ),
              ),
            ),
            const SizedBox(height: 12),
            AnimatedOpacity(
              opacity: _big ? 1.0 : 0.2,
              duration: const Duration(milliseconds: 400),
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 400),
                style: TextStyle(
                  fontSize: _big ? 24 : 16,
                  fontWeight: _big ? FontWeight.bold : FontWeight.normal,
                  color: _big ? Colors.teal : Colors.orange,
                ),
                child: const Text('Hello, motion!'),
              ),
            ),
            const SizedBox(height: 12),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: ScaleTransition(scale: animation, child: child),
              ),
              child: Text(
                '$_count',
                key: ValueKey(_count),
                style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => setState(() {
          _big = !_big;
          _count++;
        }),
        child: const Icon(Icons.play_arrow),
      ),
    );
  }
}
