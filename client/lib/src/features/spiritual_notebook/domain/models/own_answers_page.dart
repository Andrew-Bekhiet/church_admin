import 'package:church_admin/church_admin.dart';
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
