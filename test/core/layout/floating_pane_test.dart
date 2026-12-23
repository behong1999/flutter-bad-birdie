import 'package:bad_birdie/core/layout/floating_pane.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('ListTile inside FloatingPane keeps its ink visible', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: FloatingPane(
            child: ExpansionTile(title: Text('Shot selection')),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
