import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motion_lab/demos/animated_list_demo.dart';
import 'package:motion_lab/demos/custom_demo.dart';
import 'package:motion_lab/demos/explicit_demo.dart';
import 'package:motion_lab/demos/hero_demo.dart';
import 'package:motion_lab/demos/implicit_demo.dart';
import 'package:motion_lab/demos/staggered_demo.dart';
import 'package:motion_lab/widgets/ring_painter.dart';
import 'package:motion_lab/widgets/wave_painter.dart';

void main() {
  testWidgets('ImplicitDemo box grows smoothly to 220', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ImplicitDemo()));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final midWidth = tester.getSize(find.byType(AnimatedContainer)).width;
    expect(midWidth, greaterThan(100));
    expect(midWidth, lessThan(220));

    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(AnimatedContainer)).width, 220);
  });

  testWidgets('ImplicitDemo AnimatedOpacity reaches 1.0 after tap', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ImplicitDemo()));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    final fade = tester.widget<FadeTransition>(
      find.descendant(
        of: find.byType(AnimatedOpacity),
        matching: find.byType(FadeTransition),
      ),
    );
    expect(fade.opacity.value, 1.0);
  });

  testWidgets('ExplicitDemo reaches 50 % after 1 second', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ExplicitDemo()));

    await tester.tap(find.text('Forward'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('50 %'), findsOneWidget);
  });

  testWidgets('StaggeredDemo box reaches 200 width after tap', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: StaggeredDemo()));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byType(Container)).width, 200);
  });

  testWidgets('AnimatedListDemo inserts Item 4 and deletes it', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AnimatedListDemo()));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('Item 4'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.widgetWithText(ListTile, 'Item 4'),
        matching: find.byIcon(Icons.delete),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Item 4'), findsNothing);
  });

  testWidgets('HeroDemo opens detail screen showing box-0', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HeroDemo()));

    await tester.tap(find.text('Red'));
    await tester.pumpAndSettle();

    expect(find.text('box-0'), findsOneWidget);
  });

  test('RingPainter.shouldRepaint checks progress changes', () {
    expect(const RingPainter(0.5).shouldRepaint(const RingPainter(0.5)), isFalse);
    expect(const RingPainter(0.5).shouldRepaint(const RingPainter(0.75)), isTrue);
  });

  testWidgets('CustomDemo pumps for 1 second with WavePainter', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CustomDemo()));
    await tester.pump(const Duration(seconds: 1));

    expect(
      find.byWidgetPredicate((w) => w is CustomPaint && w.painter is WavePainter),
      findsOneWidget,
    );
  });
}
