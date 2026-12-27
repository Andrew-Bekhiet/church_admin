import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/servant_message_error.dart';

/// One message a servant writes to a person: an encouragement or the reason
/// he rejects an edit request.
class ServantMessageFormController extends AdvancedFormController {
  /// An encouragement's text.
  static const int encouragementMaxLength = 200;

  /// A rejection's reason.
  static const int rejectionReasonMaxLength = 300;

  final int maxLength;

  late final AdvancedTextFieldController<ServantMessageError> text =
      AdvancedTextFieldController(
        validator: notLongerThan(maxLength, ServantMessageError.tooLong),
      );

  /// The message without surrounding spaces; null when empty.
  String? get trimmedText {
    final trimmed = text.fieldValue.trim();

    return trimmed.isEmpty ? null : trimmed;
  }

  ServantMessageFormController({required this.maxLength})
    : super(debugName: 'servant message') {
    registerFields([text]);
  }
}
