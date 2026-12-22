import 'package:dsystem_mobile/app.dart';
import 'package:dsystem_mobile/app_container.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

Future<AppContainer> testApp({bool loggedIn = false}) async {
  final app = AppContainer.testing(
    clock: () => DateTime(2026, 12, 22, 10),
  );
  await app.erp.load();
  if (loggedIn) {
    await app.session.login(
      email: 'gerente@alfacomercial.com.br',
      password: 'demo123',
      companyId: 'ALFA',
    );
  }
  return app;
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('pt_BR');
  });

  testWidgets('login validates required fields', (tester) async {
    final app = await testApp();
    await tester.pumpWidget(
      DSystemApp(sessionController: app.session, erp: app.erp),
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
    final app = await testApp();
    await tester.pumpWidget(
      DSystemApp(sessionController: app.session, erp: app.erp),
    );

    await tester.tap(find.text('Preencher dados de demonstração'));
    await tester.pump();
    await tester.tap(find.text('Entrar'));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('Painel'), findsWidgets);
    expect(find.text('Faturamento do mês'), findsOneWidget);
    expect(find.text('Clientes'), findsWidgets);
    expect(find.text('Produtos'), findsWidgets);
    expect(find.text('Vendas'), findsWidgets);
    expect(find.text('Financeiro'), findsWidgets);
  });

  testWidgets('logout returns to login and hides the shell', (tester) async {
    final app = await testApp(loggedIn: true);
    await tester.pumpWidget(
      DSystemApp(sessionController: app.session, erp: app.erp),
    );
    await tester.pumpAndSettle();
    expect(find.text('Faturamento do mês'), findsOneWidget);

    await tester.tap(find.byTooltip('Sair'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sair'));
    await tester.pumpAndSettle();

    expect(find.text('Entrar'), findsOneWidget);
    expect(find.text('Faturamento do mês'), findsNothing);
    expect(app.session.isLoggedIn, isFalse);
    expect(app.tokens.hasToken, isFalse);
  });

  testWidgets('unauthenticated session stays on login', (tester) async {
    final app = await testApp();
    await tester.pumpWidget(
      DSystemApp(sessionController: app.session, erp: app.erp),
    );
    await tester.pumpAndSettle();
    expect(find.text('Entrar'), findsOneWidget);
    expect(find.text('Faturamento do mês'), findsNothing);
  });

  testWidgets('bottom navigation opens clientes', (tester) async {
    final app = await testApp(loggedIn: true);
    await tester.pumpWidget(
      DSystemApp(sessionController: app.session, erp: app.erp),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Clientes').last);
    await tester.pumpAndSettle();

    expect(find.text('Horizonte'), findsOneWidget);
    expect(find.textContaining('Bom Preço'), findsWidgets);
  });

  testWidgets('tabs show catalog, sales and finance data', (tester) async {
    final app = await testApp(loggedIn: true);
    await tester.pumpWidget(
      DSystemApp(sessionController: app.session, erp: app.erp),
    );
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
    expect(find.text('Pendentes'), findsWidgets);
  });

  testWidgets('creates a customer from the form', (tester) async {
    final app = await testApp(loggedIn: true);

    await tester.pumpWidget(
      DSystemApp(sessionController: app.session, erp: app.erp),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clientes').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Novo cliente'));
    await tester.pumpAndSettle();
    expect(find.text('Novo cliente'), findsOneWidget);

    Future<void> fill(String label, String value) async {
      final field = find.ancestor(
        of: find.text(label),
        matching: find.byType(TextFormField),
      );
      await tester.ensureVisible(field);
      await tester.pumpAndSettle();
      await tester.enterText(field, value);
    }

    await fill('Razão social', 'Nova Industria Ltda');
    await fill('Nome fantasia', 'Nova Ind');
    await fill('CPF ou CNPJ', '39053344705');
    await fill('E-mail', 'contato@novaind.com.br');
    await fill('Telefone', '11999990000');
    await fill('Cidade', 'Osasco');
    await fill('UF', 'SP');
    await fill('Segmento', 'Indústria');
    await fill('Limite de crédito', '15000');
    await tester.ensureVisible(find.text('Cadastrar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cadastrar'));
    await tester.pumpAndSettle();

    expect(
      app.erp.customerList.any((customer) => customer.tradeName == 'Nova Ind'),
      isTrue,
    );

    await tester.enterText(find.byType(TextField).first, '39053344705');
    await tester.pumpAndSettle();
    expect(find.text('Nova Ind'), findsOneWidget);
  });
}
