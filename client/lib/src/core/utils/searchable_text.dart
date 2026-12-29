import 'package:church_admin/src/core/utils/arabic_spelling.dart';

extension SearchableText on String {
  String get withPlainAlef => trim().toLowerCase().replaceAll(
    ArabicSpelling.alefVariants,
    ArabicSpelling.plainAlef,
  );
}
