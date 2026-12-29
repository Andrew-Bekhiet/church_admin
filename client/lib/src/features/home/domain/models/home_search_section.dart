import 'package:church_admin/src/features/advanced_search/application/advanced_queries_metadata.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/viewable_with_id_and_image.dart';
import 'package:equatable/equatable.dart';

class HomeSearchSection extends Equatable {
  final String label;
  final List<ViewableWithIDAndImage> items;

  @override
  List<Object?> get props => [label, items];

  const HomeSearchSection({required this.label, required this.items});

  factory HomeSearchSection.ofType(
    Type type,
    List<ViewableWithIDAndImage> items,
  ) {
    return HomeSearchSection(
      label:
          AdvancedQueriesMetadata().allQueryablesByType[type]?.label ?? '$type',
      items: items,
    );
  }
}
