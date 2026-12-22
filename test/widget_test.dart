import 'package:dsystem_mobile/app.dart';
import 'package:dsystem_mobile/core/session_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('pt_BR');
  });

  testWidgets('login validates required fields', (tester) async {
    await tester.pumpWidget(
      DSystemApp(sessionController: SessionController()),
    );

    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();

    expect(find.text('Informe o e-mail'), findsOneWidget);
    expect(find.text('Informe a senha'), findsOneWidget);
    expect(find.text('Informe a identificação da empresa'), findsOneWidget);

    await tester.ensureVisible(find.text('Preencher dados de demonstração'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Preencher dados de demonstração'));
    await tester.pump();
    expect(find.text('Informe o e-mail'), findsNothing);
    expect(find.text('Informe a senha'), findsNothing);
    expect(find.text('Informe a identificação da empresa'), findsNothing);
  });

  testWidgets('demo login reaches dashboard', (tester) async {
    await tester.pumpWidget(
      DSystemApp(sessionController: SessionController()),
    );

    await tester.tap(find.text('Preencher dados de demonstração'));
    await tester.pump();
    await tester.tap(find.text('Entrar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text('Painel'), findsWidgets);
    expect(find.text('Faturamento do mês'), findsOneWidget);
    expect(find.text('Clientes'), findsWidgets);
    expect(find.text('Produtos'), findsWidgets);
    expect(find.text('Vendas'), findsWidgets);
    expect(find.text('Financeiro'), findsWidgets);
  });

  testWidgets('bottom navigation opens clientes', (tester) async {
    final session = SessionController();
    session.login(
      email: 'gerente@alfacomercial.com.br',
      companyId: 'ALFA',
    );

    await tester.pumpWidget(DSystemApp(sessionController: session));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Clientes').last);
    await tester.pumpAndSettle();

    expect(find.text('Horizonte'), findsOneWidget);
    expect(find.textContaining('Bom Preço'), findsWidgets);
  });

  testWidgets('tabs show catalog, sales and finance data', (tester) async {
    final session = SessionController();
    session.login(
      email: 'gerente@alfacomercial.com.br',
      companyId: 'ALFA',
    );

    await tester.pumpWidget(DSystemApp(sessionController: session));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Produtos').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('Notebook Dell'), findsWidgets);

    await tester.tap(find.text('Vendas').last);
    await tester.pumpAndSettle();
    expect(find.text('PV-2026-0841'), findsOneWidget);

    await tester.tap(find.text('Financeiro').last);
    await tester.pumpAndSettle();
    expect(find.text('A receber'), findsWidgets);
    expect(find.textContaining('NF-e 841'), findsOneWidget);
  });
}
