import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/own_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_json.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'own_answers_page.freezed.dart';
part 'own_answers_page.g.dart';

@coreModel
@coreFromJson
class OwnAnswersPage with _$OwnAnswersPage {
  /// Newest day first.
  @JsonKey(readValue: CoreJson.objects, defaultValue: <OwnAnswer>[])
  final List<OwnAnswer> items;

  final String? nextCursor;

  const OwnAnswersPage({required this.items, this.nextCursor});

  factory OwnAnswersPage.fromJson(Json json) => _$OwnAnswersPageFromJson(json);
}
