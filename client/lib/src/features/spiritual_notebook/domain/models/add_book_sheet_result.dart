import 'package:church_admin/src/features/spiritual_notebook/domain/models/library_stage.dart';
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

  /// The stages that see it; empty for the whole church.
  final Set<LibraryStage> stages;

  /// What the push says; null for the Core's own wording.
  final String? notifyText;

  @override
  List<Object?> get props => [
    title,
    driveUrl,
    author,
    category,
    pages,
    note,
    notify,
    stages,
    notifyText,
  ];

  const AddBookSheetResult({
    required this.title,
    required this.driveUrl,
    required this.notify,
    this.stages = const {},
    this.author,
    this.category,
    this.pages,
    this.note,
    this.notifyText,
  });
}
