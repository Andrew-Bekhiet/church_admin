import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class InboxPage extends Equatable {
  final List<InboxItem> items;
  final String? nextCursor;
  final int unreadCount;

  @override
  List<Object?> get props => [items, nextCursor, unreadCount];

  const InboxPage({
    required this.items,
    required this.unreadCount,
    this.nextCursor,
  });

  factory InboxPage.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];

    return InboxPage(
      items: rawItems is List
          ? rawItems
                .whereType<Map<String, dynamic>>()
                .map(InboxItem.fromJson)
                .toList()
          : const [],
      nextCursor: json['next_cursor']?.toString(),
      unreadCount: (json['unread_count'] as num?)?.toInt() ?? 0,
    );
  }
}
