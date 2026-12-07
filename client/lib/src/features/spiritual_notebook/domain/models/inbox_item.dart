import 'package:equatable/equatable.dart';

class InboxItem extends Equatable {
  final String id;
  final String kind;
  final String title;
  final String body;
  final Map<String, dynamic> data;
  final DateTime? createdAt;
  final DateTime? readAt;

  bool get isRead => readAt != null;

  @override
  List<Object?> get props => [id, kind, title, body, data, createdAt, readAt];

  const InboxItem({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.data,
    this.createdAt,
    this.readAt,
  });

  factory InboxItem.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    final rawCreatedAt = json['created_at']?.toString();
    final rawReadAt = json['read_at']?.toString();

    return InboxItem(
      id: json['id']?.toString() ?? '',
      kind: json['kind']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
      data: rawData is Map<String, dynamic> ? rawData : const {},
      createdAt: rawCreatedAt != null ? DateTime.tryParse(rawCreatedAt) : null,
      readAt: rawReadAt != null ? DateTime.tryParse(rawReadAt) : null,
    );
  }
}
