import 'package:collection/collection.dart';

/// What `POST /v1/profiles/{id}/sacraments` records.
enum SacramentKind {
  communion(wire: 'communion', recordedMessage: 'تم تسجيل التناول'),
  confession(wire: 'confession', recordedMessage: 'تم تسجيل الاعتراف');

  static SacramentKind? tryParse(String? raw) =>
      values.firstWhereOrNull((kind) => kind.wire == raw);

  final String wire;
  final String recordedMessage;

  const SacramentKind({required this.wire, required this.recordedMessage});
}
