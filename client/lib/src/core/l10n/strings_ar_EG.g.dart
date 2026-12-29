///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import

part of 'strings.g.dart';

// Path: <root>
typedef TranslationsArEg = Translations; // ignore: unused_element

class Translations with BaseTranslations<AppLocale, Translations> {
  /// Returns the current translations of the given [context].
  ///
  /// Usage:
  /// final t = Translations.of(context);
  static Translations of(BuildContext context) =>
      InheritedLocaleData.of<AppLocale, Translations>(context).translations;

  /// You can call this constructor and build your own translation instance of this locale.
  /// Constructing via the enum [AppLocale.build] is preferred.
  Translations({
    Map<String, Node>? overrides,
    PluralResolver? cardinalResolver,
    PluralResolver? ordinalResolver,
    TranslationMetadata<AppLocale, Translations>? meta,
  }) : assert(
         overrides == null,
         'Set "translation_overrides: true" in order to enable this feature.',
       ),
       _meta =
           meta ??
           TranslationMetadata(
             locale: AppLocale.arEg,
             overrides: overrides ?? {},
             cardinalResolver: cardinalResolver,
             ordinalResolver: ordinalResolver,
             types: {
               'wholeNumber': ValueFormatter(() => NumberFormat('#', 'ar_EG')),
             },
           );

  /// Metadata for the translations of <ar-EG>.
  final TranslationMetadata<AppLocale, Translations> _meta;
  @override
  TranslationMetadata<AppLocale, Translations> get $meta => _meta;

  late final Translations _root = this; // ignore: unused_field

  Translations $copyWith({
    TranslationMetadata<AppLocale, Translations>? meta,
  }) => Translations(meta: meta ?? this.$meta);

  // Translations
  late final Translations$localAuth$ar_EG localAuth =
      Translations$localAuth$ar_EG._(_root);
}

// Path: localAuth
class Translations$localAuth$ar_EG {
  Translations$localAuth$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations
  late final Translations$localAuth$lockScreen$ar_EG lockScreen =
      Translations$localAuth$lockScreen$ar_EG._(_root);
  late final Translations$localAuth$biometricPrompt$ar_EG biometricPrompt =
      Translations$localAuth$biometricPrompt$ar_EG._(_root);
  late final Translations$localAuth$signOutConfirmation$ar_EG
  signOutConfirmation = Translations$localAuth$signOutConfirmation$ar_EG._(
    _root,
  );
}

// Path: localAuth.lockScreen
class Translations$localAuth$lockScreen$ar_EG {
  Translations$localAuth$lockScreen$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تسجيل الخروج'
  String get signOut => 'تسجيل الخروج';

  /// ar-EG: 'كلمة السر'
  String get passwordLabel => 'كلمة السر';

  /// ar-EG: 'برجاء ادخال كلمة السر'
  String get passwordRequired => 'برجاء ادخال كلمة السر';

  /// ar-EG: 'تسجيل الدخول'
  String get submit => 'تسجيل الدخول';

  /// ar-EG: 'إعادة المحاولة عن طريق البصمة'
  String get retryWithBiometrics => 'إعادة المحاولة عن طريق البصمة';

  /// ar-EG: 'كلمة سر خاطئة!'
  String get wrongPasswordTitle => 'كلمة سر خاطئة!';

  /// ar-EG: 'تعذر التحقق، حاول مرة أخرى'
  String get verificationFailed => 'تعذر التحقق، حاول مرة أخرى';
}

// Path: localAuth.biometricPrompt
class Translations$localAuth$biometricPrompt$ar_EG {
  Translations$localAuth$biometricPrompt$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'برجاء التحقق للمتابعة'
  String get reason => 'برجاء التحقق للمتابعة';
}

// Path: localAuth.signOutConfirmation
class Translations$localAuth$signOutConfirmation$ar_EG {
  Translations$localAuth$signOutConfirmation$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تسجيل الخروج؟'
  String get title => 'تسجيل الخروج؟';

  /// ar-EG: 'سيتم حذف جميع بيانات البرنامج المحفوظة على هذا الجهاز. يمكنك بعد ذلك إعادة تعيين كلمة المرور من شاشة تسجيل الدخول.'
  String get explanation =>
      'سيتم حذف جميع بيانات البرنامج المحفوظة على هذا الجهاز. يمكنك بعد ذلك إعادة تعيين كلمة المرور من شاشة تسجيل الدخول.';

  /// ar-EG: 'تسجيل الخروج'
  String get confirmLabel => 'تسجيل الخروج';
}
