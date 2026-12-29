import 'package:church_admin/src/core/services/functions_service.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/object_image_info.dart';

class FunctionsObjectImageInfo extends ObjectImageInfo {
  final String _table;
  final String _id;

  @override
  final DateTime? lastUpdatedTime;

  @override
  String get cacheKey => '$_table/$_id';

  @override
  List<Object?> get props => [cacheKey, lastUpdatedTime];

  const FunctionsObjectImageInfo(
    this._table,
    this._id, {
    this.lastUpdatedTime,
  });

  @override
  Future<String> getDownloadUrl() =>
      FunctionsService.I.getDownloadUrl(_table, _id);

  @override
  Future<String> getUploadUrl({String? contentType}) =>
      FunctionsService.I.getUploadUrl(
        _table,
        _id,
        contentType: contentType,
      );

  @override
  Future<void> delete() => FunctionsService.I.deletePhoto(_table, _id);
}
