import 'package:church_admin/src/core/utils/arabic_spelling.dart';
import 'package:church_admin/src/features/maps/domain/models/plus_code.dart';

enum LocationLinkInputKind {
  url,
  plusCode,
  shortPlusCode,
  shortLink,
  geo,
  other;

  static final RegExp _wordSeparators = RegExp(
    '[\\s,${ArabicSpelling.comma}]+',
  );

  static LocationLinkInputKind of(String input) =>
      switch (Uri.tryParse(input.trim())) {
        Uri(scheme: 'geo') => geo,
        Uri(host: 'maps.app.goo.gl') ||
        Uri(host: 'goo.gl', pathSegments: ['maps', ...]) ||
        Uri(
          host: 'maps.apple',
          pathSegments: ['p', String(isNotEmpty: true)],
        ) => shortLink,
        Uri(scheme: 'http' || 'https') => url,
        _ => _plusCodeKindIn(input),
      };

  static LocationLinkInputKind _plusCodeKindIn(String input) => switch (input
      .split(_wordSeparators)
      .map(PlusCode.tryParse)
      .nonNulls
      .firstOrNull) {
    FullPlusCode() => plusCode,
    ShortPlusCode() => shortPlusCode,
    null => other,
  };
}
