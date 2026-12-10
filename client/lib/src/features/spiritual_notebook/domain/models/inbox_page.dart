import 'package:church_admin/church_admin.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'inbox_page.freezed.dart';
part 'inbox_page.g.dart';

@Freezed(copyWith: false)
@JsonSerializable(createToJson: false, fieldRename: FieldRename.snake)
class InboxPage with _$InboxPage {
  @JsonKey(readValue: CoreJson.objects, defaultValue: <InboxItem>[])
  final List<InboxItem> items;

  final String? nextCursor;

  @JsonKey(defaultValue: 0)
  final int unreadCount;

  const InboxPage({
    required this.items,
    required this.unreadCount,
    this.nextCursor,
  });

  factory InboxPage.fromJson(Json json) => _$InboxPageFromJson(json);
}
