import 'package:material_ui/material_ui.dart';

class AddBookSheetResult {
  final String title;
  final String driveUrl;
  final String? author;
  final String? category;
  final int? pages;
  final String? note;
  final bool notify;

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
