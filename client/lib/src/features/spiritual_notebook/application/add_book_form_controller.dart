import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/utils/typed_whole_number.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/add_book_error.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/add_book_sheet_result.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/library_stage.dart';

/// The «ضيف كتاب» form: the fields and the Core's rules for them.
class AddBookFormController extends AdvancedFormController {
  static const int titleMaxLength = 200;
  static const int authorMaxLength = 200;
  static const int categoryMaxLength = 100;
  static const int noteMaxLength = 500;
  static const int notifyTextMaxLength = 200;
  static const int _maxPages = 10000;
  static const Set<String> _driveHosts = {
    'drive.google.com',
    'docs.google.com',
  };

  late final AdvancedTextFieldController<AddBookError> driveUrl =
      AdvancedTextFieldController(validator: _validateDriveUrl);
  final title = AdvancedTextFieldController<AddBookError>(
    validator: filled(AddBookError.titleMissing),
  );
  final author = AdvancedTextFieldController<AddBookError>();
  final category = AdvancedTextFieldController<AddBookError>();
  late final AdvancedTextFieldController<AddBookError> pages =
      AdvancedTextFieldController(validator: _validatePages);
  final note = AdvancedTextFieldController<AddBookError>();
  final notify = AdvancedBooleanFieldController<AddBookError>(
    initialValue: true,
  );
  final notifyText = AdvancedTextFieldController<AddBookError>();
  final stages = AdvancedMultiSelectFieldController<LibraryStage, AddBookError>(
    initialValue: const {},
    options: LibraryStage.values,
  );

  AddBookFormController() : super(debugName: 'add library book') {
    registerFields([
      driveUrl,
      title,
      author,
      category,
      pages,
      note,
      notify,
      notifyText,
      stages,
    ]);
  }

  /// The book as filled in, or null when a field is wrong.
  Future<AddBookSheetResult?> validatedBook() async {
    if (!await validate()) return null;

    return AddBookSheetResult(
      title: title.fieldValue.trim(),
      driveUrl: driveUrl.fieldValue.trim(),
      author: _textOrNull(author),
      category: _textOrNull(category),
      pages: _pageCountOf(pages.fieldValue),
      note: _textOrNull(note),
      notify: notify.fieldValue,
      stages: stages.fieldValue,
      notifyText: notify.fieldValue ? _textOrNull(notifyText) : null,
    );
  }

  // A Google Drive file over https; the Core checks the exact shape.
  AddBookError? _validateDriveUrl(String value) {
    final uri = Uri.tryParse(value.trim());
    if (uri == null ||
        !uri.isScheme('https') ||
        !_driveHosts.contains(uri.host)) {
      return AddBookError.driveUrlInvalid;
    }

    return null;
  }

  AddBookError? _validatePages(String value) {
    if (value.trim().isEmpty) return null;
    final count = _pageCountOf(value);
    if (count == null || count < 1 || count > _maxPages) {
      return AddBookError.pagesInvalid;
    }

    return null;
  }

  // [value] as a count, typed in Latin digits or, on a phone set to
  // Arabic, in Arabic-Indic or Persian ones.
  int? _pageCountOf(String value) => value.asTypedWholeNumber;

  String? _textOrNull(AdvancedTextFieldController<AddBookError> field) {
    final trimmed = field.fieldValue.trim();

    return trimmed.isEmpty ? null : trimmed;
  }
}
