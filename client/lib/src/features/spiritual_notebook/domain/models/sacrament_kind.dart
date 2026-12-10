/// What `POST /v1/profiles/{id}/sacraments` records.
enum SacramentKind {
  communion(wire: 'communion', recordedMessage: 'تم تسجيل التناول'),
  confession(wire: 'confession', recordedMessage: 'تم تسجيل الاعتراف');

  final String wire;
  final String recordedMessage;

  const SacramentKind({required this.wire, required this.recordedMessage});
}
