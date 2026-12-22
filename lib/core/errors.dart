class ErpException implements Exception {
  ErpException(this.message);

  final String message;

  @override
  String toString() => message;
}
