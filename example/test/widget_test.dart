import 'package:document_detection_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows both scan buttons', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ScanPage()));

    expect(find.text('Scan document'), findsOneWidget);
    expect(find.text('Open from gallery'), findsOneWidget);
    expect(find.text('No document scanned yet.'), findsOneWidget);
  });
}
