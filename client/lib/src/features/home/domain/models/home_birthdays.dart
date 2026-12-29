import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/advanced_query.dart';
import 'package:equatable/equatable.dart';

class HomeBirthdays extends Equatable {
  static const int _previewedNamesCount = 3;

  final List<String> names;
  final AdvancedQuery? query;

  bool get isEmpty => names.isEmpty;

  String get preview {
    final shown = names.take(_previewedNamesCount).join(t.home.listSeparator);

    return names.length > _previewedNamesCount
        ? '$shown${t.home.listSeparator}...'
        : shown;
  }

  @override
  List<Object?> get props => [names, query];

  const HomeBirthdays({required this.names, this.query});
}
