import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/app/provider_config.dart';

void main() {
  /// A provider that always fails with an `Exception`, the kind Riverpod
  /// retries by default (a `DioException` is one of them).
  late int builds;
  late FutureProvider<int> failing;

  setUp(() {
    builds = 0;
    failing = FutureProvider<int>((ref) async {
      builds++;
      throw Exception('boom');
    });
  });

  Future<void> letRetriesHappen() =>
      Future<void>.delayed(const Duration(milliseconds: 500));

  test('noRetry never asks for a retry', () {
    expect(noRetry(0, Exception('x')), isNull);
    expect(noRetry(5, Exception('x')), isNull);
  });

  test(
    'control: with the default policy a failed provider is retried',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      container.listen(failing, (_, _) {});

      await letRetriesHappen();

      expect(builds, greaterThan(1));
    },
  );

  test('with noRetry a failed provider stays failed and builds once', () async {
    final container = ProviderContainer(retry: noRetry);
    addTearDown(container.dispose);
    container.listen(failing, (_, _) {});

    await letRetriesHappen();

    expect(builds, 1);
    expect(container.read(failing).hasError, isTrue);
  });
}
