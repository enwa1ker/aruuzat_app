import 'package:aruuzat_app/main.dart';
import 'package:aruuzat_app/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('shows login screen when user is not authenticated', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(),
        child: const MaterialApp(home: AuthGate()),
      ),
    );

    expect(find.text('Аруузат'), findsOneWidget);
    expect(find.text('Войти'), findsOneWidget);
    expect(find.text('Демо-доступы (нажмите, чтобы подставить)'), findsOneWidget);
  });

  testWidgets('demo login navigates client to home tab bar', (tester) async {
    await tester.pumpWidget(const AruuzatApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('0555123456 / 1234'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Войти'));
    await tester.pumpAndSettle();

    expect(find.text('Главная'), findsOneWidget);
    expect(find.text('Услуги'), findsOneWidget);
    expect(find.text('Мастера'), findsOneWidget);
    expect(find.text('Профиль'), findsOneWidget);
  });
}
