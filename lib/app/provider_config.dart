/// Riverpod retry policy: never retry.
///
/// Riverpod 3 retries a failed provider by default (for `Exception`s such as a
/// `DioException`), which would hide the error state behind a silent reload.
/// The app must show the error and let the user press Retry, so a failed
/// provider has to stay failed. Pass this to `ProviderScope(retry: ...)` and to
/// every `ProviderContainer(retry: ...)` in tests.
Duration? noRetry(int retryCount, Object error) => null;
