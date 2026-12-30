/// Generated file. Do not edit.
///
/// Source: lib/src
/// To regenerate, run: `dart run slang`

// coverage:ignore-file
// ignore_for_file: type=lint, unused_import

import 'package:church_admin/src/features/attendance/application/attendance_presence_filter.dart';
import 'package:church_admin/src/features/attendance/application/attendance_undoable_change.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_roster_audience_view.dart';
import 'package:church_admin/src/features/attendance/domain/models/whole_scope.dart';
import 'package:church_admin/src/features/attendance_export/domain/models/attendance_export_failure.dart';
import 'package:church_admin/src/features/contacts/presentation/widgets/phone_number_menu_action.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/attendance_granularity.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/person_analysis_section.dart';
import 'package:church_admin/src/features/data_checks/domain/models/data_check_group.dart';
import 'package:church_admin/src/features/data_checks/domain/models/data_check_override.dart';
import 'package:church_admin/src/features/data_checks/domain/models/data_check_rule.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/entity_kit/domain/object_edit/object_edit_error.dart';
import 'package:church_admin/src/features/families/domain/models/martial_status.dart';
import 'package:church_admin/src/features/fingerprint_attendance/domain/models/fingerprint_employee_code_error.dart';
import 'package:church_admin/src/features/home/domain/models/home_daily_data_type.dart';
import 'package:church_admin/src/features/home/domain/models/home_tab.dart';
import 'package:church_admin/src/features/maps/domain/models/geomap_options.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_edit_error.dart';
import 'package:church_admin/src/features/people/domain/models/work_status.dart';
import 'package:church_admin/src/features/people/domain/person_edit/person_edit_error.dart';
import 'package:church_admin/src/features/places/domain/address/address_field_error.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/add_book_error.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/add_rule_item_choice.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_medal.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/edit_request_field.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/follower_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_audience.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_draft_problem.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_mode.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_status.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/leaderboard_period.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/library_stage.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request_tier.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_category.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_grade.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/notification_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/own_answers_filter.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/phone_match.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/program_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_section.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/sacrament_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/servant_class_tab.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/servant_cohort_filter.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/servant_message_error.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_shape.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_thirst_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/verses_way.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/weekday_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission_section.dart';
import 'package:church_admin/src/features/user_management/domain/models/home_mode.dart';
import 'package:church_admin/src/features/user_management/domain/user_account_status.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:slang/generated.dart';
import 'package:slang_flutter/slang_flutter.dart';
export 'package:slang_flutter/slang_flutter.dart';

part 'strings_ar_EG.g.dart';

/// Supported locales.
///
/// Usage:
/// - LocaleSettings.setLocale(AppLocale.arEg) // set locale
/// - Locale locale = AppLocale.arEg.flutterLocale // get flutter locale from enum
/// - if (LocaleSettings.currentLocale == AppLocale.arEg) // locale check
enum AppLocale with BaseAppLocale<AppLocale, Translations> {
  arEg(languageCode: 'ar', countryCode: 'EG');

  const AppLocale({
    required this.languageCode,
    this.scriptCode, // ignore: unused_element, unused_element_parameter
    this.countryCode, // ignore: unused_element, unused_element_parameter
  });

  @override
  final String languageCode;
  @override
  final String? scriptCode;
  @override
  final String? countryCode;

  @override
  Future<Translations> build({
    Map<String, Node>? overrides,
    PluralResolver? cardinalResolver,
    PluralResolver? ordinalResolver,
  }) async {
    return buildSync(
      overrides: overrides,
      cardinalResolver: cardinalResolver,
      ordinalResolver: ordinalResolver,
    );
  }

  @override
  Translations buildSync({
    Map<String, Node>? overrides,
    PluralResolver? cardinalResolver,
    PluralResolver? ordinalResolver,
  }) {
    switch (this) {
      case AppLocale.arEg:
        return TranslationsArEg(
          overrides: overrides,
          cardinalResolver: cardinalResolver,
          ordinalResolver: ordinalResolver,
        );
    }
  }

  /// Gets current instance managed by [LocaleSettings].
  Translations get translations =>
      LocaleSettings.instance.getTranslations(this);
}

/// Method A: Simple
///
/// No rebuild after locale change.
/// Translation happens during initialization of the widget (call of t).
/// Configurable via 'translate_var'.
///
/// Usage:
/// String a = t.someKey.anotherKey;
Translations get t => LocaleSettings.instance.currentTranslations;

/// Method B: Advanced
///
/// All widgets using this method will trigger a rebuild when locale changes.
/// Use this if you have e.g. a settings page where the user can select the locale during runtime.
///
/// Step 1:
/// wrap your App with
/// TranslationProvider(
/// 	child: MyApp()
/// );
///
/// Step 2:
/// final t = Translations.of(context); // Get t variable.
/// String a = t.someKey.anotherKey; // Use t variable.
class TranslationProvider
    extends BaseTranslationProvider<AppLocale, Translations> {
  TranslationProvider({required super.child})
    : super(settings: LocaleSettings.instance);

  static InheritedLocaleData<AppLocale, Translations> of(
    BuildContext context,
  ) => InheritedLocaleData.of<AppLocale, Translations>(context);
}

/// Method B shorthand via [BuildContext] extension method.
/// Configurable via 'translate_var'.
///
/// Usage (e.g. in a widget's build method):
/// context.t.someKey.anotherKey
extension BuildContextTranslationsExtension on BuildContext {
  Translations get t => TranslationProvider.of(this).translations;
}

/// Manages all translation instances and the current locale
class LocaleSettings
    extends BaseFlutterLocaleSettings<AppLocale, Translations> {
  LocaleSettings._()
    : super(
        utils: AppLocaleUtils.instance,
        lazy: false,
      );

  static final instance = LocaleSettings._();

  // static aliases (checkout base methods for documentation)
  static AppLocale get currentLocale => instance.currentLocale;
  static Stream<AppLocale> getLocaleStream() => instance.getLocaleStream();
  static Future<AppLocale> setLocale(
    AppLocale locale, {
    bool? listenToDeviceLocale = false,
  }) => instance.setLocale(locale, listenToDeviceLocale: listenToDeviceLocale);
  static Future<AppLocale> setLocaleRaw(
    String rawLocale, {
    bool? listenToDeviceLocale = false,
  }) => instance.setLocaleRaw(
    rawLocale,
    listenToDeviceLocale: listenToDeviceLocale,
  );
  static Future<AppLocale> useDeviceLocale() => instance.useDeviceLocale();
  static Future<void> setPluralResolver({
    String? language,
    AppLocale? locale,
    PluralResolver? cardinalResolver,
    PluralResolver? ordinalResolver,
  }) => instance.setPluralResolver(
    language: language,
    locale: locale,
    cardinalResolver: cardinalResolver,
    ordinalResolver: ordinalResolver,
  );

  // synchronous versions
  static AppLocale setLocaleSync(
    AppLocale locale, {
    bool? listenToDeviceLocale = false,
  }) => instance.setLocaleSync(
    locale,
    listenToDeviceLocale: listenToDeviceLocale,
  );
  static AppLocale setLocaleRawSync(
    String rawLocale, {
    bool? listenToDeviceLocale = false,
  }) => instance.setLocaleRawSync(
    rawLocale,
    listenToDeviceLocale: listenToDeviceLocale,
  );
  static AppLocale useDeviceLocaleSync() => instance.useDeviceLocaleSync();
  static void setPluralResolverSync({
    String? language,
    AppLocale? locale,
    PluralResolver? cardinalResolver,
    PluralResolver? ordinalResolver,
  }) => instance.setPluralResolverSync(
    language: language,
    locale: locale,
    cardinalResolver: cardinalResolver,
    ordinalResolver: ordinalResolver,
  );
}

/// Provides utility functions without any side effects.
class AppLocaleUtils extends BaseAppLocaleUtils<AppLocale, Translations> {
  AppLocaleUtils._()
    : super(
        baseLocale: AppLocale.arEg,
        locales: AppLocale.values,
      );

  static final instance = AppLocaleUtils._();

  // static aliases (checkout base methods for documentation)
  static AppLocale parse(String rawLocale) => instance.parse(rawLocale);
  static AppLocale parseLocaleParts({
    required String languageCode,
    String? scriptCode,
    String? countryCode,
  }) => instance.parseLocaleParts(
    languageCode: languageCode,
    scriptCode: scriptCode,
    countryCode: countryCode,
  );
  static AppLocale findDeviceLocale() => instance.findDeviceLocale();
  static List<Locale> get supportedLocales => instance.supportedLocales;
  static List<String> get supportedLocalesRaw => instance.supportedLocalesRaw;
}
