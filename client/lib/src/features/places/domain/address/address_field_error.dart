import 'package:church_admin/src/core/l10n/strings.g.dart';

enum AddressFieldError {
  streetRequired,
  areaRequired,
  streetNotInArea,
  streetAreaLookupFailed,
  invalidNumber,
  nonEnglishDigits;

  static String messageOf(AddressFieldError error) => error.message;

  String get message => t.places.fieldError(error: this);
}
