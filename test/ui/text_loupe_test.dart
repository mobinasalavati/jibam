import 'package:financial_management/core/widgets/text_loupe.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late TextMagnifierConfiguration original;
  setUp(() {
    original = TextMagnifier.adaptiveMagnifierConfiguration;
    installTextLoupe();
  });
  tearDown(() => TextMagnifier.adaptiveMagnifierConfiguration = original);

  Future<TestGesture> longPress(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: TextField(
              controller: TextEditingController(text: 'سکه پارسیان دیباگلد'),
              textDirection: TextDirection.rtl,
            ),
          ),
        ),
      ),
    );
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(EditableText)),
    );
    await tester.pump(const Duration(seconds: 1));
    await gesture.moveBy(const Offset(2, 0));
    await tester.pumpAndSettle();
    return gesture;
  }

  testWidgets('no magnifier covers the text on an iPhone', (tester) async {
    final gesture = await longPress(tester);

    expect(find.byType(RawMagnifier), findsNothing);
    expect(find.byType(CupertinoTextMagnifier), findsNothing);
    await gesture.up();
    await tester.pumpAndSettle();
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
