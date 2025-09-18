import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:povelika/main.dart';

void main() {
  testWidgets('Povelika app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const PovelikaApp());

    // Verify that the app starts with the home screen
    expect(find.text('Povelika - Тепловизионный анализ'), findsOneWidget);
    expect(find.text('Добро пожаловать в Povelika'), findsOneWidget);
  });

  testWidgets('Home screen navigation test', (WidgetTester tester) async {
    await tester.pumpWidget(const PovelikaApp());

    // Verify that quick action buttons are present
    expect(find.text('Тепловая карта'), findsOneWidget);
    expect(find.text('Верификация'), findsOneWidget);
    expect(find.text('Планирование обработок'), findsOneWidget);
    expect(find.text('Отчеты'), findsOneWidget);
  });

  testWidgets('Floating action button test', (WidgetTester tester) async {
    await tester.pumpWidget(const PovelikaApp());

    // Verify that the floating action button is present
    expect(find.byType(FloatingActionButton), findsOneWidget);

    // Tap the floating action button
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    // Verify that the import dialog appears
    expect(find.text('Импорт данных'), findsOneWidget);
    expect(find.text('SD-карта'), findsOneWidget);
    expect(find.text('DJI SDK'), findsOneWidget);
  });
}
