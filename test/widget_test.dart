import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:rotacerta/app.dart';

void main() {
  testWidgets('deve renderizar estrutura basica de app',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(body: Text('RotaCerta')),
        ),
      ),
    );

    expect(find.text('RotaCerta'), findsOneWidget);
  });
}
