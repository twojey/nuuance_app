import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Finds simple text', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: Text('Bienvenue chez Nuuance !'),
      ),
    ));

    expect(find.text('Bienvenue chez Nuuance !'), findsOneWidget);
  });
}
