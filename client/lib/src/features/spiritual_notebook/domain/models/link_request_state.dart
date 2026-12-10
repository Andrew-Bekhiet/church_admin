import 'package:json_annotation/json_annotation.dart';

/// Where a link request stands.
@JsonEnum(valueField: 'wireName')
enum LinkRequestState {
  /// Already linked: the servant confirms or rejects it.
  provisional('provisional', 'مربوط مؤقتاً'),

  /// Waits for the servant before it links.
  pending('pending', 'بانتظار الموافقة'),
  approved('approved', 'اتقبل'),
  rejected('rejected', 'اترفض');

  final String wireName;
  final String label;

  const LinkRequestState(this.wireName, this.label);
}
