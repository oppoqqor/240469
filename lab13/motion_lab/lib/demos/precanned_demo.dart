import 'package:animations/animations.dart';
import 'package:material_ui/material_ui.dart';

class PrecannedDemo extends StatefulWidget {
  const PrecannedDemo({super.key});

  @override
  State<PrecannedDemo> createState() => _PrecannedDemoState();
}

class _PrecannedDemoState extends State<PrecannedDemo> {
  int _tab = 0;

  void _openDialog() {
    showModal<void>(
      context: context,
      configuration: const FadeScaleTransitionConfiguration(),
      builder: (context) => AlertDialog(
        title: const Text('Fade scale modal'),
        content: const Text('Opened with showModal and FadeScaleTransitionConfiguration.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final page = switch (_tab) {
      0 => const Inbox(key: ValueKey('inbox')),
      1 => const Starred(key: ValueKey('starred')),
      _ => const OnboardingSteps(key: ValueKey('onboarding')),
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pre-canned (Material motion)'),
        actions: [
          TextButton(onPressed: _openDialog, child: const Text('Dialog')),
        ],
      ),
      body: PageTransitionSwitcher(
        transitionBuilder: (child, primary, secondary) => FadeThroughTransition(
          animation: primary,
          secondaryAnimation: secondary,
          child: child,
        ),
        child: page,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.inbox), label: 'Inbox'),
          NavigationDestination(icon: Icon(Icons.star), label: 'Starred'),
          NavigationDestination(icon: Icon(Icons.swipe), label: 'Onboarding'),
        ],
      ),
    );
  }
}

class Inbox extends StatelessWidget {
  const Inbox({super.key});

  @override
  Widget build(BuildContext context) => ListView(
        children: [
          for (var i = 1; i <= 5; i++)
            OpenContainer(
              closedBuilder: (context, open) =>
                  ListTile(title: Text('Message $i'), onTap: open),
              openBuilder: (context, close) => Scaffold(
                appBar: AppBar(title: Text('Message $i')),
                body: const Center(child: Text('The tile grew into this page.')),
              ),
            ),
        ],
      );
}

class Starred extends StatelessWidget {
  const Starred({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: Text('No starred messages'));
}

class OnboardingSteps extends StatefulWidget {
  const OnboardingSteps({super.key});

  @override
  State<OnboardingSteps> createState() => _OnboardingStepsState();
}

class _OnboardingStepsState extends State<OnboardingSteps> {
  static const _steps = [
    (title: 'Step 1 of 3', body: 'Welcome! Tap Next to slide along the X axis.'),
    (title: 'Step 2 of 3', body: 'SharedAxisTransition shows spatial order between steps.'),
    (title: 'Step 3 of 3', body: 'Tap Back to reverse the horizontal slide.'),
  ];

  int _step = 0;
  bool _reverse = false;

  void _goTo(int next) => setState(() {
        _reverse = next < _step;
        _step = next;
      });

  @override
  Widget build(BuildContext context) {
    final current = _steps[_step];
    return Column(
      children: [
        Expanded(
          child: PageTransitionSwitcher(
            reverse: _reverse,
            transitionBuilder: (child, primary, secondary) => SharedAxisTransition(
              animation: primary,
              secondaryAnimation: secondary,
              transitionType: SharedAxisTransitionType.horizontal,
              child: child,
            ),
            child: Center(
              key: ValueKey(_step),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(current.title, style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: 12),
                    Text(current.body, textAlign: TextAlign.center),
                  ],
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              OutlinedButton(
                onPressed: _step > 0 ? () => _goTo(_step - 1) : null,
                child: const Text('Back'),
              ),
              FilledButton(
                onPressed: _step < _steps.length - 1 ? () => _goTo(_step + 1) : null,
                child: const Text('Next'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
