import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../fakes/fake_ash_backend.dart';
import '../../../../../fakes/fake_ash_tables_link.dart';

class SyncStatusRow implements ToJson {
  final DateTime lastSyncedAt;

  const SyncStatusRow(this.lastSyncedAt);

  @override
  Json toJson() => {'lastSyncedAt': lastSyncedAt.toUtc().toIso8601String()};
}

void main() {
  final lastSyncedAt = DateTime(2026, 11, 13, 9, 30);

  FakeAshTable syncStatusTable(Iterable<SyncStatusRow> rows) => FakeAshTable(
    typename: 'FingerprintSyncStatus',
    listRoot: 'fingerprintSyncStatuses',
    rows: rows,
    projectsSelections: true,
  );

  List<DateTime?> emittedOver(FakeAshTable table, {void Function()? then}) =>
      fakeAsync((async) {
        final backend = FakeAshBackend([table]);
        final emitted = <DateTime?>[];
        final subscription = backend.db.fingerprintSyncStatus
            .streamLastSyncedAtOrNullIfNeverSynced()
            .listen(emitted.add);
        async.elapse(FakeAshBackend.settleTime);

        if (then != null) {
          then();
          backend.announce();
          async.elapse(FakeAshBackend.settleTime);
        }

        unawaited(subscription.cancel());
        backend.dispose();

        return emitted;
      });

  test('the last sync time arrives as the server holds it', () {
    expect(
      emittedOver(syncStatusTable([SyncStatusRow(lastSyncedAt)])).last,
      lastSyncedAt,
    );
  });

  test('a server that was never synced answers no sync time', () {
    expect(emittedOver(syncStatusTable(const [])).last, isNull);
  });

  test('the first sync time follows the change feed', () {
    final table = syncStatusTable(const []);

    expect(
      emittedOver(
        table,
        then: () => table.add(SyncStatusRow(lastSyncedAt)),
      ).last,
      lastSyncedAt,
    );
  });
}
