import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/features/notices/domain/read_overlay.dart';

bool _serverSaysNothingIsRead(String id) => false;

/// Starts a single save and returns the new state and the save's number.
(ReadOverlay, int) _single(
  ReadOverlay o,
  String id, {
  bool serverRead = false,
}) {
  final started = o.startSingle(id, serverRead: serverRead)!;
  return (started.state, started.opId);
}

(ReadOverlay, int) _bulk(
  ReadOverlay o,
  List<String> all, {
  Set<String> serverRead = const <String>{},
}) {
  final started = o.startBulk(allIds: all, serverReadIds: serverRead)!;
  return (started.state, started.opId);
}

ReadOverlay _end(ReadOverlay o, int opId, {required bool ok}) =>
    o.finish(opId, success: ok, serverRead: _serverSaysNothingIsRead);

void main() {
  group('starting a save marks it read at once', () {
    test('a single save covers its notice before it ends', () {
      final (o, _) = _single(ReadOverlay.empty, 'a');

      expect(o.covers('a'), isTrue);
      expect(o.covers('b'), isFalse);
      expect(o.inFlight, hasLength(1));
      expect(o.confirmed, isEmpty);
    });

    test('a bulk save covers every unread notice before it ends', () {
      final (o, _) = _bulk(ReadOverlay.empty, ['a', 'b', 'c']);

      expect(['a', 'b', 'c'].every(o.covers), isTrue);
      expect(o.bulkInFlight, isTrue);
    });

    test('starting leaves the old value alone (values do not change)', () {
      const before = ReadOverlay.empty;
      _single(before, 'a');

      expect(before.covers('a'), isFalse);
      expect(before.inFlight, isEmpty);
    });
  });

  group('the double-tap guard', () {
    test('a second single save of the same notice is not started', () {
      final (o, _) = _single(ReadOverlay.empty, 'a');

      expect(o.startSingle('a', serverRead: false), isNull);
    });

    test('a notice the server shows as read needs no save', () {
      expect(ReadOverlay.empty.startSingle('a', serverRead: true), isNull);
    });

    test('a notice already confirmed needs no save', () {
      final (o1, id) = _single(ReadOverlay.empty, 'a');
      final o2 = _end(o1, id, ok: true);

      expect(o2.startSingle('a', serverRead: false), isNull);
    });

    test('after a failed save the notice can be tapped again', () {
      final (o1, id) = _single(ReadOverlay.empty, 'a');
      final o2 = _end(o1, id, ok: false);

      expect(o2.startSingle('a', serverRead: false), isNotNull);
    });

    test(
      'a bulk save covering the notice does not block its own save (D-12)',
      () {
        final (o, _) = _bulk(ReadOverlay.empty, ['a', 'b']);

        expect(o.startSingle('a', serverRead: false), isNotNull);
      },
    );
  });

  group('the duplicate-bulk guard', () {
    test('a second Mark all read while one runs is not started', () {
      final (o, _) = _bulk(ReadOverlay.empty, ['a', 'b']);

      expect(o.startBulk(allIds: ['a', 'b', 'c'], serverReadIds: {}), isNull);
    });

    test('nothing unread means nothing to start', () {
      expect(
        ReadOverlay.empty.startBulk(
          allIds: ['a', 'b'],
          serverReadIds: {'a', 'b'},
        ),
        isNull,
      );
    });

    test('it skips what the server shows as read or has confirmed', () {
      final (o1, id) = _single(ReadOverlay.empty, 'b');
      final o2 = _end(o1, id, ok: true);

      final (o3, _) = _bulk(o2, ['a', 'b', 'c'], serverRead: {'c'});

      expect(o3.inFlight.values.single.ids, {'a'});
    });

    test('it covers a notice whose single save is still running', () {
      final (o1, _) = _single(ReadOverlay.empty, 'a');
      final (o2, _) = _bulk(o1, ['a', 'b']);

      expect(o2.inFlight.values.last.ids, {'a', 'b'});
    });

    test('a new one can start after the first ended', () {
      final (o1, id) = _bulk(ReadOverlay.empty, ['a']);
      final o2 = _end(o1, id, ok: true);

      expect(o2.startBulk(allIds: ['a', 'b'], serverReadIds: {}), isNotNull);
    });
  });

  group('success', () {
    test('confirms the notices and clears the save', () {
      final (o1, id) = _single(ReadOverlay.empty, 'a');
      final o2 = _end(o1, id, ok: true);

      expect(o2.confirmed, {'a'});
      expect(o2.inFlight, isEmpty);
      expect(o2.covers('a'), isTrue);
      expect(o2.failed, isEmpty);
    });

    test('takes the notice out of the failed list', () {
      final (o1, id1) = _single(ReadOverlay.empty, 'a');
      final o2 = _end(o1, id1, ok: false);
      expect(o2.failed, {'a'});

      final (o3, id2) = _single(o2, 'a');
      expect(o3.failed, isEmpty, reason: 'it is being saved again');
      final o4 = _end(o3, id2, ok: true);

      expect(o4.failed, isEmpty);
      expect(o4.confirmed, {'a'});
    });
  });

  group('failure takes back only what that save changed', () {
    test('a single failure unreads its notice and lists it', () {
      final (o1, id) = _single(ReadOverlay.empty, 'a');
      final o2 = _end(o1, id, ok: false);

      expect(o2.covers('a'), isFalse);
      expect(o2.failed, {'a'});
      expect(o2.bulkFailed, isFalse);
    });

    test('a bulk failure unreads all of its notices and marks it a bulk', () {
      final (o1, id) = _bulk(ReadOverlay.empty, ['a', 'b']);
      final o2 = _end(o1, id, ok: false);

      expect(o2.failed, {'a', 'b'});
      expect(o2.bulkFailed, isTrue);
      expect(o2.covers('a'), isFalse);
    });

    test('a failure leaves other notices that were already saved alone', () {
      final (o1, idA) = _single(ReadOverlay.empty, 'a');
      final o2 = _end(o1, idA, ok: true);
      final (o3, idB) = _single(o2, 'b');
      final o4 = _end(o3, idB, ok: false);

      expect(o4.covers('a'), isTrue);
      expect(o4.failed, {'b'});
    });

    test('a notice the server now shows as read is not listed as failed', () {
      final (o1, id) = _single(ReadOverlay.empty, 'a');
      final o2 = o1.finish(id, success: false, serverRead: (id) => id == 'a');

      expect(o2.failed, isEmpty);
    });

    test('a failed single save is not a bulk failure', () {
      final (o1, idS) = _single(ReadOverlay.empty, 'a');
      final (o2, idB) = _bulk(o1, ['a', 'b']);
      final o3 = _end(o2, idB, ok: true);
      final o4 = _end(o3, idS, ok: false);

      expect(o4.bulkFailed, isFalse);
      expect(o4.failed, isEmpty, reason: 'the bulk save confirmed both');
    });

    test('ending an unknown save changes nothing', () {
      final (o1, _) = _single(ReadOverlay.empty, 'a');

      expect(identical(_end(o1, 999, ok: false), o1), isTrue);
    });
  });

  group('overlapping saves: a single and a bulk that both cover x (D-12)', () {
    // x is covered by the single save S and by the bulk save B. y is covered
    // by B only. The expected result is worked out from one rule, not from the
    // code: x ends read if S or B succeeded, y ends read only if B succeeded,
    // and whatever ended unread is listed as failed.
    for (final singleFirst in <bool>[true, false]) {
      for (final singleEndsFirst in <bool>[true, false]) {
        for (final singleOk in <bool>[true, false]) {
          for (final bulkOk in <bool>[true, false]) {
            final name =
                '${singleFirst ? 'single then bulk' : 'bulk then single'} started, '
                '${singleEndsFirst ? 'single' : 'bulk'} ends first, '
                'single ${singleOk ? 'ok' : 'fails'}, bulk ${bulkOk ? 'ok' : 'fails'}';

            test(name, () {
              ReadOverlay o = ReadOverlay.empty;
              late int single;
              late int bulk;
              if (singleFirst) {
                (o, single) = _single(o, 'x');
                (o, bulk) = _bulk(o, ['x', 'y']);
              } else {
                (o, bulk) = _bulk(o, ['x', 'y']);
                (o, single) = _single(o, 'x');
              }
              expect(o.covers('x') && o.covers('y'), isTrue);

              if (singleEndsFirst) {
                o = _end(o, single, ok: singleOk);
                // x is still covered by the bulk save, so it is not rolled back.
                expect(o.failed, isNot(contains('x')));
                expect(o.covers('x'), isTrue);
                o = _end(o, bulk, ok: bulkOk);
              } else {
                o = _end(o, bulk, ok: bulkOk);
                expect(o.failed, isNot(contains('x')));
                expect(o.covers('x'), isTrue);
                o = _end(o, single, ok: singleOk);
              }

              final xRead = singleOk || bulkOk;
              expect(o.inFlight, isEmpty);
              expect(o.covers('x'), xRead, reason: 'x');
              expect(o.failed.contains('x'), !xRead, reason: 'x failed');
              expect(o.covers('y'), bulkOk, reason: 'y');
              expect(o.failed.contains('y'), !bulkOk, reason: 'y failed');
              expect(o.bulkFailed, !bulkOk);
            });
          }
        }
      }
    }

    test('two singles on different notices do not touch each other', () {
      final (o1, idA) = _single(ReadOverlay.empty, 'a');
      final (o2, idB) = _single(o1, 'b');
      final o3 = _end(o2, idA, ok: false);

      expect(o3.failed, {'a'});
      expect(o3.covers('b'), isTrue);

      final o4 = _end(o3, idB, ok: true);
      expect(o4.confirmed, {'b'});
      expect(o4.failed, {'a'});
    });
  });

  group('a new list from the server', () {
    test('removes failed notices that it now shows as read', () {
      final (o1, id) = _bulk(ReadOverlay.empty, ['a', 'b']);
      final o2 = _end(o1, id, ok: false);

      final o3 = o2.reconcile({'a'});

      expect(o3.failed, {'b'});
      expect(o3.bulkFailed, isTrue);
    });

    test('clears the bulk flag when nothing is left failed', () {
      final (o1, id) = _bulk(ReadOverlay.empty, ['a']);
      final o2 = _end(o1, id, ok: false);

      expect(o2.reconcile({'a'}).bulkFailed, isFalse);
    });

    test('changes nothing when it says nothing new', () {
      final (o1, id) = _single(ReadOverlay.empty, 'a');
      final o2 = _end(o1, id, ok: false);

      expect(identical(o2.reconcile({'zzz'}), o2), isTrue);
    });

    test('never un-reads a confirmed notice (reads only grow)', () {
      final (o1, id) = _single(ReadOverlay.empty, 'a');
      final o2 = _end(o1, id, ok: true);

      // A late answer that still says "unread" is simply not in serverReadIds.
      expect(o2.reconcile(<String>{}).covers('a'), isTrue);
    });
  });

  group('what Retry sends', () {
    test('nothing when nothing failed', () {
      expect(ReadOverlay.empty.retryPlan, isNull);
    });

    test('one save per notice after single failures', () {
      final (o1, idA) = _single(ReadOverlay.empty, 'a');
      final (o2, idB) = _single(o1, 'b');
      final o3 = _end(_end(o2, idA, ok: false), idB, ok: false);

      final plan = o3.retryPlan!;
      expect(plan.bulk, isFalse);
      expect(plan.ids, ['a', 'b']);
    });

    test('one Mark all read after a bulk failure', () {
      final (o1, id) = _bulk(ReadOverlay.empty, ['a', 'b']);
      final o2 = _end(o1, id, ok: false);

      expect(o2.retryPlan!.bulk, isTrue);
    });

    test(
      'a single failure next to a bulk failure also sends one Mark all read',
      () {
        final (o1, idB) = _bulk(ReadOverlay.empty, ['a', 'b']);
        final o2 = _end(o1, idB, ok: false);
        final (o3, idS) = _single(o2, 'a');
        final o4 = _end(o3, idS, ok: false);

        expect(o4.retryPlan!.bulk, isTrue);
        expect(o4.retryPlan!.ids, containsAll(<String>['a', 'b']));
      },
    );

    test('after a retry that partly failed only the rest is left', () {
      final (o1, idA) = _single(ReadOverlay.empty, 'a');
      final (o2, idB) = _single(o1, 'b');
      var o = _end(_end(o2, idA, ok: false), idB, ok: false);

      // Retry: one save per failed notice, started together.
      final (o4, retryA) = _single(o, 'a');
      final (o5, retryB) = _single(o4, 'b');
      expect(o5.failed, isEmpty, reason: 'both are being saved again');
      o = _end(_end(o5, retryA, ok: true), retryB, ok: false);

      expect(o.failed, {'b'});
      expect(o.retryPlan!.ids, ['b']);
    });
  });
}
