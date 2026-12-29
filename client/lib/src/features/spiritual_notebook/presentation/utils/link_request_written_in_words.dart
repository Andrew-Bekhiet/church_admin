import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/left_to_right_text.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/edit_request_field.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request_written.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/edit_request_field_in_words.dart';

extension LinkRequestWrittenInWords on LinkRequestWritten {
  /// What was written, in words, for the servant deciding the request.
  String summaryIn(Translations texts) => [
    if (EditRequestField.gender.valueIn(texts, gender) case final genderLabel?)
      genderLabel,
    if (EditRequestField.studyYear.valueIn(texts, studyYear) case final year?)
      year,
    if (phone case final phone?)
      texts.notebookRequests.written.phone(
        number: phone.leftToRightWithArabicDigits,
      ),
    if (fatherPhone case final phone?)
      texts.notebookRequests.written.fatherPhone(
        number: phone.leftToRightWithArabicDigits,
      ),
    if (motherPhone case final phone?)
      texts.notebookRequests.written.motherPhone(
        number: phone.leftToRightWithArabicDigits,
      ),
  ].join(texts.notebook.listSeparator);
}
