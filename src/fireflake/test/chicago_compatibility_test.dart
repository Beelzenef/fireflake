import 'package:chicago/chicago.dart' as chicago;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Chicago button works with Material and keyboard input',
      (tester) async {
    var pressed = false;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: chicago.PushButton<Object>(
          label: 'Open project',
          onPressed: () => pressed = true,
        ),
      ),
    ));

    Focus.of(tester.element(find.text('Open project'))).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    expect(pressed, isTrue);
  });
}
