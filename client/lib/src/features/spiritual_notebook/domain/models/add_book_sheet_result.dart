import 'package:equatable/equatable.dart';

/// A book the priest filled in to add to the library.
class AddBookSheetResult extends Equatable {
  final String title;
  final String driveUrl;
  final String? author;
  final String? category;
  final int? pages;
  final String? note;
  final bool notify;

  @override
  List<Object?> get props => [
    title,
    driveUrl,
    author,
    category,
    pages,
    note,
    notify,
  ];

  const AddBookSheetResult({
    required this.title,
    required this.driveUrl,
    required this.notify,
    this.author,
    this.category,
    this.pages,
    this.note,
  });
}
