import 'dart:convert';

import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';

class CorePush extends Equatable {
  static const String _corePrefix = 'core';

  static CorePush? tryParse(Map<String, dynamic>? data) {
    final rawCode = data?['code']?.toString();
    if (rawCode == null || !rawCode.startsWith(_corePrefix)) return null;

    final params = _decodeParams(data?['params']);

    return CorePush(
      code: CorePushCode.values.firstWhereOrNull((c) => c.wire == rawCode),
      coreCohortId: params['cohort_id']?.toString(),
      profileId: params['profile_id']?.toString(),
      inboxItemId: params['inbox_item_id']?.toString(),
    );
  }

  static Map<String, dynamic> _decodeParams(Object? raw) {
    if (raw is Map<String, dynamic>) return raw;
    if (raw is! String || raw.isEmpty) return const {};

    try {
      final decoded = jsonDecode(raw);

      return decoded is Map<String, dynamic> ? decoded : const {};
    } on FormatException {
      return const {};
    }
  }

  final CorePushCode? code;
  final String? coreCohortId;
  final String? profileId;
  final String? inboxItemId;

  HomeTab get tab => (code ?? CorePushCode.notification).tab;

  @override
  List<Object?> get props => [code, coreCohortId, profileId, inboxItemId];

  const CorePush({
    this.code,
    this.coreCohortId,
    this.profileId,
    this.inboxItemId,
  });
}
