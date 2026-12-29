/// What `POST /v1/profiles/{id}/sacraments` records.
enum SacramentKind {
  communion(wire: 'communion'),
  confession(wire: 'confession');

  final String wire;

  const SacramentKind({required this.wire});
}
