/// Why a request to the notices service failed, in terms the screens can use.
enum NoticesFailureKind {
  /// The device could not reach the service (no connection, or a timeout).
  offline,

  /// The service answered with an error.
  server,

  /// Anything else, including an answer the app could not understand.
  unexpected,
}

/// The only error the repository throws.
///
/// Screens show a friendly message based on [kind]. They never show [cause] or
/// any raw error text; [cause] is kept only so a developer can log it.
class NoticesException implements Exception {
  const NoticesException(this.kind, {this.cause});

  final NoticesFailureKind kind;

  /// The underlying error, for logs only.
  final Object? cause;

  @override
  String toString() => 'NoticesException(${kind.name})';
}
