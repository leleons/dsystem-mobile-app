class ErpException implements Exception {
  ErpException(this.message, {this.statusCode, this.code});

  final String message;
  final int? statusCode;
  final String? code;

  @override
  String toString() => message;
}

/// Mensagem para snackbar e banner.
String messageForUser(
  Object error, [
  String fallback = 'Não foi possível concluir a operação.',
]) {
  if (error is! ErpException) return fallback;
  return _publicMessage(error.message) ?? fallback;
}

class ApiException extends ErpException {
  ApiException(super.message, {super.statusCode, super.code});

  factory ApiException.fromStatus(int status, [dynamic body]) {
    final extracted = _messageFromBody(body);
    return switch (status) {
      400 => ApiException(
        extracted ?? 'Requisição inválida.',
        statusCode: status,
        code: 'bad_request',
      ),
      401 => UnauthorizedException(
        extracted ?? 'Sessão expirada. Entre novamente.',
      ),
      403 => ApiException(
        extracted ?? 'Você não tem permissão para esta operação.',
        statusCode: status,
        code: 'forbidden',
      ),
      404 => ApiException(
        extracted ?? 'Registro não encontrado.',
        statusCode: status,
        code: 'not_found',
      ),
      409 => ApiException(
        extracted ?? 'Conflito de dados.',
        statusCode: status,
        code: 'conflict',
      ),
      422 => ApiException(
        extracted ?? 'Não foi possível validar os dados.',
        statusCode: status,
        code: 'unprocessable',
      ),
      >= 500 => ApiException(
        'Serviço indisponível no momento. Tente novamente.',
        statusCode: status,
        code: 'server_error',
      ),
      _ => ApiException(
        extracted ?? 'Falha na comunicação.',
        statusCode: status,
        code: 'http_error',
      ),
    };
  }

  static String? _messageFromBody(dynamic body) {
    if (body is! Map) return null;
    final raw = body['message'];
    if (raw is! String) return null;
    return _publicMessage(raw);
  }
}

String? _publicMessage(String raw) {
  final message = raw.trim();
  if (message.isEmpty) return null;
  if (_leaksSecret(message)) return null;
  if (message.length > 160) return '${message.substring(0, 160)}…';
  return message;
}

bool _leaksSecret(String message) {
  final lower = message.toLowerCase();
  if (lower.contains('bearer ') ||
      lower.contains('authorization') ||
      lower.contains('accesstoken') ||
      lower.contains('password') ||
      lower.contains('senha:')) {
    return true;
  }
  if (RegExp(r'mock\.[0-9a-f]{6,}', caseSensitive: false).hasMatch(message)) {
    return true;
  }
  if (RegExp(r'eyJ[A-Za-z0-9_-]{8,}\.[A-Za-z0-9_-]{8,}').hasMatch(message)) {
    return true;
  }
  return false;
}

class UnauthorizedException extends ApiException {
  UnauthorizedException([
    super.message = 'Sessão expirada. Entre novamente.',
  ]) : super(statusCode: 401, code: 'unauthorized');
}

class NetworkException extends ErpException {
  NetworkException([
    super.message = 'Falha de rede. Verifique a conexão e tente de novo.',
  ]) : super(code: 'network');
}
