/// How long the fake API takes to answer (D-01).
class MockApiConfig {
  const MockApiConfig({
    this.loadDelay = const Duration(seconds: 5),
    this.saveDelay = const Duration(milliseconds: 500),
  });

  /// `GET /notices`. Long enough to see the loading state.
  final Duration loadDelay;

  /// `POST /notices/{id}/read` and `POST /notices/read-all`.
  final Duration saveDelay;
}
