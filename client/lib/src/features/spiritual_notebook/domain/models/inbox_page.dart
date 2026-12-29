import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/inbox_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_json.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'inbox_page.freezed.dart';
part 'inbox_page.g.dart';

@coreModel
@coreFromJson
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
