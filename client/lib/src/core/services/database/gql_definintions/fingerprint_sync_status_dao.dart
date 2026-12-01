class FingerprintSyncStatusDAO {
  const FingerprintSyncStatusDAO();

  Stream<DateTime?> streamLastSyncedAtOrNullIfNeverSynced() => Stream.error(
    UnsupportedError('The Ash backend does not serve the fingerprint sync yet'),
  );
}
