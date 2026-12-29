import 'package:equatable/equatable.dart';

class ObjectImageInfo with Equatable {
  static String photoCacheKeyOf(String cacheKey, DateTime? updatedTime) =>
      '$cacheKey@${updatedTime?.toIso8601String()}';

  final String table;
  final String id;
  final DateTime? lastUpdatedTime;

  String get cacheKey => '$table/$id';

  String get photoCacheKey => photoCacheKeyOf(cacheKey, lastUpdatedTime);

  @override
  List<Object?> get props => [cacheKey, lastUpdatedTime];

  const ObjectImageInfo(this.table, this.id, {this.lastUpdatedTime});
}
