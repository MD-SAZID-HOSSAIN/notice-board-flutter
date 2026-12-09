/// How a save was asked for.
enum SaveKind {
  /// One notice, because the user opened it (or Retry for one that failed).
  single,

  /// Every unread notice at once (Mark all read).
  bulk,
}

/// A save that has been started and has not ended yet.
class SaveOp {
  const SaveOp(this.kind, this.ids);

  final SaveKind kind;

  /// The notices this save covers. A single covers one. A bulk covers every
  /// notice the app had not yet seen confirmed when it started.
  final Set<String> ids;
}

/// What Retry should send for the notices that failed to save.
class RetryPlan {
  const RetryPlan({required this.bulk, required this.ids});

  /// True: one Mark all read. False: one save per id in [ids].
  final bool bulk;

  final List<String> ids;
}

/// The read state this app has added on top of the list the server sent.
///
/// A notice is read if the server says so (the caller checks that) or
/// [covers] says so: the server confirmed a save of it, or a save of it is
/// running right now. Starting a save therefore marks the notice read at once,
/// and ending a failed save takes back only the notices that nothing else
/// still covers. Reads only ever grow, so a stale answer from the server
/// cannot un-read anything.
///
/// This class has no Flutter and no I/O. Every method returns a new value.
class ReadOverlay {
  const ReadOverlay({
    this.confirmed = const <String>{},
    this.inFlight = const <int, SaveOp>{},
    this.failed = const <String>{},
    this.bulkFailed = false,
    this.nextOpId = 1,
  });

  static const ReadOverlay empty = ReadOverlay();

  /// Notices the server confirmed read through a save of ours.
  final Set<String> confirmed;

  /// Saves running now, by number.
  final Map<int, SaveOp> inFlight;

  /// Notices that ended up unread because a save failed and nothing else covers
  /// them. Retry works on these. Insertion order is kept.
  final Set<String> failed;

  /// True while a failed bulk save's notices are still in [failed].
  final bool bulkFailed;

  final int nextOpId;

  /// True if a save of [id] has been confirmed or is running.
  bool covers(String id) =>
      confirmed.contains(id) ||
      inFlight.values.any((op) => op.ids.contains(id));

  /// True while a Mark all read is running.
  bool get bulkInFlight =>
      inFlight.values.any((op) => op.kind == SaveKind.bulk);

  bool _singleInFlight(String id) => inFlight.values.any(
    (op) => op.kind == SaveKind.single && op.ids.contains(id),
  );

  /// Starts a single save of [id], or returns null when none is needed.
  ///
  /// None is needed when the server already says it is read, a save of it was
  /// confirmed, or another single save of it is running (the double-tap guard).
  /// A bulk save covering it does not stop this: if the bulk fails, this save
  /// may still succeed (D-12).
  ({ReadOverlay state, int opId})? startSingle(
    String id, {
    required bool serverRead,
  }) {
    if (serverRead || confirmed.contains(id) || _singleInFlight(id)) {
      return null;
    }
    return _start(SaveKind.single, <String>{id});
  }

  /// Starts a Mark all read, or returns null when there is nothing to do or one
  /// is already running (the duplicate guard).
  ///
  /// [allIds] are the notices on screen and [serverReadIds] the ones the server
  /// already shows as read. The save covers the rest, including notices whose
  /// own single save is still running.
  ({ReadOverlay state, int opId})? startBulk({
    required Iterable<String> allIds,
    required Set<String> serverReadIds,
  }) {
    if (bulkInFlight) return null;
    final ids = <String>{
      for (final id in allIds)
        if (!serverReadIds.contains(id) && !confirmed.contains(id)) id,
    };
    if (ids.isEmpty) return null;
    return _start(SaveKind.bulk, ids);
  }

  ({ReadOverlay state, int opId}) _start(SaveKind kind, Set<String> ids) {
    final remaining = <String>{
      for (final id in failed)
        if (!ids.contains(id)) id,
    };
    return (
      state: ReadOverlay(
        confirmed: confirmed,
        inFlight: <int, SaveOp>{...inFlight, nextOpId: SaveOp(kind, ids)},
        failed: remaining,
        bulkFailed: remaining.isNotEmpty && bulkFailed,
        nextOpId: nextOpId + 1,
      ),
      opId: nextOpId,
    );
  }

  /// Ends the save [opId].
  ///
  /// Success makes its notices confirmed. Failure puts into [failed] only the
  /// notices of that save that nothing else covers and the server does not show
  /// as read. [serverRead] answers for the notices on screen now.
  ReadOverlay finish(
    int opId, {
    required bool success,
    required bool Function(String id) serverRead,
  }) {
    final op = inFlight[opId];
    if (op == null) return this;

    final others = <int, SaveOp>{...inFlight}..remove(opId);

    if (success) {
      final nowFailed = <String>{
        for (final id in failed)
          if (!op.ids.contains(id)) id,
      };
      return ReadOverlay(
        confirmed: <String>{...confirmed, ...op.ids},
        inFlight: others,
        failed: nowFailed,
        bulkFailed: nowFailed.isNotEmpty && bulkFailed,
        nextOpId: nextOpId,
      );
    }

    final after = ReadOverlay(
      confirmed: confirmed,
      inFlight: others,
      failed: failed,
      bulkFailed: bulkFailed,
      nextOpId: nextOpId,
    );
    final rolledBack = <String>[
      for (final id in op.ids)
        if (!after.covers(id) && !serverRead(id)) id,
    ];
    return ReadOverlay(
      confirmed: confirmed,
      inFlight: others,
      failed: <String>{...failed, ...rolledBack},
      bulkFailed:
          bulkFailed || (op.kind == SaveKind.bulk && rolledBack.isNotEmpty),
      nextOpId: nextOpId,
    );
  }

  /// A new list arrived: a failed notice the server now shows as read is not
  /// failed any more.
  ReadOverlay reconcile(Set<String> serverReadIds) {
    final remaining = <String>{
      for (final id in failed)
        if (!serverReadIds.contains(id)) id,
    };
    if (remaining.length == failed.length) return this;
    return ReadOverlay(
      confirmed: confirmed,
      inFlight: inFlight,
      failed: remaining,
      bulkFailed: remaining.isNotEmpty && bulkFailed,
      nextOpId: nextOpId,
    );
  }

  /// What Retry sends, or null when nothing failed.
  ///
  /// After a failed bulk save it is one Mark all read. Otherwise it is one save
  /// per failed notice: a Mark all read there would also mark notices the user
  /// never opened.
  RetryPlan? get retryPlan {
    if (failed.isEmpty) return null;
    return RetryPlan(bulk: bulkFailed, ids: failed.toList());
  }
}
