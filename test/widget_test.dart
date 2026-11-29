import 'package:agenda_tarefas/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('abre o app e vai para a tela de login', (tester) async {
    // simula a tela de um celular
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const AgendaApp());
    expect(find.text('COMEÇAR'), findsOneWidget);

    await tester.tap(find.text('COMEÇAR'));
    await tester.pumpAndSettle();

    expect(find.text('ENTRAR'), findsWidgets);
  });
}
