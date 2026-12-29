import 'dart:convert';

import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_push_code.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'core_push.freezed.dart';
part 'core_push.g.dart';

@coreModel
@coreFromJson
class CorePush with _$CorePush {
  static const String _corePrefix = 'core';

  /// The Core's push in a notification's [data]; null when it is not one.
  static CorePush? tryParse(Json? data) => switch (data) {
    final Json json && {'code': final String code}
        when code.startsWith(_corePrefix) =>
      _$CorePushFromJson(json),
    _ => null,
  };

  // [key] of the push's `params`, sent as an object or as its JSON text.
  static Object? _inParams(Map<dynamic, dynamic> json, String key) =>
      switch (json['params']) {
        final Map<dynamic, dynamic> params => params[key],
        final String text => _decodedParams(text)[key],
        _ => null,
      };

  static Map<dynamic, dynamic> _decodedParams(String text) {
    try {
      return switch (jsonDecode(text)) {
        final Map<dynamic, dynamic> params => params,
        _ => const {},
      };
    } on FormatException {
      return const {};
    }
  }

  /// Null for a code this version does not know.
  @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
  final CorePushCode? code;

  @JsonKey(name: 'cohort_id', readValue: _inParams)
  final String? coreCohortId;

  @JsonKey(readValue: _inParams)
  final String? profileId;

  @JsonKey(readValue: _inParams)
  final String? inboxItemId;

  const CorePush({
    this.code,
    this.coreCohortId,
    this.profileId,
    this.inboxItemId,
  });
}
