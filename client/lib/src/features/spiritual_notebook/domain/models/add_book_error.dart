import 'package:church_admin/src/core/l10n/strings.g.dart';

/// Why a book the priest filled in cannot be added yet.
enum AddBookError {
  titleMissing,
  driveUrlInvalid,
  pagesInvalid;

  static String messageOf(AddBookError error) => error.message;

  String get message => t.notebookLibrary.form.error(error: this);
}
