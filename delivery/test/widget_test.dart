import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:delivery/main.dart';

void main() {
  testWidgets('home chat opens support and product order now opens additions', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const FoodDesignApp());

    expect(find.byKey(const Key('figma-screen')), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Ir a inicio'), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Abrir producto 1'), findsOneWidget);

    await tester.tap(
      find.bySemanticsLabel('Abrir soporte'),
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Enviar mensaje'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Volver'), warnIfMissed: false);
    await tester.pumpAndSettle();

    await tester.tap(
      find.bySemanticsLabel('Abrir producto 1'),
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Ordenar ahora'), findsOneWidget);

    await tester.tap(
      find.bySemanticsLabel('Ordenar ahora'),
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Tomato'), findsOneWidget);
    expect(find.bySemanticsLabel('Ordenar ahora'), findsOneWidget);
  });
}
