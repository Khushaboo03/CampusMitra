class AppException implements Exception {
  AppException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => message;
}

class AuthAppException extends AppException {
  AuthAppException(super.message, {super.code});
}

class PermissionAppException extends AppException {
  PermissionAppException(super.message, {super.code});
}

class UnityAppException extends AppException {
  UnityAppException(super.message, {super.code});
}

class QrAppException extends AppException {
  QrAppException(super.message, {super.code});
}
