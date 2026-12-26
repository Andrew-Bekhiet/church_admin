import 'package:church_admin/church_admin.dart';
import 'package:church_admin_annotations/church_admin_annotations.dart';

part 'advanced_queries_metadata.g.dart';

@GenerateQueryablesRegistery()
final class AdvancedQueriesMetadata extends _$AdvancedQueriesMetadata {
  static final _instance = AdvancedQueriesMetadata._();

  @override
  List<QueryableType<Object>> get allQueryables => {
    person,
    service,
    $class,
    group,
    family,
    store,
    street,
    area,
    user,
    meeting,
    ...super.allQueryables,
  }.toList();

  factory AdvancedQueriesMetadata() => _instance;

  AdvancedQueriesMetadata._();
}
