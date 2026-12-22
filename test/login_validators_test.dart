import 'package:dsystem_mobile/features/auth/login_validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LoginValidators.email', () {
    test('rejects empty', () {
      expect(LoginValidators.email(''), 'Informe o e-mail');
      expect(LoginValidators.email('   '), 'Informe o e-mail');
    });

    test('rejects invalid format', () {
      expect(LoginValidators.email('gerente'), 'E-mail inválido');
      expect(LoginValidators.email('a@b'), 'E-mail inválido');
    });

    test('accepts valid email', () {
      expect(LoginValidators.email('gerente@alfacomercial.com.br'), isNull);
    });
  });

  group('LoginValidators.password', () {
    test('rejects empty and short', () {
      expect(LoginValidators.password(''), 'Informe a senha');
      expect(
        LoginValidators.password('12345'),
        'A senha deve ter pelo menos 6 caracteres',
      );
    });

    test('accepts 6+ characters', () {
      expect(LoginValidators.password('demo123'), isNull);
    });
  });

  group('LoginValidators.company', () {
    test('rejects empty and short', () {
      expect(LoginValidators.company(''), 'Informe a identificação da empresa');
      expect(LoginValidators.company('AB'), 'Identificação muito curta');
    });

    test('accepts CNPJ-like values', () {
      expect(LoginValidators.company('12.345.678/0001-90'), isNull);
      expect(LoginValidators.company('ALFA'), isNull);
    });
  });
}
