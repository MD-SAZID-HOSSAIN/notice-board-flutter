import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/app/provider_config.dart';
import 'package:notice_board/features/notices/domain/notices_repository.dart';

import '../../../helpers/fakes.dart';

void main() {
  test('fails fast when nobody overrides the repository', () {
    final container = ProviderContainer(retry: noRetry);
    addTearDown(container.dispose);

    expect(
      () => container.read(noticesRepositoryProvider),
      throwsA(
        predicate<Object>((e) => e.toString().contains('must be overridden')),
      ),
    );
  });

  test('returns the override that main.dart (or a test) supplies', () {
    const fake = FakeNoticesRepository();
    final container = ProviderContainer(
      retry: noRetry,
      overrides: [noticesRepositoryProvider.overrideWithValue(fake)],
    );
    addTearDown(container.dispose);

    expect(container.read(noticesRepositoryProvider), same(fake));
  });
}
