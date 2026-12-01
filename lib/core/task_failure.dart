class TaskFailure implements Exception {
  const TaskFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Texto seguro para mostrar al usuario: nunca expone detalles técnicos.
String failureMessage(Object error) {
  if (error is TaskFailure) return error.message;
  return 'Ocurrió un problema inesperado.';
}
