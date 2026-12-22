class ErpException implements Exception {
  ErpException(this.message, {this.statusCode, this.code});

  final String message;
  final int? statusCode;
  final String? code;

  @override
  String toString() => message;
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
        extracted ?? 'Falha na comunicação ($status).',
        statusCode: status,
        code: 'http_error',
      ),
    };
  }

  static String? _messageFromBody(dynamic body) {
    if (body is Map && body['message'] is String) {
      return body['message'] as String;
    }
    if (body is String && body.trim().isNotEmpty) return body;
    return null;
  }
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
