import 'package:church_admin/src/core/utils/searchable_text.dart';
import 'package:church_admin/src/core/utils/typed_whole_number.dart';

extension ArabicSearchText on String {
  static final RegExp _vowelMarks = RegExp(r'[\u064B-\u065F\u0670]');
  static final RegExp _spacedColon = RegExp(r'\s*:\s*');
  static final RegExp _arabicIndicOrPersianDigit = RegExp(
    r'[\u0660-\u0669\u06F0-\u06F9]',
  );

  String get normalizedForSearch => withPlainAlef
      .replaceAll(_vowelMarks, '')
      .replaceAll(_spacedColon, ':')
      .replaceAllMapped(
        _arabicIndicOrPersianDigit,
        (match) => '${match[0]?.asTypedWholeNumber}',
      );
}
