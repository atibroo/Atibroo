import 'package:atibroo/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the Atibroo home screen', (tester) async {
    await tester.pumpWidget(const AtibrooApp());

    expect(find.text('Atibroo'), findsOneWidget);
    expect(find.byIcon(Icons.language), findsOneWidget);
    expect(find.byIcon(Icons.favorite), findsOneWidget);
  });
}
