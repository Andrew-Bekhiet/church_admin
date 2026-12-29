import 'package:church_admin/src/core/services/app_typography.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

abstract final class FontLicenses {
  static const List<(String, String)> _licenseAssetByFontFamily = [
    (AppTypography.cairo, 'assets/fonts/OFL-Cairo.txt'),
    (AppTypography.elMessiri, 'assets/fonts/OFL-ElMessiri.txt'),
    (AppTypography.amiri, 'assets/fonts/OFL-Amiri.txt'),
  ];

  static void register() {
    for (final (fontFamily, licenseAsset) in _licenseAssetByFontFamily) {
      LicenseRegistry.addLicense(
        () async* {
          yield LicenseEntryWithLineBreaks(
            [fontFamily],
            await rootBundle.loadString(licenseAsset),
          );
        },
      );
    }
  }
}
