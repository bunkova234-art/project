// Этот файл предоставлен шаблоном Flutter для основных тестов виджетов.
// Вы можете выполнить его с помощью `flutter test`.
// Поскольку это запускает и отображает виджет, вы можете выполнить тесты производительности
// с помощью `flutter run --profile test/widget_test.dart`.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:finwise/main.dart'; // ИЗМЕНИТЕ НА ВАШЕ ИМЯ ПАКЕТА

void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that our counter starts at 0.
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    // Tap the '+' icon and trigger a frame.
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    // Verify that our counter has incremented.
    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });
}
