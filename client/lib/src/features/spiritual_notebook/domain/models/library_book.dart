import 'package:equatable/equatable.dart';

class LibraryBook extends Equatable {
  final String id;
  final String title;
  final String? author;
  final String? category;
  final int? pages;
  final String? note;
  final String driveUrl;
  final String? driveFileId;
  final List<String> stages;
  final DateTime? addedAt;
  final int openedCount;
  final int finishedCount;
  final String? notifyText;

  @override
  List<Object?> get props => [
    id,
    title,
    author,
    category,
    pages,
    note,
    driveUrl,
    driveFileId,
    stages,
    addedAt,
    openedCount,
    finishedCount,
    notifyText,
  ];

  const LibraryBook({
    required this.id,
    required this.title,
    required this.driveUrl,
    required this.stages,
    required this.openedCount,
    required this.finishedCount,
    this.author,
    this.category,
    this.pages,
    this.note,
    this.driveFileId,
    this.addedAt,
    this.notifyText,
  });

  factory LibraryBook.fromJson(Map<String, dynamic> json) {
    final rawStages = json['stages'];
    final rawAddedAt = json['added_at']?.toString();

    return LibraryBook(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      author: json['author']?.toString(),
      category: json['category']?.toString(),
      pages: (json['pages'] as num?)?.toInt(),
      note: json['note']?.toString(),
      driveUrl: json['drive_url']?.toString() ?? '',
      driveFileId: json['drive_file_id']?.toString(),
      stages: rawStages is List
          ? rawStages.map((e) => e.toString()).toList()
          : const [],
      addedAt: rawAddedAt != null ? DateTime.tryParse(rawAddedAt) : null,
      openedCount: (json['opened_count'] as num?)?.toInt() ?? 0,
      finishedCount: (json['finished_count'] as num?)?.toInt() ?? 0,
      notifyText: json['notify_text']?.toString(),
    );
  }
}
