abstract final class LoginValidators {
  static final RegExp _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Informe o e-mail';
    if (!_email.hasMatch(text)) return 'E-mail inválido';
    return null;
  }

  static String? password(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'Informe a senha';
    if (text.length < 6) return 'A senha deve ter pelo menos 6 caracteres';
    return null;
  }

  static String? company(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Informe a identificação da empresa';
    if (text.length < 3) return 'Identificação muito curta';
    return null;
  }
}
