import 'package:church_admin/church_admin.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'person_answers_page.freezed.dart';
part 'person_answers_page.g.dart';

@coreModel
@coreFromJson
class PersonAnswersPage with _$PersonAnswersPage {
  /// Newest day first.
  @JsonKey(readValue: CoreJson.objects, defaultValue: <FollowedAnswer>[])
  final List<FollowedAnswer> items;

  final String? nextCursor;

  const PersonAnswersPage({required this.items, this.nextCursor});

  factory PersonAnswersPage.fromJson(Json json) =>
      _$PersonAnswersPageFromJson(json);
}
