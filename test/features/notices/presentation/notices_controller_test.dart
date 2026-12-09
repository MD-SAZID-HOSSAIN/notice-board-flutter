import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/app/provider_config.dart';
import 'package:notice_board/features/notices/domain/notice_filter.dart';
import 'package:notice_board/features/notices/domain/notices_exception.dart';
import 'package:notice_board/features/notices/domain/notices_repository.dart';
import 'package:notice_board/features/notices/presentation/notices_controller.dart';

import '../../../helpers/notice_fixtures.dart';

void main() {
  late ScriptedNoticesRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = ScriptedNoticesRepository();
    container = ProviderContainer(
      retry: noRetry,
      overrides: [noticesRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    // Listen, as the screen does, so the provider stays built.
    container.listen(noticesControllerProvider, (_, _) {});
  });

  AsyncValue<Object?> state() => container.read(noticesControllerProvider);

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  group('the first load', () {
    test('is loading with no data until the repository answers', () {
      expect(state().isLoading, isTrue);
      expect(state().hasValue, isFalse);
      expect(repository.fetchCount, 1);
    });

    test('ends with the notices', () async {
      repository.answer([makeNotice('a'), makeNotice('b')]);
      final snapshot = await container.read(noticesControllerProvider.future);

      expect(snapshot.notices.map((n) => n.id), ['a', 'b']);
      expect(state().hasValue, isTrue);
    });

    test(
      'ends as an error with no data, and does not retry by itself',
      () async {
        repository.fail(NoticesFailureKind.offline);
        await settle();

        expect(state().hasError, isTrue);
        expect(state().hasValue, isFalse);
        expect(state().error, isA<NoticesException>());

        await Future<void>.delayed(const Duration(milliseconds: 300));
        expect(repository.fetchCount, 1, reason: 'retry is off (X5)');
      },
    );

    test('invalidating after an error loads again from scratch', () async {
      repository.fail();
      await settle();

      container.invalidate(noticesControllerProvider);
      await settle();

      expect(state().isLoading, isTrue);
      expect(state().hasValue, isFalse, reason: 'skeletons, not the old error');
      expect(repository.fetchCount, 2);
    });
  });

  group('refresh', () {
    setUp(() async {
      repository.answer([makeNotice('a')]);
      await container.read(noticesControllerProvider.future);
    });

    test('keeps the list while it runs', () async {
      final notifier = container.read(noticesControllerProvider.notifier);
      final running = notifier.refresh();
      await settle();

      expect(state().isLoading, isTrue);
      expect(state().hasValue, isTrue, reason: 'the list stays on screen');
      expect(repository.fetchCount, 2);

      repository.answer([makeNotice('a'), makeNotice('b')]);
      await running;

      expect(state().isLoading, isFalse);
      expect(state().hasError, isFalse);
      final notices = container.read(noticesControllerProvider).requireValue;
      expect(notices.notices.map((n) => n.id), ['a', 'b']);
    });

    test('when it fails the old list stays, next to the error', () async {
      final running = container
          .read(noticesControllerProvider.notifier)
          .refresh();
      await settle();
      repository.fail(NoticesFailureKind.server);
      await running;

      expect(state().hasError, isTrue);
      expect(state().hasValue, isTrue);
      expect(state().isLoading, isFalse);
      expect(
        container.read(noticesControllerProvider).requireValue.notices,
        hasLength(1),
      );
    });

    test('a later success clears the error', () async {
      final notifier = container.read(noticesControllerProvider.notifier);
      var running = notifier.refresh();
      await settle();
      repository.fail();
      await running;

      running = notifier.refresh();
      await settle();
      repository.answer([makeNotice('a'), makeNotice('c')]);
      await running;

      expect(state().hasError, isFalse);
      expect(
        container
            .read(noticesControllerProvider)
            .requireValue
            .notices
            .map((n) => n.id),
        ['a', 'c'],
      );
    });

    test('a second refresh while one runs does nothing', () async {
      final notifier = container.read(noticesControllerProvider.notifier);
      final first = notifier.refresh();
      await settle();
      await notifier.refresh();

      expect(repository.fetchCount, 2, reason: 'one load, one refresh');
      repository.answer([makeNotice('a')]);
      await first;
    });
  });

  group('the filter and the open card', () {
    test('start on All with nothing open', () {
      expect(container.read(selectedNoticeFilterProvider), NoticeFilter.all);
      expect(container.read(openNoticeIdProvider), isNull);
    });

    test(
      'toggle opens a card, opens another in its place, closes it again',
      () {
        final open = container.read(openNoticeIdProvider.notifier);

        open.toggle('a');
        expect(container.read(openNoticeIdProvider), 'a');
        open.toggle('b');
        expect(container.read(openNoticeIdProvider), 'b');
        open.toggle('b');
        expect(container.read(openNoticeIdProvider), isNull);
      },
    );

    test('choosing another filter closes the open card', () {
      container.read(openNoticeIdProvider.notifier).toggle('a');

      container
          .read(selectedNoticeFilterProvider.notifier)
          .select(NoticeFilter.unread);

      expect(container.read(selectedNoticeFilterProvider), NoticeFilter.unread);
      expect(container.read(openNoticeIdProvider), isNull);
    });

    test('choosing a category filter selects only it and closes the card', () {
      container.read(openNoticeIdProvider.notifier).toggle('a');

      container
          .read(selectedNoticeFilterProvider.notifier)
          .select(NoticeFilter.exams);
      expect(container.read(selectedNoticeFilterProvider), NoticeFilter.exams);
      expect(container.read(openNoticeIdProvider), isNull);

      container
          .read(selectedNoticeFilterProvider.notifier)
          .select(NoticeFilter.classes);
      expect(
        container.read(selectedNoticeFilterProvider),
        NoticeFilter.classes,
      );
    });

    test(
      'choosing the filter that is already selected keeps the card open',
      () {
        container.read(openNoticeIdProvider.notifier).toggle('a');

        container
            .read(selectedNoticeFilterProvider.notifier)
            .select(NoticeFilter.all);

        expect(container.read(openNoticeIdProvider), 'a');
      },
    );
  });
}
