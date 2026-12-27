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
  late final Translations$advancedSearch$ar_EG advancedSearch =
      Translations$advancedSearch$ar_EG._(_root);
  late final Translations$attendance$ar_EG attendance =
      Translations$attendance$ar_EG._(_root);
  late final Translations$auth$ar_EG auth = Translations$auth$ar_EG._(_root);
  late final Translations$bulkActions$ar_EG bulkActions =
      Translations$bulkActions$ar_EG._(_root);
  late final Translations$contacts$ar_EG contacts =
      Translations$contacts$ar_EG._(_root);
  late final Translations$core$ar_EG core = Translations$core$ar_EG._(_root);
  late final Translations$dataAnalysis$ar_EG dataAnalysis =
      Translations$dataAnalysis$ar_EG._(_root);
  late final Translations$dataChecks$ar_EG dataChecks =
      Translations$dataChecks$ar_EG._(_root);
  late final Translations$dataExport$ar_EG dataExport =
      Translations$dataExport$ar_EG._(_root);
  late final Translations$downloadApp$ar_EG downloadApp =
      Translations$downloadApp$ar_EG._(_root);
  late final Translations$entityKit$ar_EG entityKit =
      Translations$entityKit$ar_EG._(_root);
  late final Translations$families$ar_EG families =
      Translations$families$ar_EG._(_root);
  late final Translations$fingerprintAttendance$ar_EG fingerprintAttendance =
      Translations$fingerprintAttendance$ar_EG._(_root);
  late final Translations$history$ar_EG history = Translations$history$ar_EG._(
    _root,
  );
  late final Translations$home$ar_EG home = Translations$home$ar_EG._(_root);
  late final Translations$localAuth$ar_EG localAuth =
      Translations$localAuth$ar_EG._(_root);
  late final Translations$maps$ar_EG maps = Translations$maps$ar_EG._(_root);
  late final Translations$meetings$ar_EG meetings =
      Translations$meetings$ar_EG._(_root);
  late final Translations$messageTemplates$ar_EG messageTemplates =
      Translations$messageTemplates$ar_EG._(_root);
  late final Translations$notifications$ar_EG notifications =
      Translations$notifications$ar_EG._(_root);
  late final Translations$people$ar_EG people = Translations$people$ar_EG._(
    _root,
  );
  late final Translations$places$ar_EG places = Translations$places$ar_EG._(
    _root,
  );
  late final Translations$settings$ar_EG settings =
      Translations$settings$ar_EG._(_root);
  late final Translations$underMaintenance$ar_EG underMaintenance =
      Translations$underMaintenance$ar_EG._(_root);
  late final Translations$updateUserData$ar_EG updateUserData =
      Translations$updateUserData$ar_EG._(_root);
  late final Translations$updates$ar_EG updates = Translations$updates$ar_EG._(
    _root,
  );
  late final Translations$userManagement$ar_EG userManagement =
      Translations$userManagement$ar_EG._(_root);
}

// Path: advancedSearch
class Translations$advancedSearch$ar_EG {
  Translations$advancedSearch$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations
  late final Translations$advancedSearch$screen$ar_EG screen =
      Translations$advancedSearch$screen$ar_EG._(_root);
  late final Translations$advancedSearch$results$ar_EG results =
      Translations$advancedSearch$results$ar_EG._(_root);
  late final Translations$advancedSearch$limit$ar_EG limit =
      Translations$advancedSearch$limit$ar_EG._(_root);
  late final Translations$advancedSearch$birthday$ar_EG birthday =
      Translations$advancedSearch$birthday$ar_EG._(_root);
  late final Translations$advancedSearch$filter$ar_EG filter =
      Translations$advancedSearch$filter$ar_EG._(_root);
  late final Translations$advancedSearch$polygon$ar_EG polygon =
      Translations$advancedSearch$polygon$ar_EG._(_root);
  late final Translations$advancedSearch$value$ar_EG value =
      Translations$advancedSearch$value$ar_EG._(_root);
  late final Translations$advancedSearch$operator$ar_EG operator =
      Translations$advancedSearch$operator$ar_EG._(_root);
  late final Translations$advancedSearch$filters$ar_EG filters =
      Translations$advancedSearch$filters$ar_EG._(_root);
  late final Translations$advancedSearch$arrangementSheet$ar_EG
  arrangementSheet = Translations$advancedSearch$arrangementSheet$ar_EG._(
    _root,
  );
  late final Translations$advancedSearch$arrangementSort$ar_EG arrangementSort =
      Translations$advancedSearch$arrangementSort$ar_EG._(_root);
  late final Translations$advancedSearch$arrangementSecondLine$ar_EG
  arrangementSecondLine =
      Translations$advancedSearch$arrangementSecondLine$ar_EG._(_root);
  late final Translations$advancedSearch$sortDirection$ar_EG sortDirection =
      Translations$advancedSearch$sortDirection$ar_EG._(_root);
}

// Path: attendance
class Translations$attendance$ar_EG {
  Translations$attendance$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations
  late final Translations$attendance$attendanceRecordFields$ar_EG
  attendanceRecordFields =
      Translations$attendance$attendanceRecordFields$ar_EG._(_root);
  late final Translations$attendance$failure$ar_EG failure =
      Translations$attendance$failure$ar_EG._(_root);
  late final Translations$attendance$undo$ar_EG undo =
      Translations$attendance$undo$ar_EG._(_root);

  /// ar-EG: '(all) {الكل} (present) {حاضر} (absent) {غائب}'
  String presence({required AttendancePresenceFilter filter}) {
    switch (filter) {
      case AttendancePresenceFilter.all:
        return 'الكل';
      case AttendancePresenceFilter.present:
        return 'حاضر';
      case AttendancePresenceFilter.absent:
        return 'غائب';
    }
  }

  /// ar-EG: '(persons) {المخدومين} (servants) {الخدام}'
  String audience({required AttendanceRosterAudienceView audience}) {
    switch (audience) {
      case AttendanceRosterAudienceView.persons:
        return 'المخدومين';
      case AttendanceRosterAudienceView.servants:
        return 'الخدام';
    }
  }

  late final Translations$attendance$groupedRoster$ar_EG groupedRoster =
      Translations$attendance$groupedRoster$ar_EG._(_root);
  late final Translations$attendance$loadedView$ar_EG loadedView =
      Translations$attendance$loadedView$ar_EG._(_root);
  late final Translations$attendance$appBar$ar_EG appBar =
      Translations$attendance$appBar$ar_EG._(_root);
  late final Translations$attendance$overflowMenu$ar_EG overflowMenu =
      Translations$attendance$overflowMenu$ar_EG._(_root);
  late final Translations$attendance$searchBar$ar_EG searchBar =
      Translations$attendance$searchBar$ar_EG._(_root);
  late final Translations$attendance$communionToggle$ar_EG communionToggle =
      Translations$attendance$communionToggle$ar_EG._(_root);
  late final Translations$attendance$meetingPicker$ar_EG meetingPicker =
      Translations$attendance$meetingPicker$ar_EG._(_root);
  late final Translations$attendance$groupHeader$ar_EG groupHeader =
      Translations$attendance$groupHeader$ar_EG._(_root);
  late final Translations$attendance$personCard$ar_EG personCard =
      Translations$attendance$personCard$ar_EG._(_root);
  late final Translations$attendance$trackRecord$ar_EG trackRecord =
      Translations$attendance$trackRecord$ar_EG._(_root);
}

// Path: auth
class Translations$auth$ar_EG {
  Translations$auth$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations
  late final Translations$auth$loading$ar_EG loading =
      Translations$auth$loading$ar_EG._(_root);
  late final Translations$auth$login$ar_EG login =
      Translations$auth$login$ar_EG._(_root);
  late final Translations$auth$agreement$ar_EG agreement =
      Translations$auth$agreement$ar_EG._(_root);
  late final Translations$auth$newPassword$ar_EG newPassword =
      Translations$auth$newPassword$ar_EG._(_root);
  late final Translations$auth$emailVerification$ar_EG emailVerification =
      Translations$auth$emailVerification$ar_EG._(_root);
  late final Translations$auth$forgotPassword$ar_EG forgotPassword =
      Translations$auth$forgotPassword$ar_EG._(_root);
  late final Translations$auth$unapproved$ar_EG unapproved =
      Translations$auth$unapproved$ar_EG._(_root);
  late final Translations$auth$invitationCode$ar_EG invitationCode =
      Translations$auth$invitationCode$ar_EG._(_root);
  late final Translations$auth$signOut$ar_EG signOut =
      Translations$auth$signOut$ar_EG._(_root);
  late final Translations$auth$passwordField$ar_EG passwordField =
      Translations$auth$passwordField$ar_EG._(_root);
}

// Path: bulkActions
class Translations$bulkActions$ar_EG {
  Translations$bulkActions$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations
  late final Translations$bulkActions$messageFields$ar_EG messageFields =
      Translations$bulkActions$messageFields$ar_EG._(_root);
  late final Translations$bulkActions$actionLabels$ar_EG actionLabels =
      Translations$bulkActions$actionLabels$ar_EG._(_root);
  late final Translations$bulkActions$selectionBar$ar_EG selectionBar =
      Translations$bulkActions$selectionBar$ar_EG._(_root);
  late final Translations$bulkActions$whatsappChannel$ar_EG whatsappChannel =
      Translations$bulkActions$whatsappChannel$ar_EG._(_root);
  late final Translations$bulkActions$smsChannel$ar_EG smsChannel =
      Translations$bulkActions$smsChannel$ar_EG._(_root);
  late final Translations$bulkActions$runAppBar$ar_EG runAppBar =
      Translations$bulkActions$runAppBar$ar_EG._(_root);
  late final Translations$bulkActions$compose$ar_EG compose =
      Translations$bulkActions$compose$ar_EG._(_root);
  late final Translations$bulkActions$queue$ar_EG queue =
      Translations$bulkActions$queue$ar_EG._(_root);
  late final Translations$bulkActions$loadFailure$ar_EG loadFailure =
      Translations$bulkActions$loadFailure$ar_EG._(_root);
  late final Translations$bulkActions$loading$ar_EG loading =
      Translations$bulkActions$loading$ar_EG._(_root);
  late final Translations$bulkActions$summary$ar_EG summary =
      Translations$bulkActions$summary$ar_EG._(_root);
  late final Translations$bulkActions$notSentGroup$ar_EG notSentGroup =
      Translations$bulkActions$notSentGroup$ar_EG._(_root);
  late final Translations$bulkActions$summaryHeader$ar_EG summaryHeader =
      Translations$bulkActions$summaryHeader$ar_EG._(_root);
  late final Translations$bulkActions$foldIndicator$ar_EG foldIndicator =
      Translations$bulkActions$foldIndicator$ar_EG._(_root);
  late final Translations$bulkActions$currentRecipient$ar_EG currentRecipient =
      Translations$bulkActions$currentRecipient$ar_EG._(_root);
  late final Translations$bulkActions$queueBottomBar$ar_EG queueBottomBar =
      Translations$bulkActions$queueBottomBar$ar_EG._(_root);
  late final Translations$bulkActions$countdown$ar_EG countdown =
      Translations$bulkActions$countdown$ar_EG._(_root);
  late final Translations$bulkActions$openFailedNotice$ar_EG openFailedNotice =
      Translations$bulkActions$openFailedNotice$ar_EG._(_root);
  late final Translations$bulkActions$passProgress$ar_EG passProgress =
      Translations$bulkActions$passProgress$ar_EG._(_root);
  late final Translations$bulkActions$messageEditor$ar_EG messageEditor =
      Translations$bulkActions$messageEditor$ar_EG._(_root);
  late final Translations$bulkActions$phoneSheet$ar_EG phoneSheet =
      Translations$bulkActions$phoneSheet$ar_EG._(_root);
  late final Translations$bulkActions$phoneTile$ar_EG phoneTile =
      Translations$bulkActions$phoneTile$ar_EG._(_root);

  /// ar-EG: '(one) {محدد واحد} (two) {محددان} (few) {${count: wholeNumber} محددين} (many) {${count: wholeNumber} محددًا} (other) {${count: wholeNumber} محدد}'
  String selectedCount({required num count}) =>
      (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
        count,
        one: 'محدد واحد',
        two: 'محددان',
        few: '${_root.$meta.types['wholeNumber']!.format(count)} محددين',
        many: '${_root.$meta.types['wholeNumber']!.format(count)} محددًا',
        other: '${_root.$meta.types['wholeNumber']!.format(count)} محدد',
      );

  /// ar-EG: '(one) {ثانية واحدة} (two) {ثانيتين} (few) {${seconds: wholeNumber} ثوانٍ} (other) {${seconds: wholeNumber} ثانية}'
  String delay({required num seconds}) =>
      (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
        seconds,
        one: 'ثانية واحدة',
        two: 'ثانيتين',
        few: '${_root.$meta.types['wholeNumber']!.format(seconds)} ثوانٍ',
        other: '${_root.$meta.types['wholeNumber']!.format(seconds)} ثانية',
      );

  /// ar-EG: '(one) {لديه رقم} (two) {لديهما رقم} (other) {لديهم رقم}'
  String haveAPhone({required num count}) =>
      (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
        count,
        one: 'لديه رقم',
        two: 'لديهما رقم',
        other: 'لديهم رقم',
      );
}

// Path: contacts
class Translations$contacts$ar_EG {
  Translations$contacts$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations
  late final Translations$contacts$phoneBook$ar_EG phoneBook =
      Translations$contacts$phoneBook$ar_EG._(_root);
  late final Translations$contacts$labelText$ar_EG labelText =
      Translations$contacts$labelText$ar_EG._(_root);
  late final Translations$contacts$labelPicker$ar_EG labelPicker =
      Translations$contacts$labelPicker$ar_EG._(_root);
  late final Translations$contacts$error$ar_EG error =
      Translations$contacts$error$ar_EG._(_root);
  late final Translations$contacts$phoneField$ar_EG phoneField =
      Translations$contacts$phoneField$ar_EG._(_root);
  late final Translations$contacts$editor$ar_EG editor =
      Translations$contacts$editor$ar_EG._(_root);
  late final Translations$contacts$importDialog$ar_EG importDialog =
      Translations$contacts$importDialog$ar_EG._(_root);
  late final Translations$contacts$nameDialog$ar_EG nameDialog =
      Translations$contacts$nameDialog$ar_EG._(_root);

  /// ar-EG: '(sms) {ارسال رسالة} (copy) {نسخ}'
  String menuAction({required PhoneNumberMenuAction action}) {
    switch (action) {
      case PhoneNumberMenuAction.sms:
        return 'ارسال رسالة';
      case PhoneNumberMenuAction.copy:
        return 'نسخ';
    }
  }

  late final Translations$contacts$propertyWidget$ar_EG propertyWidget =
      Translations$contacts$propertyWidget$ar_EG._(_root);
}

// Path: core
class Translations$core$ar_EG {
  Translations$core$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations
  late final Translations$core$connectivity$ar_EG connectivity =
      Translations$core$connectivity$ar_EG._(_root);
  late final Translations$core$error$ar_EG error =
      Translations$core$error$ar_EG._(_root);
  late final Translations$core$splash$ar_EG splash =
      Translations$core$splash$ar_EG._(_root);
  late final Translations$core$confirmationDialog$ar_EG confirmationDialog =
      Translations$core$confirmationDialog$ar_EG._(_root);
  late final Translations$core$searchField$ar_EG searchField =
      Translations$core$searchField$ar_EG._(_root);
  late final Translations$core$elapsedTime$ar_EG elapsedTime =
      Translations$core$elapsedTime$ar_EG._(_root);
  late final Translations$core$about$ar_EG about =
      Translations$core$about$ar_EG._(_root);
  late final Translations$core$formattedValue$ar_EG formattedValue =
      Translations$core$formattedValue$ar_EG._(_root);
}

// Path: dataAnalysis
class Translations$dataAnalysis$ar_EG {
  Translations$dataAnalysis$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations
  late final Translations$dataAnalysis$aggregateDataFields$ar_EG
  aggregateDataFields = Translations$dataAnalysis$aggregateDataFields$ar_EG._(
    _root,
  );

  /// ar-EG: '(day) {يوم} (week) {أسبوع} (month) {شهر}'
  String granularity({required AttendanceGranularity granularity}) {
    switch (granularity) {
      case AttendanceGranularity.day:
        return 'يوم';
      case AttendanceGranularity.week:
        return 'أسبوع';
      case AttendanceGranularity.month:
        return 'شهر';
    }
  }

  /// ar-EG: '(kodas) {حضور القداس} (confession) {الاعتراف} (calls) {خدمة المكالمات} (visits) {الافتقاد} (edits) {تحديث البيانات}'
  String section({required PersonAnalysisSection section}) {
    switch (section) {
      case PersonAnalysisSection.kodas:
        return 'حضور القداس';
      case PersonAnalysisSection.confession:
        return 'الاعتراف';
      case PersonAnalysisSection.calls:
        return 'خدمة المكالمات';
      case PersonAnalysisSection.visits:
        return 'الافتقاد';
      case PersonAnalysisSection.edits:
        return 'تحديث البيانات';
    }
  }

  late final Translations$dataAnalysis$lastTime$ar_EG lastTime =
      Translations$dataAnalysis$lastTime$ar_EG._(_root);
  late final Translations$dataAnalysis$classes$ar_EG classes =
      Translations$dataAnalysis$classes$ar_EG._(_root);
  late final Translations$dataAnalysis$meetingsScreen$ar_EG meetingsScreen =
      Translations$dataAnalysis$meetingsScreen$ar_EG._(_root);
  late final Translations$dataAnalysis$personScreen$ar_EG personScreen =
      Translations$dataAnalysis$personScreen$ar_EG._(_root);
  late final Translations$dataAnalysis$userScreen$ar_EG userScreen =
      Translations$dataAnalysis$userScreen$ar_EG._(_root);
  late final Translations$dataAnalysis$errorView$ar_EG errorView =
      Translations$dataAnalysis$errorView$ar_EG._(_root);
  late final Translations$dataAnalysis$scaffold$ar_EG scaffold =
      Translations$dataAnalysis$scaffold$ar_EG._(_root);
  late final Translations$dataAnalysis$rangeSelector$ar_EG rangeSelector =
      Translations$dataAnalysis$rangeSelector$ar_EG._(_root);
  late final Translations$dataAnalysis$empty$ar_EG empty =
      Translations$dataAnalysis$empty$ar_EG._(_root);
  late final Translations$dataAnalysis$meetingKpis$ar_EG meetingKpis =
      Translations$dataAnalysis$meetingKpis$ar_EG._(_root);
  late final Translations$dataAnalysis$meetingsView$ar_EG meetingsView =
      Translations$dataAnalysis$meetingsView$ar_EG._(_root);
  late final Translations$dataAnalysis$singleDayView$ar_EG singleDayView =
      Translations$dataAnalysis$singleDayView$ar_EG._(_root);
  late final Translations$dataAnalysis$meetingsFilter$ar_EG meetingsFilter =
      Translations$dataAnalysis$meetingsFilter$ar_EG._(_root);
  late final Translations$dataAnalysis$analysisChart$ar_EG analysisChart =
      Translations$dataAnalysis$analysisChart$ar_EG._(_root);
  late final Translations$dataAnalysis$personSection$ar_EG personSection =
      Translations$dataAnalysis$personSection$ar_EG._(_root);
  late final Translations$dataAnalysis$personView$ar_EG personView =
      Translations$dataAnalysis$personView$ar_EG._(_root);
  late final Translations$dataAnalysis$calendar$ar_EG calendar =
      Translations$dataAnalysis$calendar$ar_EG._(_root);
  late final Translations$dataAnalysis$attendanceCard$ar_EG attendanceCard =
      Translations$dataAnalysis$attendanceCard$ar_EG._(_root);
  late final Translations$dataAnalysis$singleDayKpis$ar_EG singleDayKpis =
      Translations$dataAnalysis$singleDayKpis$ar_EG._(_root);
}

// Path: dataChecks
class Translations$dataChecks$ar_EG {
  Translations$dataChecks$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations
  late final Translations$dataChecks$dataCheckFields$ar_EG dataCheckFields =
      Translations$dataChecks$dataCheckFields$ar_EG._(_root);
  late final Translations$dataChecks$completeness$ar_EG completeness =
      Translations$dataChecks$completeness$ar_EG._(_root);

  /// ar-EG: '(family) {العائلة} (address) {العنوان} (other) {أخرى}'
  String group({required DataCheckGroup context}) {
    switch (context) {
      case DataCheckGroup.family:
        return 'العائلة';
      case DataCheckGroup.address:
        return 'العنوان';
      case DataCheckGroup.other:
        return 'أخرى';
    }
  }

  /// ar-EG: '(none) {تلقائي} (markedComplete) {مكتملة} (markedIncomplete) {غير مكتملة}'
  String overrideOption({required DataCheckOverride context}) {
    switch (context) {
      case DataCheckOverride.none:
        return 'تلقائي';
      case DataCheckOverride.markedComplete:
        return 'مكتملة';
      case DataCheckOverride.markedIncomplete:
        return 'غير مكتملة';
    }
  }

  /// ar-EG: '(hasFamilyAdmin) {يوجد ولي أمر (أب أو أم)} (hasNonAdminMember) {يوجد فرد آخر غير ولي الأمر (ابن، ابنة…)} (hasAddress) {للعائلة عنوان} (hasArea) {المنطقة محددة} (hasStreet) {الشارع محدد} (hasSpecialLandmark) {العلامة المميزة مكتوبة} (specialLandmarkIsShort) {العلامة المميزة أقل من 50 حرف} (specialLandmarkIsNotAFullAddress) {العلامة المميزة ليست عنوانًا كاملًا منقولًا من النظام القديم} (unknown) {فحص غير معروف}'
  String rule({required DataCheckRule context}) {
    switch (context) {
      case DataCheckRule.hasFamilyAdmin:
        return 'يوجد ولي أمر (أب أو أم)';
      case DataCheckRule.hasNonAdminMember:
        return 'يوجد فرد آخر غير ولي الأمر (ابن، ابنة…)';
      case DataCheckRule.hasAddress:
        return 'للعائلة عنوان';
      case DataCheckRule.hasArea:
        return 'المنطقة محددة';
      case DataCheckRule.hasStreet:
        return 'الشارع محدد';
      case DataCheckRule.hasSpecialLandmark:
        return 'العلامة المميزة مكتوبة';
      case DataCheckRule.specialLandmarkIsShort:
        return 'العلامة المميزة أقل من 50 حرف';
      case DataCheckRule.specialLandmarkIsNotAFullAddress:
        return 'العلامة المميزة ليست عنوانًا كاملًا منقولًا من النظام القديم';
      case DataCheckRule.unknown:
        return 'فحص غير معروف';
    }
  }

  late final Translations$dataChecks$overrideErrors$ar_EG overrideErrors =
      Translations$dataChecks$overrideErrors$ar_EG._(_root);
  late final Translations$dataChecks$detailRow$ar_EG detailRow =
      Translations$dataChecks$detailRow$ar_EG._(_root);
  late final Translations$dataChecks$overrideSelector$ar_EG overrideSelector =
      Translations$dataChecks$overrideSelector$ar_EG._(_root);
  late final Translations$dataChecks$reportDialog$ar_EG reportDialog =
      Translations$dataChecks$reportDialog$ar_EG._(_root);
  late final Translations$dataChecks$reportHeader$ar_EG reportHeader =
      Translations$dataChecks$reportHeader$ar_EG._(_root);
}

// Path: dataExport
class Translations$dataExport$ar_EG {
  Translations$dataExport$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations
  late final Translations$dataExport$savedFiles$ar_EG savedFiles =
      Translations$dataExport$savedFiles$ar_EG._(_root);
  late final Translations$dataExport$selection$ar_EG selection =
      Translations$dataExport$selection$ar_EG._(_root);
  late final Translations$dataExport$notice$ar_EG notice =
      Translations$dataExport$notice$ar_EG._(_root);
  late final Translations$dataExport$inProgress$ar_EG inProgress =
      Translations$dataExport$inProgress$ar_EG._(_root);
  late final Translations$dataExport$completed$ar_EG completed =
      Translations$dataExport$completed$ar_EG._(_root);
}

// Path: downloadApp
class Translations$downloadApp$ar_EG {
  Translations$downloadApp$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations
  late final Translations$downloadApp$downloadAppScreen$ar_EG
  downloadAppScreen = Translations$downloadApp$downloadAppScreen$ar_EG._(_root);
}

// Path: entityKit
class Translations$entityKit$ar_EG {
  Translations$entityKit$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations
  late final Translations$entityKit$editObject$ar_EG editObject =
      Translations$entityKit$editObject$ar_EG._(_root);
  late final Translations$entityKit$saveProgress$ar_EG saveProgress =
      Translations$entityKit$saveProgress$ar_EG._(_root);

  /// ar-EG: '(nameRequired) {برجاء إدخال الاسم} (areaRequired) {يجب اختيار منطقة واحدة على الأقل} (familyIsItsOwnParent) {لا يمكن أن تكون عائلة أب أو أم لنفسها} (familyIsItsOwnChild) {لا يمكن أن تكون عائلة أبن أو أبنة لنفسها} (familyOrLocationRequired) {يجب اختيار عائلة أو تحديد الموقع} (serviceRequired) {يجب اختيار الخدمة} (studyYearsRequired) {برجاء ادخال السنتين الدراسيتين} (studyYearsReversed) {السنة الدراسية الأولى لا يمكن أن تكون أكبر من الثانية} (defaultMeetingNameRequired) {برجاء إدخال اسم الاجتماع} (studyYearsOutsideService) {السنة الدراسية يجب ان تكون بين سنوات الخدمة}'
  String editError({required ObjectEditError error}) {
    switch (error) {
      case ObjectEditError.nameRequired:
        return 'برجاء إدخال الاسم';
      case ObjectEditError.areaRequired:
        return 'يجب اختيار منطقة واحدة على الأقل';
      case ObjectEditError.familyIsItsOwnParent:
        return 'لا يمكن أن تكون عائلة أب أو أم لنفسها';
      case ObjectEditError.familyIsItsOwnChild:
        return 'لا يمكن أن تكون عائلة أبن أو أبنة لنفسها';
      case ObjectEditError.familyOrLocationRequired:
        return 'يجب اختيار عائلة أو تحديد الموقع';
      case ObjectEditError.serviceRequired:
        return 'يجب اختيار الخدمة';
      case ObjectEditError.studyYearsRequired:
        return 'برجاء ادخال السنتين الدراسيتين';
      case ObjectEditError.studyYearsReversed:
        return 'السنة الدراسية الأولى لا يمكن أن تكون أكبر من الثانية';
      case ObjectEditError.defaultMeetingNameRequired:
        return 'برجاء إدخال اسم الاجتماع';
      case ObjectEditError.studyYearsOutsideService:
        return 'السنة الدراسية يجب ان تكون بين سنوات الخدمة';
    }
  }

  late final Translations$entityKit$discardChangesDialog$ar_EG
  discardChangesDialog = Translations$entityKit$discardChangesDialog$ar_EG._(
    _root,
  );
  late final Translations$entityKit$deleteConfirmationDialog$ar_EG
  deleteConfirmationDialog =
      Translations$entityKit$deleteConfirmationDialog$ar_EG._(_root);
  late final Translations$entityKit$moveOutOfSightDialog$ar_EG
  moveOutOfSightDialog = Translations$entityKit$moveOutOfSightDialog$ar_EG._(
    _root,
  );
  late final Translations$entityKit$imagePicker$ar_EG imagePicker =
      Translations$entityKit$imagePicker$ar_EG._(_root);
  late final Translations$entityKit$copiableProperty$ar_EG copiableProperty =
      Translations$entityKit$copiableProperty$ar_EG._(_root);
  late final Translations$entityKit$selectAllOrNone$ar_EG selectAllOrNone =
      Translations$entityKit$selectAllOrNone$ar_EG._(_root);
  late final Translations$entityKit$viewableObjectList$ar_EG
  viewableObjectList = Translations$entityKit$viewableObjectList$ar_EG._(_root);
  late final Translations$entityKit$genderField$ar_EG genderField =
      Translations$entityKit$genderField$ar_EG._(_root);

  /// ar-EG: '(male) {ذكر} (female) {أنثى} (any) {غير محدد}'
  String gender({required Gender gender}) {
    switch (gender) {
      case Gender.male:
        return 'ذكر';
      case Gender.female:
        return 'أنثى';
      case Gender.any:
        return 'غير محدد';
    }
  }

  /// ar-EG: '(male) {بنين} (female) {بنات} (any) {بنين و بنات}'
  String genderGroup({required Gender gender}) {
    switch (gender) {
      case Gender.male:
        return 'بنين';
      case Gender.female:
        return 'بنات';
      case Gender.any:
        return 'بنين و بنات';
    }
  }

  late final Translations$entityKit$colorField$ar_EG colorField =
      Translations$entityKit$colorField$ar_EG._(_root);
  late final Translations$entityKit$colorPicker$ar_EG colorPicker =
      Translations$entityKit$colorPicker$ar_EG._(_root);
  late final Translations$entityKit$dateFields$ar_EG dateFields =
      Translations$entityKit$dateFields$ar_EG._(_root);
  late final Translations$entityKit$objectSelection$ar_EG objectSelection =
      Translations$entityKit$objectSelection$ar_EG._(_root);
  late final Translations$entityKit$requiredField$ar_EG requiredField =
      Translations$entityKit$requiredField$ar_EG._(_root);
  late final Translations$entityKit$showMore$ar_EG showMore =
      Translations$entityKit$showMore$ar_EG._(_root);
}

// Path: families
class Translations$families$ar_EG {
  Translations$families$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations
  late final Translations$families$churchFields$ar_EG churchFields =
      Translations$families$churchFields$ar_EG._(_root);
  late final Translations$families$familyFields$ar_EG familyFields =
      Translations$families$familyFields$ar_EG._(_root);
  late final Translations$families$martialStatusFields$ar_EG
  martialStatusFields = Translations$families$martialStatusFields$ar_EG._(
    _root,
  );
  late final Translations$families$personTypeFields$ar_EG personTypeFields =
      Translations$families$personTypeFields$ar_EG._(_root);
  late final Translations$families$familiesFamiliesFields$ar_EG
  familiesFamiliesFields = Translations$families$familiesFamiliesFields$ar_EG._(
    _root,
  );
  late final Translations$families$edit$ar_EG edit =
      Translations$families$edit$ar_EG._(_root);
  late final Translations$families$view$ar_EG view =
      Translations$families$view$ar_EG._(_root);
  late final Translations$families$formFields$ar_EG formFields =
      Translations$families$formFields$ar_EG._(_root);
  late final Translations$families$editFields$ar_EG editFields =
      Translations$families$editFields$ar_EG._(_root);
  late final Translations$families$details$ar_EG details =
      Translations$families$details$ar_EG._(_root);
  late final Translations$families$location$ar_EG location =
      Translations$families$location$ar_EG._(_root);

  /// ar-EG: '(married) {متزوج/متزوجة} (separated) {منفصل/منفصلة} (divorced) {مطلق/مطلقة} (widowed) {أرمل/أرملة مع أبناء} (widowedWithoutChildren) {أرمل/أرملة بدون أبناء} (single) {عازب/عزباء}'
  String maritalStatus({required MartialStatus status}) {
    switch (status) {
      case MartialStatus.married:
        return 'متزوج/متزوجة';
      case MartialStatus.separated:
        return 'منفصل/منفصلة';
      case MartialStatus.divorced:
        return 'مطلق/مطلقة';
      case MartialStatus.widowed:
        return 'أرمل/أرملة مع أبناء';
      case MartialStatus.widowedWithoutChildren:
        return 'أرمل/أرملة بدون أبناء';
      case MartialStatus.single:
        return 'عازب/عزباء';
    }
  }
}

// Path: fingerprintAttendance
class Translations$fingerprintAttendance$ar_EG {
  Translations$fingerprintAttendance$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: '(blank) {اكتب رقم البصمة أولًا} (alreadyLinked) {هذا الرقم مسجَّل من قبل لهذا المخدوم أو لمخدوم آخر} (changeNotSaved) {تعذر حفظ التغيير، تأكد من الاتصال بالإنترنت ثم حاول مرة أخرى}'
  String employeeCodeError({required FingerprintEmployeeCodeError error}) {
    switch (error) {
      case FingerprintEmployeeCodeError.blank:
        return 'اكتب رقم البصمة أولًا';
      case FingerprintEmployeeCodeError.alreadyLinked:
        return 'هذا الرقم مسجَّل من قبل لهذا المخدوم أو لمخدوم آخر';
      case FingerprintEmployeeCodeError.changeNotSaved:
        return 'تعذر حفظ التغيير، تأكد من الاتصال بالإنترنت ثم حاول مرة أخرى';
    }
  }

  late final Translations$fingerprintAttendance$lastSync$ar_EG lastSync =
      Translations$fingerprintAttendance$lastSync$ar_EG._(_root);
  late final Translations$fingerprintAttendance$idTile$ar_EG idTile =
      Translations$fingerprintAttendance$idTile$ar_EG._(_root);
  late final Translations$fingerprintAttendance$idsButton$ar_EG idsButton =
      Translations$fingerprintAttendance$idsButton$ar_EG._(_root);
  late final Translations$fingerprintAttendance$idsSheet$ar_EG idsSheet =
      Translations$fingerprintAttendance$idsSheet$ar_EG._(_root);
}

// Path: history
class Translations$history$ar_EG {
  Translations$history$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations
  late final Translations$history$lastRecordedByInfoFields$ar_EG
  lastRecordedByInfoFields =
      Translations$history$lastRecordedByInfoFields$ar_EG._(_root);
  late final Translations$history$historyProperty$ar_EG historyProperty =
      Translations$history$historyProperty$ar_EG._(_root);
}

// Path: home
class Translations$home$ar_EG {
  Translations$home$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: '(summary) {الرئيسية} (services) {الخدمات} (sundaySchoolPersons) {المخدومين} (areas) {المناطق} (streets) {الشوارع} (families) {العائلات} (stores) {المتاجر} (churchDataPersons) {الأفراد}'
  String tab({required HomeTab tab}) {
    switch (tab) {
      case HomeTab.summary:
        return 'الرئيسية';
      case HomeTab.services:
        return 'الخدمات';
      case HomeTab.sundaySchoolPersons:
        return 'المخدومين';
      case HomeTab.areas:
        return 'المناطق';
      case HomeTab.streets:
        return 'الشوارع';
      case HomeTab.families:
        return 'العائلات';
      case HomeTab.stores:
        return 'المتاجر';
      case HomeTab.churchDataPersons:
        return 'الأفراد';
    }
  }

  late final Translations$home$createTabs$ar_EG createTabs =
      Translations$home$createTabs$ar_EG._(_root);

  /// ar-EG: '(verse) {الآية} (sneksar) {السنكسار} (saying) {أقوال أباء}'
  String dailyTypeTitle({required HomeDailyDataType type}) {
    switch (type) {
      case HomeDailyDataType.verse:
        return 'الآية';
      case HomeDailyDataType.sneksar:
        return 'السنكسار';
      case HomeDailyDataType.saying:
        return 'أقوال أباء';
    }
  }

  /// ar-EG: '(verse) {آية} (sneksar) {سنكسار} (saying) {مقولة}'
  String dailyTypeLabel({required HomeDailyDataType type}) {
    switch (type) {
      case HomeDailyDataType.verse:
        return 'آية';
      case HomeDailyDataType.sneksar:
        return 'سنكسار';
      case HomeDailyDataType.saying:
        return 'مقولة';
    }
  }

  late final Translations$home$myAccount$ar_EG myAccount =
      Translations$home$myAccount$ar_EG._(_root);
  late final Translations$home$summary$ar_EG summary =
      Translations$home$summary$ar_EG._(_root);
  late final Translations$home$birthdaysCard$ar_EG birthdaysCard =
      Translations$home$birthdaysCard$ar_EG._(_root);

  /// ar-EG: '، '
  String get listSeparator => '، ';

  late final Translations$home$dailyRows$ar_EG dailyRows =
      Translations$home$dailyRows$ar_EG._(_root);
  late final Translations$home$dailySheet$ar_EG dailySheet =
      Translations$home$dailySheet$ar_EG._(_root);
  late final Translations$home$drawer$ar_EG drawer =
      Translations$home$drawer$ar_EG._(_root);
  late final Translations$home$listHeader$ar_EG listHeader =
      Translations$home$listHeader$ar_EG._(_root);
  late final Translations$home$myClass$ar_EG myClass =
      Translations$home$myClass$ar_EG._(_root);
  late final Translations$home$notebookToday$ar_EG notebookToday =
      Translations$home$notebookToday$ar_EG._(_root);
  late final Translations$home$search$ar_EG search =
      Translations$home$search$ar_EG._(_root);
  List<String> get copticMonths => [
    'توت',
    'بابه',
    'هاتور',
    'كيهك',
    'طوبه',
    'أمشير',
    'برمهات',
    'بشنس',
    'بؤونه',
    'أبيب',
    'مسرى',
    'باؤونه',
    'نسيئ',
  ];

  /// ar-EG: 'أعياد الميلاد'
  String get birthdaysQueryName => 'أعياد الميلاد';

  /// ar-EG: 'تبديل إلى ${mode: String}'
  String switchMode({required String mode}) => 'تبديل إلى ${mode}';

  /// ar-EG: '${kind: String} أخرى'
  String anotherDailyText({required String kind}) => '${kind} أخرى';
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

// Path: maps
class Translations$maps$ar_EG {
  Translations$maps$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations
  late final Translations$maps$optionsSheet$ar_EG optionsSheet =
      Translations$maps$optionsSheet$ar_EG._(_root);
  late final Translations$maps$pickerTitles$ar_EG pickerTitles =
      Translations$maps$pickerTitles$ar_EG._(_root);
  late final Translations$maps$dataSelectionTile$ar_EG dataSelectionTile =
      Translations$maps$dataSelectionTile$ar_EG._(_root);
  late final Translations$maps$locationActionsBar$ar_EG locationActionsBar =
      Translations$maps$locationActionsBar$ar_EG._(_root);
  late final Translations$maps$editObjectLocation$ar_EG editObjectLocation =
      Translations$maps$editObjectLocation$ar_EG._(_root);
  late final Translations$maps$editObjectPoints$ar_EG editObjectPoints =
      Translations$maps$editObjectPoints$ar_EG._(_root);
  late final Translations$maps$linkDialog$ar_EG linkDialog =
      Translations$maps$linkDialog$ar_EG._(_root);
  late final Translations$maps$objectMarker$ar_EG objectMarker =
      Translations$maps$objectMarker$ar_EG._(_root);
  late final Translations$maps$viewGeodata$ar_EG viewGeodata =
      Translations$maps$viewGeodata$ar_EG._(_root);
}

// Path: meetings
class Translations$meetings$ar_EG {
  Translations$meetings$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations
  late final Translations$meetings$classFields$ar_EG classFields =
      Translations$meetings$classFields$ar_EG._(_root);
  late final Translations$meetings$groupFields$ar_EG groupFields =
      Translations$meetings$groupFields$ar_EG._(_root);
  late final Translations$meetings$meetingFields$ar_EG meetingFields =
      Translations$meetings$meetingFields$ar_EG._(_root);
  late final Translations$meetings$serviceFields$ar_EG serviceFields =
      Translations$meetings$serviceFields$ar_EG._(_root);
  late final Translations$meetings$studyYearFields$ar_EG studyYearFields =
      Translations$meetings$studyYearFields$ar_EG._(_root);
  late final Translations$meetings$editClass$ar_EG editClass =
      Translations$meetings$editClass$ar_EG._(_root);
  late final Translations$meetings$editGroup$ar_EG editGroup =
      Translations$meetings$editGroup$ar_EG._(_root);
  late final Translations$meetings$editService$ar_EG editService =
      Translations$meetings$editService$ar_EG._(_root);
  late final Translations$meetings$meetingDetails$ar_EG meetingDetails =
      Translations$meetings$meetingDetails$ar_EG._(_root);
  late final Translations$meetings$meetingTabs$ar_EG meetingTabs =
      Translations$meetings$meetingTabs$ar_EG._(_root);
  late final Translations$meetings$meetingUnits$ar_EG meetingUnits =
      Translations$meetings$meetingUnits$ar_EG._(_root);
  late final Translations$meetings$viewClass$ar_EG viewClass =
      Translations$meetings$viewClass$ar_EG._(_root);
  late final Translations$meetings$viewGroup$ar_EG viewGroup =
      Translations$meetings$viewGroup$ar_EG._(_root);
  late final Translations$meetings$viewService$ar_EG viewService =
      Translations$meetings$viewService$ar_EG._(_root);
  late final Translations$meetings$defaultMeeting$ar_EG defaultMeeting =
      Translations$meetings$defaultMeeting$ar_EG._(_root);
  late final Translations$meetings$studyYearRange$ar_EG studyYearRange =
      Translations$meetings$studyYearRange$ar_EG._(_root);
  late final Translations$meetings$meetingAvatar$ar_EG meetingAvatar =
      Translations$meetings$meetingAvatar$ar_EG._(_root);
}

// Path: messageTemplates
class Translations$messageTemplates$ar_EG {
  Translations$messageTemplates$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations
  late final Translations$messageTemplates$field$ar_EG field =
      Translations$messageTemplates$field$ar_EG._(_root);
}

// Path: notifications
class Translations$notifications$ar_EG {
  Translations$notifications$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations
  late final Translations$notifications$reminders$ar_EG reminders =
      Translations$notifications$reminders$ar_EG._(_root);
  late final Translations$notifications$remoteChannel$ar_EG remoteChannel =
      Translations$notifications$remoteChannel$ar_EG._(_root);
  late final Translations$notifications$details$ar_EG details =
      Translations$notifications$details$ar_EG._(_root);
}

// Path: people
class Translations$people$ar_EG {
  Translations$people$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations
  late final Translations$people$collegeFields$ar_EG collegeFields =
      Translations$people$collegeFields$ar_EG._(_root);
  late final Translations$people$fatherFields$ar_EG fatherFields =
      Translations$people$fatherFields$ar_EG._(_root);
  late final Translations$people$hobbyFields$ar_EG hobbyFields =
      Translations$people$hobbyFields$ar_EG._(_root);
  late final Translations$people$jobFields$ar_EG jobFields =
      Translations$people$jobFields$ar_EG._(_root);
  late final Translations$people$personFields$ar_EG personFields =
      Translations$people$personFields$ar_EG._(_root);
  late final Translations$people$personStateFields$ar_EG personStateFields =
      Translations$people$personStateFields$ar_EG._(_root);
  late final Translations$people$qualificationFields$ar_EG qualificationFields =
      Translations$people$qualificationFields$ar_EG._(_root);
  late final Translations$people$classesPersonsFields$ar_EG
  classesPersonsFields = Translations$people$classesPersonsFields$ar_EG._(
    _root,
  );
  late final Translations$people$personsGroupsFields$ar_EG personsGroupsFields =
      Translations$people$personsGroupsFields$ar_EG._(_root);
  late final Translations$people$personsHobbiesFields$ar_EG
  personsHobbiesFields = Translations$people$personsHobbiesFields$ar_EG._(
    _root,
  );
  late final Translations$people$personsServicesFields$ar_EG
  personsServicesFields = Translations$people$personsServicesFields$ar_EG._(
    _root,
  );
  late final Translations$people$personsTagsFields$ar_EG personsTagsFields =
      Translations$people$personsTagsFields$ar_EG._(_root);
  late final Translations$people$schoolFields$ar_EG schoolFields =
      Translations$people$schoolFields$ar_EG._(_root);
  late final Translations$people$shammasLevelFields$ar_EG shammasLevelFields =
      Translations$people$shammasLevelFields$ar_EG._(_root);
  late final Translations$people$tagFields$ar_EG tagFields =
      Translations$people$tagFields$ar_EG._(_root);
  late final Translations$people$workStatusFields$ar_EG workStatusFields =
      Translations$people$workStatusFields$ar_EG._(_root);
  late final Translations$people$editPersonScreen$ar_EG editPersonScreen =
      Translations$people$editPersonScreen$ar_EG._(_root);
  late final Translations$people$viewPerson$ar_EG viewPerson =
      Translations$people$viewPerson$ar_EG._(_root);
  late final Translations$people$fields$ar_EG fields =
      Translations$people$fields$ar_EG._(_root);
  late final Translations$people$answers$ar_EG answers =
      Translations$people$answers$ar_EG._(_root);
  late final Translations$people$personDetailsList$ar_EG personDetailsList =
      Translations$people$personDetailsList$ar_EG._(_root);
  late final Translations$people$personServantTiles$ar_EG personServantTiles =
      Translations$people$personServantTiles$ar_EG._(_root);
  late final Translations$people$personAffiliationsSection$ar_EG
  personAffiliationsSection =
      Translations$people$personAffiliationsSection$ar_EG._(_root);
  late final Translations$people$personContactSection$ar_EG
  personContactSection = Translations$people$personContactSection$ar_EG._(
    _root,
  );
  late final Translations$people$personEditIdentitySection$ar_EG
  personEditIdentitySection =
      Translations$people$personEditIdentitySection$ar_EG._(_root);
  late final Translations$people$personEditHouseholdSection$ar_EG
  personEditHouseholdSection =
      Translations$people$personEditHouseholdSection$ar_EG._(_root);
  late final Translations$people$personEditMembershipsSection$ar_EG
  personEditMembershipsSection =
      Translations$people$personEditMembershipsSection$ar_EG._(_root);
  late final Translations$people$membershipsSummary$ar_EG membershipsSummary =
      Translations$people$membershipsSummary$ar_EG._(_root);
  late final Translations$people$personEditHobbiesTagsAndNotesSection$ar_EG
  personEditHobbiesTagsAndNotesSection =
      Translations$people$personEditHobbiesTagsAndNotesSection$ar_EG._(_root);

  /// ar-EG: '(invalidNationalId) {برجاء إدخال رقم قومي صالح} (familyRequired) {يجب تحديد العائلة} (familyOrAddressRequired) {يجب تحديد العائلة أو العنوان} (shammasLevelRequired) {برجاء اختيار رتبة الشموسية} (cannotRemoveServicesOrGroups) {ليس لديك الصلاحية لإزالة بعض الخدمات او المجموعات} (nameRequired) {برجاء إدخال الاسم}'
  String editError({required PersonEditError error}) {
    switch (error) {
      case PersonEditError.invalidNationalId:
        return 'برجاء إدخال رقم قومي صالح';
      case PersonEditError.familyRequired:
        return 'يجب تحديد العائلة';
      case PersonEditError.familyOrAddressRequired:
        return 'يجب تحديد العائلة أو العنوان';
      case PersonEditError.shammasLevelRequired:
        return 'برجاء اختيار رتبة الشموسية';
      case PersonEditError.cannotRemoveServicesOrGroups:
        return 'ليس لديك الصلاحية لإزالة بعض الخدمات او المجموعات';
      case PersonEditError.nameRequired:
        return 'برجاء إدخال الاسم';
    }
  }

  late final Translations$people$ruleViolations$ar_EG ruleViolations =
      Translations$people$ruleViolations$ar_EG._(_root);

  /// ar-EG: '(student) {طالب} (employed) {يعمل} (unemployed) {لا يعمل} (retired) {متقاعد}'
  String workStatus({required WorkStatus status}) {
    switch (status) {
      case WorkStatus.student:
        return 'طالب';
      case WorkStatus.employed:
        return 'يعمل';
      case WorkStatus.unemployed:
        return 'لا يعمل';
      case WorkStatus.retired:
        return 'متقاعد';
    }
  }

  late final Translations$people$edit$ar_EG edit =
      Translations$people$edit$ar_EG._(_root);
  late final Translations$people$view$ar_EG view =
      Translations$people$view$ar_EG._(_root);
}

// Path: places
class Translations$places$ar_EG {
  Translations$places$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations
  late final Translations$places$addressFields$ar_EG addressFields =
      Translations$places$addressFields$ar_EG._(_root);
  late final Translations$places$areaFields$ar_EG areaFields =
      Translations$places$areaFields$ar_EG._(_root);
  late final Translations$places$districtFields$ar_EG districtFields =
      Translations$places$districtFields$ar_EG._(_root);
  late final Translations$places$areasStreetsFields$ar_EG areasStreetsFields =
      Translations$places$areasStreetsFields$ar_EG._(_root);
  late final Translations$places$storeFields$ar_EG storeFields =
      Translations$places$storeFields$ar_EG._(_root);
  late final Translations$places$streetFields$ar_EG streetFields =
      Translations$places$streetFields$ar_EG._(_root);
  late final Translations$places$placeDetails$ar_EG placeDetails =
      Translations$places$placeDetails$ar_EG._(_root);
  late final Translations$places$placeTabs$ar_EG placeTabs =
      Translations$places$placeTabs$ar_EG._(_root);
  late final Translations$places$placeUnits$ar_EG placeUnits =
      Translations$places$placeUnits$ar_EG._(_root);
  late final Translations$places$viewStore$ar_EG viewStore =
      Translations$places$viewStore$ar_EG._(_root);
  late final Translations$places$viewArea$ar_EG viewArea =
      Translations$places$viewArea$ar_EG._(_root);
  late final Translations$places$viewStreet$ar_EG viewStreet =
      Translations$places$viewStreet$ar_EG._(_root);
  late final Translations$places$placeEdit$ar_EG placeEdit =
      Translations$places$placeEdit$ar_EG._(_root);
  late final Translations$places$editStreet$ar_EG editStreet =
      Translations$places$editStreet$ar_EG._(_root);
  late final Translations$places$editStore$ar_EG editStore =
      Translations$places$editStore$ar_EG._(_root);
  late final Translations$places$addressForm$ar_EG addressForm =
      Translations$places$addressForm$ar_EG._(_root);
  late final Translations$places$addressInputs$ar_EG addressInputs =
      Translations$places$addressInputs$ar_EG._(_root);
  late final Translations$places$addressText$ar_EG addressText =
      Translations$places$addressText$ar_EG._(_root);
  late final Translations$places$addressPreview$ar_EG addressPreview =
      Translations$places$addressPreview$ar_EG._(_root);
  late final Translations$places$locationReminder$ar_EG locationReminder =
      Translations$places$locationReminder$ar_EG._(_root);
  late final Translations$places$suggestedAddress$ar_EG suggestedAddress =
      Translations$places$suggestedAddress$ar_EG._(_root);

  /// ar-EG: '(streetRequired) {يجب إدخال الشارع} (areaRequired) {يجب إدخال المنطقة} (streetNotInArea) {الشارع لا ينتمي إلى المنطقة المختارة} (streetAreaLookupFailed) {تعذر التحقق من الشارع، حاول مرة أخرى} (invalidNumber) {برجاء ادخال رقم صحيح} (nonEnglishDigits) {برجاء كتابة الأرقام بالأرقام الإنجليزية (0-9)}'
  String fieldError({required AddressFieldError error}) {
    switch (error) {
      case AddressFieldError.streetRequired:
        return 'يجب إدخال الشارع';
      case AddressFieldError.areaRequired:
        return 'يجب إدخال المنطقة';
      case AddressFieldError.streetNotInArea:
        return 'الشارع لا ينتمي إلى المنطقة المختارة';
      case AddressFieldError.streetAreaLookupFailed:
        return 'تعذر التحقق من الشارع، حاول مرة أخرى';
      case AddressFieldError.invalidNumber:
        return 'برجاء ادخال رقم صحيح';
      case AddressFieldError.nonEnglishDigits:
        return 'برجاء كتابة الأرقام بالأرقام الإنجليزية (0-9)';
    }
  }
}

// Path: settings
class Translations$settings$ar_EG {
  Translations$settings$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations
  late final Translations$settings$screen$ar_EG screen =
      Translations$settings$screen$ar_EG._(_root);
  late final Translations$settings$appearance$ar_EG appearance =
      Translations$settings$appearance$ar_EG._(_root);
  late final Translations$settings$notifications$ar_EG notifications =
      Translations$settings$notifications$ar_EG._(_root);
  late final Translations$settings$unsavedChanges$ar_EG unsavedChanges =
      Translations$settings$unsavedChanges$ar_EG._(_root);
}

// Path: underMaintenance
class Translations$underMaintenance$ar_EG {
  Translations$underMaintenance$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations
  late final Translations$underMaintenance$screen$ar_EG screen =
      Translations$underMaintenance$screen$ar_EG._(_root);
}

// Path: updateUserData
class Translations$updateUserData$ar_EG {
  Translations$updateUserData$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations
  late final Translations$updateUserData$spiritData$ar_EG spiritData =
      Translations$updateUserData$spiritData$ar_EG._(_root);
  late final Translations$updateUserData$dateField$ar_EG dateField =
      Translations$updateUserData$dateField$ar_EG._(_root);
}

// Path: updates
class Translations$updates$ar_EG {
  Translations$updates$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations
  late final Translations$updates$forceUpdate$ar_EG forceUpdate =
      Translations$updates$forceUpdate$ar_EG._(_root);
  late final Translations$updates$outdatedFeature$ar_EG outdatedFeature =
      Translations$updates$outdatedFeature$ar_EG._(_root);
  late final Translations$updates$updateBanner$ar_EG updateBanner =
      Translations$updates$updateBanner$ar_EG._(_root);
}

// Path: userManagement
class Translations$userManagement$ar_EG {
  Translations$userManagement$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations
  late final Translations$userManagement$adminOnDataFields$ar_EG
  adminOnDataFields = Translations$userManagement$adminOnDataFields$ar_EG._(
    _root,
  );
  late final Translations$userManagement$usersPermissionsRelFields$ar_EG
  usersPermissionsRelFields =
      Translations$userManagement$usersPermissionsRelFields$ar_EG._(_root);
  late final Translations$userManagement$userFields$ar_EG userFields =
      Translations$userManagement$userFields$ar_EG._(_root);
  late final Translations$userManagement$userPermissionFields$ar_EG
  userPermissionFields =
      Translations$userManagement$userPermissionFields$ar_EG._(_root);
  late final Translations$userManagement$adminGroups$ar_EG adminGroups =
      Translations$userManagement$adminGroups$ar_EG._(_root);
  late final Translations$userManagement$manageUsers$ar_EG manageUsers =
      Translations$userManagement$manageUsers$ar_EG._(_root);
  late final Translations$userManagement$editUser$ar_EG editUser =
      Translations$userManagement$editUser$ar_EG._(_root);
  late final Translations$userManagement$editUserForm$ar_EG editUserForm =
      Translations$userManagement$editUserForm$ar_EG._(_root);
  late final Translations$userManagement$identityFields$ar_EG identityFields =
      Translations$userManagement$identityFields$ar_EG._(_root);
  late final Translations$userManagement$personLinkField$ar_EG personLinkField =
      Translations$userManagement$personLinkField$ar_EG._(_root);
  late final Translations$userManagement$invitationField$ar_EG invitationField =
      Translations$userManagement$invitationField$ar_EG._(_root);
  late final Translations$userManagement$invitationExpiry$ar_EG
  invitationExpiry = Translations$userManagement$invitationExpiry$ar_EG._(
    _root,
  );
  late final Translations$userManagement$invitationCode$ar_EG invitationCode =
      Translations$userManagement$invitationCode$ar_EG._(_root);
  late final Translations$userManagement$accountCard$ar_EG accountCard =
      Translations$userManagement$accountCard$ar_EG._(_root);
  late final Translations$userManagement$accountBanner$ar_EG accountBanner =
      Translations$userManagement$accountBanner$ar_EG._(_root);

  /// ar-EG: '(claimed) {حساب مرتبط} (pendingInvitation) {دعوة بانتظار القبول} (expiredInvitation) {انتهت صلاحية الدعوة} (noAccount) {لم يسجّل حسابه بعد} (automated) {حساب آلي}'
  String accountStatus({required UserAccountStatus status}) {
    switch (status) {
      case UserAccountStatus.claimed:
        return 'حساب مرتبط';
      case UserAccountStatus.pendingInvitation:
        return 'دعوة بانتظار القبول';
      case UserAccountStatus.expiredInvitation:
        return 'انتهت صلاحية الدعوة';
      case UserAccountStatus.noAccount:
        return 'لم يسجّل حسابه بعد';
      case UserAccountStatus.automated:
        return 'حساب آلي';
    }
  }

  late final Translations$userManagement$userType$ar_EG userType =
      Translations$userManagement$userType$ar_EG._(_root);

  /// ar-EG: '(approved) {حساب مفعل} (manageAllUsers) {إدارة جميع الخدام} (onboardUsers) {إضافة حسابات الخدام} (readAllData) {رؤية جميع البيانات} (writeAllData) {تعديل جميع البيانات} (exportAllData) {تصدير جميع البيانات} (recordAllAttendance) {تسجيل الحضور لجميع المخدومين} (recordAllServantsAttendance) {تسجيل الحضور لجميع الخدام} (deleteData) {حذف البيانات} (recoverDeleted) {استرجاع المحذوفات} (changeDataChecks) {تعديل حالة اكتمال البيانات} (manageFingerprintIds) {إدارة أرقام البصمة} (appMaintenance) {صيانة التطبيق} (screenCaptureNotifications) {استلام إشعارات تصوير الشاشة}'
  String permission({required UserPermission permission}) {
    switch (permission) {
      case UserPermission.approved:
        return 'حساب مفعل';
      case UserPermission.manageAllUsers:
        return 'إدارة جميع الخدام';
      case UserPermission.onboardUsers:
        return 'إضافة حسابات الخدام';
      case UserPermission.readAllData:
        return 'رؤية جميع البيانات';
      case UserPermission.writeAllData:
        return 'تعديل جميع البيانات';
      case UserPermission.exportAllData:
        return 'تصدير جميع البيانات';
      case UserPermission.recordAllAttendance:
        return 'تسجيل الحضور لجميع المخدومين';
      case UserPermission.recordAllServantsAttendance:
        return 'تسجيل الحضور لجميع الخدام';
      case UserPermission.deleteData:
        return 'حذف البيانات';
      case UserPermission.recoverDeleted:
        return 'استرجاع المحذوفات';
      case UserPermission.changeDataChecks:
        return 'تعديل حالة اكتمال البيانات';
      case UserPermission.manageFingerprintIds:
        return 'إدارة أرقام البصمة';
      case UserPermission.appMaintenance:
        return 'صيانة التطبيق';
      case UserPermission.screenCaptureNotifications:
        return 'استلام إشعارات تصوير الشاشة';
    }
  }

  late final Translations$userManagement$permissionSection$ar_EG
  permissionSection = Translations$userManagement$permissionSection$ar_EG._(
    _root,
  );
  late final Translations$userManagement$viewUser$ar_EG viewUser =
      Translations$userManagement$viewUser$ar_EG._(_root);
  late final Translations$userManagement$adminOnDataIndicator$ar_EG
  adminOnDataIndicator =
      Translations$userManagement$adminOnDataIndicator$ar_EG._(_root);
  late final Translations$userManagement$adminOnDataWidget$ar_EG
  adminOnDataWidget = Translations$userManagement$adminOnDataWidget$ar_EG._(
    _root,
  );
  late final Translations$userManagement$adminScopePermissions$ar_EG
  adminScopePermissions =
      Translations$userManagement$adminScopePermissions$ar_EG._(_root);
  late final Translations$userManagement$adminScopeActions$ar_EG
  adminScopeActions = Translations$userManagement$adminScopeActions$ar_EG._(
    _root,
  );
  late final Translations$userManagement$adminScope$ar_EG adminScope =
      Translations$userManagement$adminScope$ar_EG._(_root);
  late final Translations$userManagement$servicePermission$ar_EG
  servicePermission = Translations$userManagement$servicePermission$ar_EG._(
    _root,
  );
  late final Translations$userManagement$serviceScopeFields$ar_EG
  serviceScopeFields = Translations$userManagement$serviceScopeFields$ar_EG._(
    _root,
  );
  late final Translations$userManagement$editAdminOnData$ar_EG editAdminOnData =
      Translations$userManagement$editAdminOnData$ar_EG._(_root);
  late final Translations$userManagement$passwordReset$ar_EG passwordReset =
      Translations$userManagement$passwordReset$ar_EG._(_root);

  /// ar-EG: '(sundaySchool) {مدارس الأحد} (churchData) {الافتقاد}'
  String homeMode({required HomeMode mode}) {
    switch (mode) {
      case HomeMode.sundaySchool:
        return 'مدارس الأحد';
      case HomeMode.churchData:
        return 'الافتقاد';
    }
  }

  late final Translations$userManagement$permissionsSet$ar_EG permissionsSet =
      Translations$userManagement$permissionsSet$ar_EG._(_root);
}

// Path: advancedSearch.screen
class Translations$advancedSearch$screen$ar_EG {
  Translations$advancedSearch$screen$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'البحث المتقدم'
  String get title => 'البحث المتقدم';

  /// ar-EG: 'بحث في '
  String get searchIn => 'بحث في ';

  /// ar-EG: 'إضافة ترتيب'
  String get addOrderBy => 'إضافة ترتيب';

  /// ar-EG: 'ترتيب حسب'
  String get sortedBy => 'ترتيب حسب';

  /// ar-EG: 'ابحث'
  String get search => 'ابحث';
}

// Path: advancedSearch.results
class Translations$advancedSearch$results$ar_EG {
  Translations$advancedSearch$results$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'النتائج'
  String get title => 'النتائج';

  /// ar-EG: '${totalCount: int} من ${typeLabel: String}'
  String count({required int totalCount, required String typeLabel}) =>
      '${totalCount} من ${typeLabel}';
}

// Path: advancedSearch.limit
class Translations$advancedSearch$limit$ar_EG {
  Translations$advancedSearch$limit$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الحد الأقصى'
  String get label => 'الحد الأقصى';

  /// ar-EG: 'إضافة حد أقصى'
  String get add => 'إضافة حد أقصى';
}

// Path: advancedSearch.birthday
class Translations$advancedSearch$birthday$ar_EG {
  Translations$advancedSearch$birthday$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'أي يوم'
  String get anyDay => 'أي يوم';
}

// Path: advancedSearch.filter
class Translations$advancedSearch$filter$ar_EG {
  Translations$advancedSearch$filter$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'بشرط'
  String get condition => 'بشرط';
}

// Path: advancedSearch.polygon
class Translations$advancedSearch$polygon$ar_EG {
  Translations$advancedSearch$polygon$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'مساحة على الخريطة'
  String get areaOnMap => 'مساحة على الخريطة';
}

// Path: advancedSearch.value
class Translations$advancedSearch$value$ar_EG {
  Translations$advancedSearch$value$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'القيمة'
  String get label => 'القيمة';

  /// ar-EG: 'الفترة'
  String get period => 'الفترة';

  /// ar-EG: 'اختيار القيم المطلوبة'
  String get chooseValues => 'اختيار القيم المطلوبة';
}

// Path: advancedSearch.operator
class Translations$advancedSearch$operator$ar_EG {
  Translations$advancedSearch$operator$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'يساوي'
  String get equals => 'يساوي';

  /// ar-EG: 'لا يساوي'
  String get notEquals => 'لا يساوي';

  /// ar-EG: 'يساوي بالضبط'
  String get equalsExactly => 'يساوي بالضبط';

  /// ar-EG: 'لا يساوي بالضبط'
  String get notEqualsExactly => 'لا يساوي بالضبط';

  /// ar-EG: 'يحتوي على'
  String get contains => 'يحتوي على';

  /// ar-EG: 'لا يحتوي على'
  String get doesNotContain => 'لا يحتوي على';

  /// ar-EG: 'يبدأ بـ'
  String get startsWith => 'يبدأ بـ';

  /// ar-EG: 'ينتهي بـ'
  String get endsWith => 'ينتهي بـ';

  /// ar-EG: 'فارغ'
  String get isEmpty => 'فارغ';

  /// ar-EG: 'ليس فارغاً'
  String get isNotEmpty => 'ليس فارغاً';

  /// ar-EG: 'في نفس اليوم'
  String get sameDay => 'في نفس اليوم';

  /// ar-EG: 'بعد'
  String get after => 'بعد';

  /// ar-EG: 'في نفس اليوم أو بعد'
  String get sameDayOrAfter => 'في نفس اليوم أو بعد';

  /// ar-EG: 'قبل'
  String get before => 'قبل';

  /// ar-EG: 'في نفس اليوم أو قبل'
  String get sameDayOrBefore => 'في نفس اليوم أو قبل';

  /// ar-EG: 'بين تاريخين'
  String get betweenDates => 'بين تاريخين';

  /// ar-EG: 'يتقاطع مع'
  String get intersects => 'يتقاطع مع';

  /// ar-EG: 'و'
  String get and => 'و';

  /// ar-EG: 'أي من'
  String get anyOf => 'أي من';

  /// ar-EG: 'ليس أي من'
  String get noneOf => 'ليس أي من';

  /// ar-EG: 'أو'
  String get or => 'أو';

  /// ar-EG: 'ليس'
  String get not => 'ليس';

  /// ar-EG: 'على بعد ${meters: double} متر من'
  String withinDistance({required double meters}) => 'على بعد ${meters} متر من';
}

// Path: advancedSearch.filters
class Translations$advancedSearch$filters$ar_EG {
  Translations$advancedSearch$filters$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'إضافة شرط ل${typeLabel: String}'
  String add({required String typeLabel}) => 'إضافة شرط ل${typeLabel}';
}

// Path: advancedSearch.arrangementSheet
class Translations$advancedSearch$arrangementSheet$ar_EG {
  Translations$advancedSearch$arrangementSheet$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'ترتيب وعرض ${typeLabel: String}'
  String title({required String typeLabel}) => 'ترتيب وعرض ${typeLabel}';

  /// ar-EG: 'إلغاء'
  String get cancel => 'إلغاء';

  /// ar-EG: 'حفظ'
  String get save => 'حفظ';
}

// Path: advancedSearch.arrangementSort
class Translations$advancedSearch$arrangementSort$ar_EG {
  Translations$advancedSearch$arrangementSort$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الترتيب'
  String get title => 'الترتيب';

  /// ar-EG: 'ترتيب العناصر في القائمة'
  String get caption => 'ترتيب العناصر في القائمة';

  /// ar-EG: 'حسب'
  String get firstSort => 'حسب';

  /// ar-EG: 'ثم حسب'
  String get nextSort => 'ثم حسب';

  /// ar-EG: 'إضافة ترتيب'
  String get add => 'إضافة ترتيب';
}

// Path: advancedSearch.arrangementSecondLine
class Translations$advancedSearch$arrangementSecondLine$ar_EG {
  Translations$advancedSearch$arrangementSecondLine$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'السطر الثاني'
  String get title => 'السطر الثاني';

  /// ar-EG: 'ما يظهر تحت اسم كل عنصر في القائمة'
  String get caption => 'ما يظهر تحت اسم كل عنصر في القائمة';

  /// ar-EG: 'حقل الترتيب'
  String get followSort => 'حقل الترتيب';

  /// ar-EG: 'حقل آخر'
  String get chooseAnother => 'حقل آخر';

  /// ar-EG: 'لا يوجد سطر ثانٍ'
  String get none => 'لا يوجد سطر ثانٍ';
}

// Path: advancedSearch.sortDirection
class Translations$advancedSearch$sortDirection$ar_EG {
  Translations$advancedSearch$sortDirection$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تصاعدي'
  String get ascending => 'تصاعدي';

  /// ar-EG: 'تنازلي'
  String get descending => 'تنازلي';
}

// Path: attendance.attendanceRecordFields
class Translations$attendance$attendanceRecordFields$ar_EG {
  Translations$attendance$attendanceRecordFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'حضور الاجتماع'
  String get title => 'حضور الاجتماع';

  /// ar-EG: 'بيانات المخدوم'
  String get person => 'بيانات المخدوم';

  /// ar-EG: 'الخادم الذي سجل'
  String get recordedByUser => 'الخادم الذي سجل';
}

// Path: attendance.failure
class Translations$attendance$failure$ar_EG {
  Translations$attendance$failure$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تعذر حفظ الحضور، حاول مرة أخرى'
  String get attendanceNotSaved => 'تعذر حفظ الحضور، حاول مرة أخرى';

  /// ar-EG: 'لا يمكن تسجيل الحضور في وقت لم يأت بعد'
  String get timeInFuture => 'لا يمكن تسجيل الحضور في وقت لم يأت بعد';

  /// ar-EG: 'تعذر حفظ التناول، حاول مرة أخرى'
  String get communionNotSaved => 'تعذر حفظ التناول، حاول مرة أخرى';

  /// ar-EG: 'تعذر تغيير إعداد تسجيل التناول، حاول مرة أخرى'
  String get communionSettingNotChanged =>
      'تعذر تغيير إعداد تسجيل التناول، حاول مرة أخرى';
}

// Path: attendance.undo
class Translations$attendance$undo$ar_EG {
  Translations$attendance$undo$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تراجع'
  String get action => 'تراجع';

  /// ar-EG: '(markedPresent) {تم تسجيل حضور ${personName: String}} (markedAbsent) {تم إلغاء حضور ${personName: String}} (kodasRecorded) {تم تسجيل تناول ${personName: String}} (kodasRemoved) {تم إلغاء تناول ${personName: String}}'
  String message({
    required AttendanceUndoableChange change,
    required String personName,
  }) {
    switch (change) {
      case AttendanceUndoableChange.markedPresent:
        return 'تم تسجيل حضور ${personName}';
      case AttendanceUndoableChange.markedAbsent:
        return 'تم إلغاء حضور ${personName}';
      case AttendanceUndoableChange.kodasRecorded:
        return 'تم تسجيل تناول ${personName}';
      case AttendanceUndoableChange.kodasRemoved:
        return 'تم إلغاء تناول ${personName}';
    }
  }
}

// Path: attendance.groupedRoster
class Translations$attendance$groupedRoster$ar_EG {
  Translations$attendance$groupedRoster$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'بدون سنة دراسية'
  String get noStudyYear => 'بدون سنة دراسية';
}

// Path: attendance.loadedView
class Translations$attendance$loadedView$ar_EG {
  Translations$attendance$loadedView$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تعذر تحميل قائمة الحضور'
  String get loadFailed => 'تعذر تحميل قائمة الحضور';

  /// ar-EG: 'إعادة المحاولة'
  String get retry => 'إعادة المحاولة';

  /// ar-EG: 'لا يوجد مخدومين'
  String get noPersons => 'لا يوجد مخدومين';
}

// Path: attendance.appBar
class Translations$attendance$appBar$ar_EG {
  Translations$attendance$appBar$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'احصائيات ${meetingName: String}'
  String analysisTitle({required String meetingName}) =>
      'احصائيات ${meetingName}';
}

// Path: attendance.overflowMenu
class Translations$attendance$overflowMenu$ar_EG {
  Translations$attendance$overflowMenu$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تسجيل التناول'
  String get recordCommunion => 'تسجيل التناول';

  /// ar-EG: 'بجانب الحضور لهذا الاجتماع'
  String get recordCommunionHint => 'بجانب الحضور لهذا الاجتماع';

  /// ar-EG: 'تقسيم حسب السنة الدراسية'
  String get groupByStudyYear => 'تقسيم حسب السنة الدراسية';

  /// ar-EG: 'ترتيب حسب'
  String get sortBy => 'ترتيب حسب';

  /// ar-EG: 'الاسم'
  String get sortByName => 'الاسم';

  /// ar-EG: 'وقت الحضور'
  String get sortByTime => 'وقت الحضور';

  /// ar-EG: 'الحضور المستمر'
  String get sortByStreak => 'الحضور المستمر';

  /// ar-EG: 'الغياب المستمر'
  String get sortByAbsenceStreak => 'الغياب المستمر';

  /// ar-EG: 'آخر وقت حضور'
  String get sortByLastAttendance => 'آخر وقت حضور';

  /// ar-EG: 'فترة المواظبة وتاريخ آخر الحضور'
  String get streakWindow => 'فترة المواظبة وتاريخ آخر الحضور';

  /// ar-EG: '${days: int} يوم'
  String days({required int days}) => '${days} يوم';

  /// ar-EG: 'احصائيات الحضور'
  String get analysis => 'احصائيات الحضور';
}

// Path: attendance.searchBar
class Translations$attendance$searchBar$ar_EG {
  Translations$attendance$searchBar$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'بحث بالاسم أو رقم الهاتف ...'
  String get hint => 'بحث بالاسم أو رقم الهاتف ...';
}

// Path: attendance.communionToggle
class Translations$attendance$communionToggle$ar_EG {
  Translations$attendance$communionToggle$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تناول'
  String get label => 'تناول';

  /// ar-EG: 'تناول ${name: String}'
  String semantics({required String name}) => 'تناول ${name}';
}

// Path: attendance.meetingPicker
class Translations$attendance$meetingPicker$ar_EG {
  Translations$attendance$meetingPicker$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تبديل الاجتماع'
  String get title => 'تبديل الاجتماع';

  /// ar-EG: 'تعذر تحميل الاجتماعات'
  String get loadFailed => 'تعذر تحميل الاجتماعات';

  /// ar-EG: 'لا توجد اجتماعات'
  String get empty => 'لا توجد اجتماعات';
}

// Path: attendance.groupHeader
class Translations$attendance$groupHeader$ar_EG {
  Translations$attendance$groupHeader$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: '${present: int} حاضر | ${absent: int} غائب | ${total: int} الكل'
  String counts({
    required int present,
    required int absent,
    required int total,
  }) => '${present} حاضر | ${absent} غائب | ${total} الكل';
}

// Path: attendance.personCard
class Translations$attendance$personCard$ar_EG {
  Translations$attendance$personCard$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'حضور'
  String get label => 'حضور';

  /// ar-EG: 'حضور ${name: String}'
  String semantics({required String name}) => 'حضور ${name}';
}

// Path: attendance.trackRecord
class Translations$attendance$trackRecord$ar_EG {
  Translations$attendance$trackRecord$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'غياب ${count: int} مرة'
  String absence({required int count}) => 'غياب ${count} مرة';

  /// ar-EG: 'اليوم'
  String get today => 'اليوم';

  /// ar-EG: 'أمس'
  String get yesterday => 'أمس';

  /// ar-EG: 'منذ ${days: int} يوم'
  String daysAgo({required int days}) => 'منذ ${days} يوم';

  /// ar-EG: 'منذ ${weeks: int} أسبوع'
  String weeksAgo({required int weeks}) => 'منذ ${weeks} أسبوع';
}

// Path: auth.loading
class Translations$auth$loading$ar_EG {
  Translations$auth$loading$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'جاري التحميل...'
  String get loading => 'جاري التحميل...';

  /// ar-EG: 'خطأ في تسجيل الدخول'
  String get error => 'خطأ في تسجيل الدخول';
}

// Path: auth.login
class Translations$auth$login$ar_EG {
  Translations$auth$login$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'كنيسة السيدة العذراء مريم'
  String get churchTitle => 'كنيسة السيدة العذراء مريم';

  /// ar-EG: 'قم بتسجيل الدخول أو إنشاء حساب'
  String get prompt => 'قم بتسجيل الدخول أو إنشاء حساب';

  /// ar-EG: 'تسجيل الدخول'
  String get signIn => 'تسجيل الدخول';

  /// ar-EG: 'إنشاء حساب جديد'
  String get signUp => 'إنشاء حساب جديد';

  /// ar-EG: 'ليس لديك حساب؟'
  String get noAccount => 'ليس لديك حساب؟';

  /// ar-EG: 'لديك حساب بالفعل؟'
  String get haveAccount => 'لديك حساب بالفعل؟';

  /// ar-EG: 'إنشاء حساب جديد'
  String get switchToSignUp => 'إنشاء حساب جديد';

  /// ar-EG: 'تسجيل الدخول'
  String get switchToSignIn => 'تسجيل الدخول';

  /// ar-EG: 'البريد الإلكتروني'
  String get email => 'البريد الإلكتروني';

  /// ar-EG: 'البريد الإلكتروني لا يمكن أن يكون فارغاً'
  String get emailEmpty => 'البريد الإلكتروني لا يمكن أن يكون فارغاً';

  /// ar-EG: 'البريد الإلكتروني غير صالح'
  String get emailInvalid => 'البريد الإلكتروني غير صالح';

  /// ar-EG: 'كلمة المرور'
  String get password => 'كلمة المرور';

  /// ar-EG: 'كلمة المرور لا يمكن أن تكون فارغة'
  String get passwordEmpty => 'كلمة المرور لا يمكن أن تكون فارغة';

  /// ar-EG: 'نسيت كلمة المرور؟'
  String get forgotPassword => 'نسيت كلمة المرور؟';

  /// ar-EG: 'تأكيد كلمة المرور'
  String get confirmPassword => 'تأكيد كلمة المرور';

  /// ar-EG: 'كلمتا المرور غير متطابقتين'
  String get passwordsDiffer => 'كلمتا المرور غير متطابقتين';

  /// ar-EG: 'الحساب مسجل بالفعل. قم بتسجيل الدخول'
  String get accountExists => 'الحساب مسجل بالفعل. قم بتسجيل الدخول';

  /// ar-EG: 'كلمة سر أو بريد إلكتروني غير صحيح'
  String get incorrectCredentials => 'كلمة سر أو بريد إلكتروني غير صحيح';

  /// ar-EG: 'كلمة السر ضعيفة. برجاء اختيار كلمة سر أقوى'
  String get weakPassword => 'كلمة السر ضعيفة. برجاء اختيار كلمة سر أقوى';

  /// ar-EG: 'محاولات كثيرة. برجاء المحاولة مرة أخرى بعد قليل'
  String get tooManyAttempts =>
      'محاولات كثيرة. برجاء المحاولة مرة أخرى بعد قليل';

  /// ar-EG: 'تعذر الاتصال بالخادم. تأكد من اتصالك بالإنترنت'
  String get network => 'تعذر الاتصال بالخادم. تأكد من اتصالك بالإنترنت';

  /// ar-EG: 'تعذر تسجيل الدخول. برجاء المحاولة مرة أخرى.'
  String get signInFailed => 'تعذر تسجيل الدخول. برجاء المحاولة مرة أخرى.';

  /// ar-EG: 'تعذر إنشاء الحساب. برجاء المحاولة مرة أخرى.'
  String get signUpFailed => 'تعذر إنشاء الحساب. برجاء المحاولة مرة أخرى.';

  /// ar-EG: 'حدث خطأ غير متوقع. برجاء المحاولة مرة أخرى.'
  String get unexpected => 'حدث خطأ غير متوقع. برجاء المحاولة مرة أخرى.';
}

// Path: auth.agreement
class Translations$auth$agreement$ar_EG {
  Translations$auth$agreement$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'بإنشائك حساب فإنك توافق على '
  String get prefix => 'بإنشائك حساب فإنك توافق على ';

  /// ar-EG: 'شروط الاستخدام'
  String get terms => 'شروط الاستخدام';

  /// ar-EG: ' و'
  String get and => ' و';

  /// ar-EG: 'سياسة الخصوصية'
  String get privacy => 'سياسة الخصوصية';
}

// Path: auth.newPassword
class Translations$auth$newPassword$ar_EG {
  Translations$auth$newPassword$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'كلمة المرور'
  String get label => 'كلمة المرور';

  /// ar-EG: 'تحتوي على أرقام (0-9)'
  String get digits => 'تحتوي على أرقام (0-9)';

  /// ar-EG: 'تحتوي على حروف كبيرة (A-Z)'
  String get uppercase => 'تحتوي على حروف كبيرة (A-Z)';

  /// ar-EG: 'تحتوي على حروف صغيرة (a-z)'
  String get lowercase => 'تحتوي على حروف صغيرة (a-z)';

  /// ar-EG: 'تتكون من على الأقل ${count: int} حروف'
  String minLength({required int count}) => 'تتكون من على الأقل ${count} حروف';

  /// ar-EG: 'قوية'
  String get strong => 'قوية';

  /// ar-EG: 'متوسطة'
  String get medium => 'متوسطة';

  /// ar-EG: 'ضعيفة'
  String get weak => 'ضعيفة';

  /// ar-EG: 'ضعيفة جداً'
  String get veryWeak => 'ضعيفة جداً';

  /// ar-EG: 'يجب ادخال كلمة المرور'
  String get required => 'يجب ادخال كلمة المرور';

  /// ar-EG: 'يجب على كلمة المرور أن: ${reasons: String}'
  String mustSatisfy({required String reasons}) =>
      'يجب على كلمة المرور أن:\n${reasons}';

  /// ar-EG: 'لا تحتوي على اسم المستخدم'
  String get notContainUsername => 'لا تحتوي على اسم المستخدم';

  /// ar-EG: 'تحتوي على رموز (^ \$ * . [ ] { } ( ) ? " ! @ # % & / \\ , > < ' : ; | _ ~ `)'
  String get symbols =>
      'تحتوي على رموز (^ \$ * . [ ] { } ( ) ? " ! @ # % & / \\ , > < \' : ; | _ ~ `)';
}

// Path: auth.emailVerification
class Translations$auth$emailVerification$ar_EG {
  Translations$auth$emailVerification$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'التحقق من البريد الإلكتروني'
  String get title => 'التحقق من البريد الإلكتروني';

  /// ar-EG: 'بريدك الإلكتروني'
  String get yourEmail => 'بريدك الإلكتروني';

  /// ar-EG: 'تم إرسال رسالة إلى ${email: String} افتحها واضغط على الرابط، ثم ارجع للتطبيق واضغط على تأكيد البريد الإلكتروني'
  String sent({required String email}) =>
      'تم إرسال رسالة إلى ${email} \nافتحها واضغط على الرابط، ثم ارجع للتطبيق واضغط على تأكيد البريد الإلكتروني';

  /// ar-EG: 'لا تنس التحقق من الرسائل غير المرغوب فيها (Spam/Junk)'
  String get checkSpam =>
      'لا تنس التحقق من الرسائل غير المرغوب فيها (Spam/Junk)';

  /// ar-EG: 'تمام! ضغطت على الرابط'
  String get confirm => 'تمام! ضغطت على الرابط';

  /// ar-EG: 'إعادة إرسال رسالة التحقق'
  String get resend => 'إعادة إرسال رسالة التحقق';

  /// ar-EG: 'تم إعادة إرسال رسالة التحقق'
  String get resent => 'تم إعادة إرسال رسالة التحقق';

  /// ar-EG: 'إذا كان لديك كود دعوة، يمكنك تفعيل الحساب الآن'
  String get haveInvitation => 'إذا كان لديك كود دعوة، يمكنك تفعيل الحساب الآن';
}

// Path: auth.forgotPassword
class Translations$auth$forgotPassword$ar_EG {
  Translations$auth$forgotPassword$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'نسيت كلمة المرور'
  String get title => 'نسيت كلمة المرور';

  /// ar-EG: 'سيتم إرسال لينك لتغيير كلمة المرور على بريدك الإلكتروني المسجل بالتطبيق'
  String get explanation =>
      'سيتم إرسال لينك لتغيير كلمة المرور على بريدك الإلكتروني المسجل بالتطبيق';

  /// ar-EG: 'البريد الإلكتروني'
  String get email => 'البريد الإلكتروني';

  /// ar-EG: 'البريد الإلكتروني لا يمكن أن يكون فارغاً'
  String get emailEmpty => 'البريد الإلكتروني لا يمكن أن يكون فارغاً';

  /// ar-EG: 'البريد الإلكتروني غير صالح'
  String get emailInvalid => 'البريد الإلكتروني غير صالح';

  /// ar-EG: 'إرسال'
  String get send => 'إرسال';

  /// ar-EG: 'إذا كان ${email: String} مسجلاً بالفعل في التطبيق، سيتم إرسال لينك لتغيير كلمة المرور على بريدك الإلكتروني'
  String sent({required String email}) =>
      'إذا كان ${email} مسجلاً بالفعل في التطبيق، سيتم إرسال لينك لتغيير كلمة المرور على بريدك الإلكتروني';

  /// ar-EG: 'رجوع'
  String get back => 'رجوع';
}

// Path: auth.unapproved
class Translations$auth$unapproved$ar_EG {
  Translations$auth$unapproved$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'في انتظار الموافقة'
  String get title => 'في انتظار الموافقة';

  /// ar-EG: 'أو قم بإدخال كود الدعوة لتفعيل حسابك'
  String get orInvitation => 'أو قم بإدخال كود الدعوة لتفعيل حسابك';

  /// ar-EG: 'يجب ان يتم الموافقة على دخولك للبيانات من قبل أحد المشرفين أو المسؤلين في البرنامج'
  String get explanation =>
      'يجب ان يتم الموافقة على دخولك للبيانات من قبل أحد المشرفين أو المسؤلين في البرنامج';
}

// Path: auth.invitationCode
class Translations$auth$invitationCode$ar_EG {
  Translations$auth$invitationCode$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'كود الدعوة'
  String get label => 'كود الدعوة';

  /// ar-EG: 'يمكنك أن تسأل أحد المشرفين ليعطيك كود دعوة'
  String get helper => 'يمكنك أن تسأل أحد المشرفين ليعطيك كود دعوة';

  /// ar-EG: 'برجاء إدخال كود الدخول لتفعيل حسابك'
  String get required => 'برجاء إدخال كود الدخول لتفعيل حسابك';

  /// ar-EG: 'تفعيل الحساب بالكود'
  String get apply => 'تفعيل الحساب بالكود';
}

// Path: auth.signOut
class Translations$auth$signOut$ar_EG {
  Translations$auth$signOut$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تسجيل الخروج'
  String get label => 'تسجيل الخروج';
}

// Path: auth.passwordField
class Translations$auth$passwordField$ar_EG {
  Translations$auth$passwordField$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'كلمة السر'
  String get label => 'كلمة السر';

  /// ar-EG: 'برجاء ادخال كلمة السر'
  String get required => 'برجاء ادخال كلمة السر';
}

// Path: bulkActions.messageFields
class Translations$bulkActions$messageFields$ar_EG {
  Translations$bulkActions$messageFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الاسم الأول'
  String get firstName => 'الاسم الأول';
}

// Path: bulkActions.actionLabels
class Translations$bulkActions$actionLabels$ar_EG {
  Translations$bulkActions$actionLabels$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'رسالة نصية'
  String get sms => 'رسالة نصية';

  /// ar-EG: 'رسالة واتساب'
  String get whatsapp => 'رسالة واتساب';
}

// Path: bulkActions.selectionBar
class Translations$bulkActions$selectionBar$ar_EG {
  Translations$bulkActions$selectionBar$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الغاء التحديد'
  String get clearSelectionTooltip => 'الغاء التحديد';
}

// Path: bulkActions.whatsappChannel
class Translations$bulkActions$whatsappChannel$ar_EG {
  Translations$bulkActions$whatsappChannel$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'افتح المحادثة'
  String get openChat => 'افتح المحادثة';

  /// ar-EG: 'تعذّر فتح واتساب'
  String get openFailedTitle => 'تعذّر فتح واتساب';

  /// ar-EG: 'قد يكون واتساب غير مثبّت على الجهاز، أو الرقم غير مسجّل عليه.'
  String get openFailedReason =>
      'قد يكون واتساب غير مثبّت على الجهاز، أو الرقم غير مسجّل عليه.';
}

// Path: bulkActions.smsChannel
class Translations$bulkActions$smsChannel$ar_EG {
  Translations$bulkActions$smsChannel$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'افتح الرسالة'
  String get openChat => 'افتح الرسالة';

  /// ar-EG: 'تعذّر فتح الرسائل'
  String get openFailedTitle => 'تعذّر فتح الرسائل';

  /// ar-EG: 'لم نجد تطبيقًا للرسائل على هذا الجهاز، أو الرقم غير صالح.'
  String get openFailedReason =>
      'لم نجد تطبيقًا للرسائل على هذا الجهاز، أو الرقم غير صالح.';

  /// ar-EG: 'أرسلها رسالة نصية'
  String get sendInstead => 'أرسلها رسالة نصية';

  /// ar-EG: 'برسالة نصية'
  String get reachedBy => 'برسالة نصية';

  /// ar-EG: 'أرسل رسالة نصية لـ${count: wholeNumber}'
  String retry({required num count}) =>
      'أرسل رسالة نصية لـ${_root.$meta.types['wholeNumber']!.format(count)}';
}

// Path: bulkActions.runAppBar
class Translations$bulkActions$runAppBar$ar_EG {
  Translations$bulkActions$runAppBar$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'إلغاء'
  String get cancel => 'إلغاء';
}

// Path: bulkActions.compose
class Translations$bulkActions$compose$ar_EG {
  Translations$bulkActions$compose$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'كل سنة وانت طيب يا ${firstName: String} 🎂'
  String defaultMessage({required String firstName}) =>
      'كل سنة وانت طيب يا ${firstName} 🎂';

  /// ar-EG: 'الرسالة للجميع'
  String get messageForAll => 'الرسالة للجميع';

  /// ar-EG: 'معاينة لأول مخدوم: ${name: String}'
  String previewForFirst({required String name}) =>
      'معاينة لأول مخدوم: ${name}';

  /// ar-EG: 'ستُفتح محادثة مع ${withPhone: wholeNumber} من ${total: wholeNumber}'
  String willOpenChats({required num withPhone, required num total}) =>
      'ستُفتح محادثة مع ${_root.$meta.types['wholeNumber']!.format(withPhone)} من ${_root.$meta.types['wholeNumber']!.format(total)}';

  /// ar-EG: 'افتح المحادثة التالية تلقائيًا'
  String get autoOpenNext => 'افتح المحادثة التالية تلقائيًا';

  /// ar-EG: '(zero) {${count: wholeNumber} مخدومين} (one) {مخدوم واحد} (two) {مخدومَين} (few) {${count: wholeNumber} مخدومين} (many) {${count: wholeNumber} مخدومًا} (other) {${count: wholeNumber} مخدوم}'
  String people({required num count}) =>
      (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
        count,
        zero: '${_root.$meta.types['wholeNumber']!.format(count)} مخدومين',
        one: 'مخدوم واحد',
        two: 'مخدومَين',
        few: '${_root.$meta.types['wholeNumber']!.format(count)} مخدومين',
        many: '${_root.$meta.types['wholeNumber']!.format(count)} مخدومًا',
        other: '${_root.$meta.types['wholeNumber']!.format(count)} مخدوم',
      );

  /// ar-EG: '(one) {مخدوم واحد بدون رقم هاتف — ستجده في الملخص لتضيف رقمه} (two) {مخدومان بدون رقم هاتف — ستجدهما في الملخص لتضيف رقميهما} (few) {${count: wholeNumber} مخدومين بدون رقم هاتف — ستجدهم في الملخص لتضيف أرقامهم} (many) {${count: wholeNumber} مخدومًا بدون رقم هاتف — ستجدهم في الملخص لتضيف أرقامهم} (other) {${count: wholeNumber} مخدوم بدون رقم هاتف — ستجدهم في الملخص لتضيف أرقامهم}'
  String withoutPhoneInSummary({
    required num count,
  }) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
    count,
    one: 'مخدوم واحد بدون رقم هاتف — ستجده في الملخص لتضيف رقمه',
    two: 'مخدومان بدون رقم هاتف — ستجدهما في الملخص لتضيف رقميهما',
    few:
        '${_root.$meta.types['wholeNumber']!.format(count)} مخدومين بدون رقم هاتف — ستجدهم في الملخص لتضيف أرقامهم',
    many:
        '${_root.$meta.types['wholeNumber']!.format(count)} مخدومًا بدون رقم هاتف — ستجدهم في الملخص لتضيف أرقامهم',
    other:
        '${_root.$meta.types['wholeNumber']!.format(count)} مخدوم بدون رقم هاتف — ستجدهم في الملخص لتضيف أرقامهم',
  );

  /// ar-EG: '(one) {هذا المخدوم بدون رقم هاتف — أضف رقمه من صفحته أولًا} (two) {المخدومان بدون رقم هاتف — أضف رقميهما من صفحتيهما أولًا} (other) {لا يوجد رقم هاتف لأيٍّ منهم — أضف أرقامهم من صفحاتهم أولًا}'
  String withoutPhoneAddFirst({required num count}) =>
      (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
        count,
        one: 'هذا المخدوم بدون رقم هاتف — أضف رقمه من صفحته أولًا',
        two: 'المخدومان بدون رقم هاتف — أضف رقميهما من صفحتيهما أولًا',
        other: 'لا يوجد رقم هاتف لأيٍّ منهم — أضف أرقامهم من صفحاتهم أولًا',
      );

  /// ar-EG: 'ابدأ مع (zero) {${count: wholeNumber} مخدومين} (one) {مخدوم واحد} (two) {مخدومَين} (few) {${count: wholeNumber} مخدومين} (many) {${count: wholeNumber} مخدومًا} (other) {${count: wholeNumber} مخدوم}'
  String start({required num count}) =>
      'ابدأ مع ${_root.bulkActions.compose.people(count: count)}';

  /// ar-EG: 'بعد (one) {ثانية واحدة} (two) {ثانيتين} (few) {${seconds: wholeNumber} ثوانٍ} (other) {${seconds: wholeNumber} ثانية} من رجوعك، ويمكنك إلغاؤها أو تغيير هذا أثناء الإرسال'
  String autoOpenNextHint({required num seconds}) =>
      'بعد ${_root.bulkActions.delay(seconds: seconds)} من رجوعك، ويمكنك إلغاؤها أو تغيير هذا أثناء الإرسال';
}

// Path: bulkActions.queue
class Translations$bulkActions$queue$ar_EG {
  Translations$bulkActions$queue$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'إيقاف'
  String get stop => 'إيقاف';

  /// ar-EG: 'افتح التالية تلقائيًا عند رجوعي'
  String get autoOpenNext => 'افتح التالية تلقائيًا عند رجوعي';

  /// ar-EG: 'التالي: '
  String get upNextPrefix => 'التالي: ';

  /// ar-EG: '، '
  String get namesSeparator => '، ';

  /// ar-EG: '(one) {آخر} (two) {آخران} (few) {${count: wholeNumber} آخرين} (other) {${count: wholeNumber} آخر}'
  String others({required num count}) =>
      (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
        count,
        one: 'آخر',
        two: 'آخران',
        few: '${_root.$meta.types['wholeNumber']!.format(count)} آخرين',
        other: '${_root.$meta.types['wholeNumber']!.format(count)} آخر',
      );

  /// ar-EG: '${names: String} و(one) {آخر} (two) {آخران} (few) {${count: wholeNumber} آخرين} (other) {${count: wholeNumber} آخر}'
  String namesAndOthers({required String names, required num count}) =>
      '${names} و${_root.bulkActions.queue.others(count: count)}';
}

// Path: bulkActions.loadFailure
class Translations$bulkActions$loadFailure$ar_EG {
  Translations$bulkActions$loadFailure$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تعذّر تحميل أرقام الهواتف'
  String get title => 'تعذّر تحميل أرقام الهواتف';

  /// ar-EG: 'تأكد من اتصالك بالإنترنت ثم حاول مرة أخرى. لم تُفتح أي محادثة بعد.'
  String get description =>
      'تأكد من اتصالك بالإنترنت ثم حاول مرة أخرى. لم تُفتح أي محادثة بعد.';

  /// ar-EG: 'إعادة المحاولة'
  String get retry => 'إعادة المحاولة';
}

// Path: bulkActions.loading
class Translations$bulkActions$loading$ar_EG {
  Translations$bulkActions$loading$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'نجمع أرقام الهواتف…'
  String get title => 'نجمع أرقام الهواتف…';

  /// ar-EG: 'أرقام المخدومين وأسرهم، لنعرف إلى من نرسل'
  String get subtitle => 'أرقام المخدومين وأسرهم، لنعرف إلى من نرسل';
}

// Path: bulkActions.summary
class Translations$bulkActions$summary$ar_EG {
  Translations$bulkActions$summary$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تخطّيتهم'
  String get skippedTitle => 'تخطّيتهم';

  /// ar-EG: 'لم يصلهم الدور'
  String get remainingTitle => 'لم يصلهم الدور';

  /// ar-EG: 'استأنف مع ${count: wholeNumber}'
  String resume({required num count}) =>
      'استأنف مع ${_root.$meta.types['wholeNumber']!.format(count)}';

  /// ar-EG: 'بدون رقم هاتف'
  String get withoutPhoneTitle => 'بدون رقم هاتف';

  /// ar-EG: 'أضف رقمًا'
  String get addPhone => 'أضف رقمًا';

  /// ar-EG: 'أُرسلت'
  String get sentTitle => 'أُرسلت';

  /// ar-EG: 'لم تُرسل'
  String get markNotSent => 'لم تُرسل';

  /// ar-EG: 'إنهاء'
  String get finish => 'إنهاء';
}

// Path: bulkActions.notSentGroup
class Translations$bulkActions$notSentGroup$ar_EG {
  Translations$bulkActions$notSentGroup$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'لم تُرسل أو تعذّر الفتح'
  String get title => 'لم تُرسل أو تعذّر الفتح';
}

// Path: bulkActions.summaryHeader
class Translations$bulkActions$summaryHeader$ar_EG {
  Translations$bulkActions$summaryHeader$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'توقّف الإرسال'
  String get stopped => 'توقّف الإرسال';

  /// ar-EG: 'انتهى الإرسال'
  String get finished => 'انتهى الإرسال';

  /// ar-EG: 'فُتحت المحادثات مع الجميع ولم تصحّح أيًّا منها.'
  String get allOpenedNoneCorrected =>
      'فُتحت المحادثات مع الجميع ولم تصحّح أيًّا منها.';

  /// ar-EG: 'بقي '
  String get remainingPrefix => 'بقي ';

  /// ar-EG: 'مررتَ على الجميع. بقي '
  String get passedEveryonePrefix => 'مررتَ على الجميع. بقي ';

  /// ar-EG: '(one) { لم تُرسل له بعد — راجعه بالأسفل.} (two) { لم تُرسل لهما بعد — راجعهما بالأسفل.} (other) { لم تُرسل لهم بعد — راجعهم بالأسفل.}'
  String notSentYetTail({required num count}) =>
      (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
        count,
        one: ' لم تُرسل له بعد — راجعه بالأسفل.',
        two: ' لم تُرسل لهما بعد — راجعهما بالأسفل.',
        other: ' لم تُرسل لهم بعد — راجعهم بالأسفل.',
      );

  /// ar-EG: '(one) { لم تُرسل له — تابعه بالأسفل.} (two) { لم تُرسل لهما — تابعهما بالأسفل.} (other) { لم تُرسل لهم — تابعهم بالأسفل.}'
  String notSentTail({required num count}) =>
      (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
        count,
        one: ' لم تُرسل له — تابعه بالأسفل.',
        two: ' لم تُرسل لهما — تابعهما بالأسفل.',
        other: ' لم تُرسل لهم — تابعهم بالأسفل.',
      );

  /// ar-EG: '${unreached: wholeNumber} من ${total: wholeNumber}'
  String unreachedOfTotal({required num unreached, required num total}) =>
      '${_root.$meta.types['wholeNumber']!.format(unreached)} من ${_root.$meta.types['wholeNumber']!.format(total)}';

  /// ar-EG: '${count: wholeNumber} (one) {لديه رقم} (two) {لديهما رقم} (other) {لديهم رقم} · ${withoutPhone: wholeNumber} بدون رقم'
  String phoneCounts({required num count, required num withoutPhone}) =>
      '${_root.$meta.types['wholeNumber']!.format(count)} ${_root.bulkActions.haveAPhone(count: count)} · ${_root.$meta.types['wholeNumber']!.format(withoutPhone)} بدون رقم';
}

// Path: bulkActions.foldIndicator
class Translations$bulkActions$foldIndicator$ar_EG {
  Translations$bulkActions$foldIndicator$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'عرض وتصحيح'
  String get showAndFix => 'عرض وتصحيح';
}

// Path: bulkActions.currentRecipient
class Translations$bulkActions$currentRecipient$ar_EG {
  Translations$bulkActions$currentRecipient$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'فُتحت المحادثة'
  String get chatOpened => 'فُتحت المحادثة';
}

// Path: bulkActions.queueBottomBar
class Translations$bulkActions$queueBottomBar$ar_EG {
  Translations$bulkActions$queueBottomBar$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'هل أرسلتَ الرسالة إلى ${firstName: String}؟'
  String sentQuestion({required String firstName}) =>
      'هل أرسلتَ الرسالة إلى ${firstName}؟';

  /// ar-EG: 'أعد المحاولة'
  String get retry => 'أعد المحاولة';

  /// ar-EG: 'تخطَّ'
  String get skip => 'تخطَّ';

  /// ar-EG: 'أُرسلت، التالي'
  String get confirmSent => 'أُرسلت، التالي';

  /// ar-EG: 'لم تُرسل'
  String get markNotSent => 'لم تُرسل';
}

// Path: bulkActions.countdown
class Translations$bulkActions$countdown$ar_EG {
  Translations$bulkActions$countdown$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'ستُفتح محادثة ${firstName: String}'
  String willOpenChat({required String firstName}) =>
      'ستُفتح محادثة ${firstName}';

  /// ar-EG: 'إلغاء'
  String get cancel => 'إلغاء';

  /// ar-EG: 'تلقائيًا بعد (one) {ثانية واحدة} (two) {ثانيتين} (few) {${seconds: wholeNumber} ثوانٍ} (other) {${seconds: wholeNumber} ثانية}'
  String automaticallyAfter({required num seconds}) =>
      'تلقائيًا بعد ${_root.bulkActions.delay(seconds: seconds)}';
}

// Path: bulkActions.openFailedNotice
class Translations$bulkActions$openFailedNotice$ar_EG {
  Translations$bulkActions$openFailedNotice$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: '${reason: String} سنسجّله «تعذّر الفتح» حتى لو تخطيته.'
  String reasonWithConsequence({required String reason}) =>
      '${reason} سنسجّله «تعذّر الفتح» حتى لو تخطيته.';
}

// Path: bulkActions.passProgress
class Translations$bulkActions$passProgress$ar_EG {
  Translations$bulkActions$passProgress$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'استئناف'
  String get resumed => 'استئناف';

  /// ar-EG: 'من ${count: wholeNumber} (one) {لديه رقم} (two) {لديهما رقم} (other) {لديهم رقم}'
  String passSize({required num count}) =>
      'من ${_root.$meta.types['wholeNumber']!.format(count)} ${_root.bulkActions.haveAPhone(count: count)}';
}

// Path: bulkActions.messageEditor
class Translations$bulkActions$messageEditor$ar_EG {
  Translations$bulkActions$messageEditor$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'رسالة ${firstName: String} فقط'
  String fieldLabel({required String firstName}) => 'رسالة ${firstName} فقط';

  /// ar-EG: 'عُدّلت لـ${firstName: String} فقط — المس للتعديل'
  String customizedHint({required String firstName}) =>
      'عُدّلت لـ${firstName} فقط — المس للتعديل';

  /// ar-EG: 'المس الرسالة لتعديلها لهذا المخدوم فقط'
  String get hint => 'المس الرسالة لتعديلها لهذا المخدوم فقط';
}

// Path: bulkActions.phoneSheet
class Translations$bulkActions$phoneSheet$ar_EG {
  Translations$bulkActions$phoneSheet$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'إلى أي رقم نرسل لـ${firstName: String}؟'
  String question({required String firstName}) =>
      'إلى أي رقم نرسل لـ${firstName}؟';

  /// ar-EG: 'أرقامه'
  String get ownHeading => 'أرقامه';

  /// ar-EG: 'أسرته'
  String get familyHeading => 'أسرته';
}

// Path: bulkActions.phoneTile
class Translations$bulkActions$phoneTile$ar_EG {
  Translations$bulkActions$phoneTile$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'لم يُفتح'
  String get openFailed => 'لم يُفتح';

  /// ar-EG: 'جرّب رقمًا آخر'
  String get tryAnother => 'جرّب رقمًا آخر';

  /// ar-EG: '${index: wholeNumber} من ${total: wholeNumber}'
  String position({required num index, required num total}) =>
      '${_root.$meta.types['wholeNumber']!.format(index)} من ${_root.$meta.types['wholeNumber']!.format(total)}';
}

// Path: contacts.phoneBook
class Translations$contacts$phoneBook$ar_EG {
  Translations$contacts$phoneBook$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'أرقام التواصل'
  String get title => 'أرقام التواصل';

  /// ar-EG: 'لا توجد أرقام هاتف'
  String get empty => 'لا توجد أرقام هاتف';

  /// ar-EG: 'أرقام الأسرة'
  String get familySection => 'أرقام الأسرة';

  /// ar-EG: 'رقم الهاتف'
  String get defaultLabel => 'رقم الهاتف';

  /// ar-EG: '(أساسي)'
  String get mainSuffix => '(أساسي)';

  /// ar-EG: 'رقم الهاتف (${role: String})'
  String familyRoleLabel({required String role}) => 'رقم الهاتف (${role})';
}

// Path: contacts.labelText
class Translations$contacts$labelText$ar_EG {
  Translations$contacts$labelText$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'رقم الهاتف'
  String get defaultLabel => 'رقم الهاتف';

  /// ar-EG: 'رقم الهاتف (${role: String})'
  String roleLabel({required String role}) => 'رقم الهاتف (${role})';
}

// Path: contacts.labelPicker
class Translations$contacts$labelPicker$ar_EG {
  Translations$contacts$labelPicker$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'رقم الهاتف'
  String get plainItem => 'رقم الهاتف';

  /// ar-EG: 'اسم آخر...'
  String get customItem => 'اسم آخر...';

  /// ar-EG: 'تغيير اسم الرقم'
  String get changeTooltip => 'تغيير اسم الرقم';
}

// Path: contacts.error
class Translations$contacts$error$ar_EG {
  Translations$contacts$error$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'برجاء ادخال رقم هاتف صالح'
  String get invalidPhone => 'برجاء ادخال رقم هاتف صالح';

  /// ar-EG: 'هذا الرقم مضاف بالفعل'
  String get duplicatePhone => 'هذا الرقم مضاف بالفعل';

  /// ar-EG: 'يجب تحديد العائلة أو عنوانها لحفظ أرقام الأسرة'
  String get roleNeedsFamily =>
      'يجب تحديد العائلة أو عنوانها لحفظ أرقام الأسرة';
}

// Path: contacts.phoneField
class Translations$contacts$phoneField$ar_EG {
  Translations$contacts$phoneField$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'أساسي'
  String get mainChip => 'أساسي';

  /// ar-EG: 'مثال: 01234...'
  String get hint => 'مثال: 01234...';

  /// ar-EG: 'حذف الرقم'
  String get removeTooltip => 'حذف الرقم';
}

// Path: contacts.editor
class Translations$contacts$editor$ar_EG {
  Translations$contacts$editor$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'أرقام الهاتف'
  String get personTitle => 'أرقام الهاتف';

  /// ar-EG: 'أرقام الأسرة'
  String get familyTitle => 'أرقام الأسرة';

  /// ar-EG: 'أضف رقم المخدوم وأرقام والديه'
  String get personEmptyHint => 'أضف رقم المخدوم وأرقام والديه';

  /// ar-EG: 'أضف أرقام الأب والأم وباقي مسؤولي الأسرة'
  String get familyEmptyHint => 'أضف أرقام الأب والأم وباقي مسؤولي الأسرة';

  /// ar-EG: 'رقم جديد'
  String get addNumber => 'رقم جديد';

  /// ar-EG: 'رقم للأسرة'
  String get addFamilyNumberFromPerson => 'رقم للأسرة';

  /// ar-EG: 'إضافة رقم'
  String get addFamilyNumber => 'إضافة رقم';

  /// ar-EG: 'استيراد من جهات الاتصال'
  String get importFromContacts => 'استيراد من جهات الاتصال';
}

// Path: contacts.importDialog
class Translations$contacts$importDialog$ar_EG {
  Translations$contacts$importDialog$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'اختيار العناصر'
  String get title => 'اختيار العناصر';

  /// ar-EG: 'الاسم'
  String get name => 'الاسم';

  /// ar-EG: 'تم'
  String get done => 'تم';
}

// Path: contacts.nameDialog
class Translations$contacts$nameDialog$ar_EG {
  Translations$contacts$nameDialog$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'اسم الهاتف'
  String get title => 'اسم الهاتف';

  /// ar-EG: 'مثال: رقم المنزل'
  String get hint => 'مثال: رقم المنزل';

  /// ar-EG: 'برجاء ادخال اسم رقم الهاتف'
  String get nameRequired => 'برجاء ادخال اسم رقم الهاتف';

  /// ar-EG: 'لا يجب ادخال رقم الهاتف هنا'
  String get mustNotBePhoneNumber => 'لا يجب ادخال رقم الهاتف هنا';

  /// ar-EG: 'حذف'
  String get delete => 'حذف';

  /// ar-EG: 'حفظ'
  String get save => 'حفظ';
}

// Path: contacts.propertyWidget
class Translations$contacts$propertyWidget$ar_EG {
  Translations$contacts$propertyWidget$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'اجراء مكالمة'
  String get call => 'اجراء مكالمة';

  /// ar-EG: 'اضافة الى جهات الاتصال'
  String get addToContacts => 'اضافة الى جهات الاتصال';

  /// ar-EG: 'ارسال رسالة (واتساب)'
  String get whatsapp => 'ارسال رسالة (واتساب)';

  /// ar-EG: 'بيانات غير كاملة'
  String get incompleteData => 'بيانات غير كاملة';
}

// Path: core.connectivity
class Translations$core$connectivity$ar_EG {
  Translations$core$connectivity$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تم استرجاع الاتصال بالانترنت'
  String get restored => 'تم استرجاع الاتصال بالانترنت';

  /// ar-EG: 'لا يوجد اتصال بالانترنت!'
  String get lost => 'لا يوجد اتصال بالانترنت!';
}

// Path: core.error
class Translations$core$error$ar_EG {
  Translations$core$error$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'حدث خطأ'
  String get title => 'حدث خطأ';

  /// ar-EG: 'حدث خطأ: ${summary: DiagnosticsNode}'
  String titleWithSummary({required DiagnosticsNode summary}) =>
      'حدث خطأ:\n${summary}';

  /// ar-EG: 'حسنًا'
  String get dismiss => 'حسنًا';
}

// Path: core.splash
class Translations$core$splash$ar_EG {
  Translations$core$splash$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'جاري التحميل...'
  String get loading => 'جاري التحميل...';
}

// Path: core.confirmationDialog
class Translations$core$confirmationDialog$ar_EG {
  Translations$core$confirmationDialog$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'إلغاء'
  String get cancel => 'إلغاء';
}

// Path: core.searchField
class Translations$core$searchField$ar_EG {
  Translations$core$searchField$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'بحث ...'
  String get hint => 'بحث ...';
}

// Path: core.elapsedTime
class Translations$core$elapsedTime$ar_EG {
  Translations$core$elapsedTime$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الآن'
  String get now => 'الآن';
}

// Path: core.about
class Translations$core$about$ar_EG {
  Translations$core$about$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'كنيسة السيدة العذراء مريم'
  String get appName => 'كنيسة السيدة العذراء مريم';

  /// ar-EG: 'جميع الحقوق محفوظة © 2022-2025'
  String get rights => 'جميع الحقوق محفوظة © 2022-2025';

  /// ar-EG: 'التطبيق مفتوح المصدر ومتاح على ${sourceLink(GitHub)} تحت ترخيص Apache License 2.0'
  TextSpan openSource({required InlineSpanBuilder sourceLink}) => TextSpan(
    children: [
      const TextSpan(text: 'التطبيق مفتوح المصدر ومتاح على '),
      sourceLink('GitHub'),
      const TextSpan(text: ' تحت ترخيص Apache License 2.0'),
    ],
  );

  /// ar-EG: '${termsLink(شروط الاستخدام)} • ${privacyLink(سياسة الخصوصية)}'
  TextSpan legal({
    required InlineSpanBuilder termsLink,
    required InlineSpanBuilder privacyLink,
  }) => TextSpan(
    children: [
      termsLink('شروط الاستخدام'),
      const TextSpan(text: ' • '),
      privacyLink('سياسة الخصوصية'),
    ],
  );
}

// Path: core.formattedValue
class Translations$core$formattedValue$ar_EG {
  Translations$core$formattedValue$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'غير محدد'
  String get unknown => 'غير محدد';

  /// ar-EG: 'نعم'
  String get yes => 'نعم';

  /// ar-EG: 'لا'
  String get no => 'لا';
}

// Path: dataAnalysis.aggregateDataFields
class Translations$dataAnalysis$aggregateDataFields$ar_EG {
  Translations$dataAnalysis$aggregateDataFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الإحصائيات'
  String get title => 'الإحصائيات';

  /// ar-EG: 'العدد'
  String get count => 'العدد';

  /// ar-EG: 'أقصى'
  String get max => 'أقصى';

  /// ar-EG: 'أدنى'
  String get min => 'أدنى';
}

// Path: dataAnalysis.lastTime
class Translations$dataAnalysis$lastTime$ar_EG {
  Translations$dataAnalysis$lastTime$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'أخر حضور قداس'
  String get kodas => 'أخر حضور قداس';

  /// ar-EG: 'أخر اعتراف'
  String get confession => 'أخر اعتراف';

  /// ar-EG: 'أخر مكالمة'
  String get calls => 'أخر مكالمة';

  /// ar-EG: 'أخر افتقاد'
  String get visits => 'أخر افتقاد';

  /// ar-EG: 'أخر تحديث للبيانات'
  String get edits => 'أخر تحديث للبيانات';
}

// Path: dataAnalysis.classes
class Translations$dataAnalysis$classes$ar_EG {
  Translations$dataAnalysis$classes$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'غير محدد'
  String get unspecified => 'غير محدد';
}

// Path: dataAnalysis.meetingsScreen
class Translations$dataAnalysis$meetingsScreen$ar_EG {
  Translations$dataAnalysis$meetingsScreen$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تقسيم البيانات:'
  String get splitBy => 'تقسيم البيانات:';

  /// ar-EG: 'تعذر تحميل الاحصائيات: ${error: Object}'
  String loadFailed({required Object error}) =>
      'تعذر تحميل الاحصائيات: ${error}';

  /// ar-EG: 'إعادة المحاولة'
  String get retry => 'إعادة المحاولة';
}

// Path: dataAnalysis.personScreen
class Translations$dataAnalysis$personScreen$ar_EG {
  Translations$dataAnalysis$personScreen$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تحليل الحضور ل${name: String}'
  String title({required String name}) => 'تحليل الحضور ل${name}';
}

// Path: dataAnalysis.userScreen
class Translations$dataAnalysis$userScreen$ar_EG {
  Translations$dataAnalysis$userScreen$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تحليل الحضور ل${name: String}'
  String title({required String name}) => 'تحليل الحضور ل${name}';

  /// ar-EG: 'لا يوجد مخدوم مرتبط بهذا المستخدم'
  String get noPerson => 'لا يوجد مخدوم مرتبط بهذا المستخدم';
}

// Path: dataAnalysis.errorView
class Translations$dataAnalysis$errorView$ar_EG {
  Translations$dataAnalysis$errorView$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تعذر تحميل تحليل الحضور: ${error: Object}'
  String loadFailed({required Object error}) =>
      'تعذر تحميل تحليل الحضور: ${error}';

  /// ar-EG: 'إعادة المحاولة'
  String get retry => 'إعادة المحاولة';
}

// Path: dataAnalysis.scaffold
class Translations$dataAnalysis$scaffold$ar_EG {
  Translations$dataAnalysis$scaffold$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تحديث البيانات'
  String get refresh => 'تحديث البيانات';
}

// Path: dataAnalysis.rangeSelector
class Translations$dataAnalysis$rangeSelector$ar_EG {
  Translations$dataAnalysis$rangeSelector$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تحليل الحضور خلال الفترة'
  String get title => 'تحليل الحضور خلال الفترة';

  /// ar-EG: '${start: String} إلى ${end: String}'
  String subtitle({required String start, required String end}) =>
      '${start}\nإلى ${end}';

  /// ar-EG: 'اليوم'
  String get today => 'اليوم';

  /// ar-EG: 'الشهر الماضي'
  String get pastMonth => 'الشهر الماضي';

  /// ar-EG: 'الـ٣ شهور الماضية'
  String get pastQuarter => 'الـ٣ شهور الماضية';

  /// ar-EG: 'العام الماضي'
  String get pastYear => 'العام الماضي';

  /// ar-EG: 'فترة مخصصة'
  String get custom => 'فترة مخصصة';
}

// Path: dataAnalysis.empty
class Translations$dataAnalysis$empty$ar_EG {
  Translations$dataAnalysis$empty$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'لا يوجد سجل حضور خلال هذه الفترة'
  String get noAttendanceInPeriod => 'لا يوجد سجل حضور خلال هذه الفترة';
}

// Path: dataAnalysis.meetingKpis
class Translations$dataAnalysis$meetingKpis$ar_EG {
  Translations$dataAnalysis$meetingKpis$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'متوسط الحضور'
  String get average => 'متوسط الحضور';

  /// ar-EG: 'عدد مرات الانعقاد'
  String get heldCount => 'عدد مرات الانعقاد';

  /// ar-EG: 'آخر انعقاد'
  String get latest => 'آخر انعقاد';

  /// ar-EG: 'أعلى حضور (${granularity: String})'
  String bestAttendance({required String granularity}) =>
      'أعلى حضور (${granularity})';
}

// Path: dataAnalysis.meetingsView
class Translations$dataAnalysis$meetingsView$ar_EG {
  Translations$dataAnalysis$meetingsView$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تفاصيل حسب الاجتماعات'
  String get breakdownTitle => 'تفاصيل حسب الاجتماعات';
}

// Path: dataAnalysis.singleDayView
class Translations$dataAnalysis$singleDayView$ar_EG {
  Translations$dataAnalysis$singleDayView$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تفاصيل حسب الاجتماعات'
  String get breakdownTitle => 'تفاصيل حسب الاجتماعات';
}

// Path: dataAnalysis.meetingsFilter
class Translations$dataAnalysis$meetingsFilter$ar_EG {
  Translations$dataAnalysis$meetingsFilter$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الاجتماعات (${selected: int}/${total: int})'
  String chip({required int selected, required int total}) =>
      'الاجتماعات (${selected}/${total})';

  /// ar-EG: 'الاجتماعات'
  String get title => 'الاجتماعات';

  /// ar-EG: 'لا يوجد اجتماعات'
  String get empty => 'لا يوجد اجتماعات';

  /// ar-EG: 'تطبيق'
  String get apply => 'تطبيق';
}

// Path: dataAnalysis.analysisChart
class Translations$dataAnalysis$analysisChart$ar_EG {
  Translations$dataAnalysis$analysisChart$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'لا يوجد سجل'
  String get noRecords => 'لا يوجد سجل';

  /// ar-EG: 'الاجمالي'
  String get total => 'الاجمالي';
}

// Path: dataAnalysis.personSection
class Translations$dataAnalysis$personSection$ar_EG {
  Translations$dataAnalysis$personSection$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'لم يتم اختيار اجتماعات للتحليل'
  String get noMeetingsSelected => 'لم يتم اختيار اجتماعات للتحليل';
}

// Path: dataAnalysis.personView
class Translations$dataAnalysis$personView$ar_EG {
  Translations$dataAnalysis$personView$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'لا يوجد اجتماعات لعرض حضورها'
  String get noMeetings => 'لا يوجد اجتماعات لعرض حضورها';
}

// Path: dataAnalysis.calendar
class Translations$dataAnalysis$calendar$ar_EG {
  Translations$dataAnalysis$calendar$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'شهر'
  String get month => 'شهر';
}

// Path: dataAnalysis.attendanceCard
class Translations$dataAnalysis$attendanceCard$ar_EG {
  Translations$dataAnalysis$attendanceCard$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: '${name: String} (كخادم)'
  String asServant({required String name}) => '${name} (كخادم)';

  /// ar-EG: 'لا يوجد سجل'
  String get noRecords => 'لا يوجد سجل';

  /// ar-EG: 'نسبة الحضور'
  String get rate => 'نسبة الحضور';

  /// ar-EG: 'حضر ${attended: int} من ${held: int} يوم'
  String attended({required int attended, required int held}) =>
      'حضر ${attended} من ${held} يوم';

  /// ar-EG: 'غياب متواصل'
  String get absenceStreak => 'غياب متواصل';

  /// ar-EG: 'المواظبة الحالية'
  String get currentStreak => 'المواظبة الحالية';

  /// ar-EG: 'أطول مواظبة'
  String get longestStreak => 'أطول مواظبة';

  /// ar-EG: 'آخر حضور'
  String get lastAttended => 'آخر حضور';

  /// ar-EG: 'لم يحضر'
  String get neverAttended => 'لم يحضر';

  /// ar-EG: 'من ${start: String} إلى ${end: String}'
  String range({required String start, required String end}) =>
      'من ${start} إلى ${end}';

  /// ar-EG: 'منذ ${date: String}'
  String since({required String date}) => 'منذ ${date}';
}

// Path: dataAnalysis.singleDayKpis
class Translations$dataAnalysis$singleDayKpis$ar_EG {
  Translations$dataAnalysis$singleDayKpis$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'نسبة الحضور'
  String get rate => 'نسبة الحضور';

  /// ar-EG: 'إجمالي الحضور'
  String get total => 'إجمالي الحضور';

  /// ar-EG: 'من أصل ${count: int}'
  String outOf({required int count}) => 'من أصل ${count}';

  /// ar-EG: 'أعلى فصل حضورًا'
  String get topClass => 'أعلى فصل حضورًا';

  /// ar-EG: 'أقل فصل حضورًا'
  String get lowestClass => 'أقل فصل حضورًا';
}

// Path: dataChecks.dataCheckFields
class Translations$dataChecks$dataCheckFields$ar_EG {
  Translations$dataChecks$dataCheckFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'اكتمال البيانات'
  String get title => 'اكتمال البيانات';

  /// ar-EG: 'نسبة اكتمال البيانات'
  String get completenessPercent => 'نسبة اكتمال البيانات';

  /// ar-EG: 'البيانات مكتملة'
  String get isComplete => 'البيانات مكتملة';

  /// ar-EG: 'بيانات العائلة مكتملة'
  String get familyCheck => 'بيانات العائلة مكتملة';

  /// ar-EG: 'العنوان مكتمل'
  String get addressCheck => 'العنوان مكتمل';

  /// ar-EG: 'تعديل يدوي'
  String get userOverride => 'تعديل يدوي';

  /// ar-EG: 'العائلة'
  String get familyId => 'العائلة';
}

// Path: dataChecks.completeness
class Translations$dataChecks$completeness$ar_EG {
  Translations$dataChecks$completeness$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'اكتمال البيانات: ${percent: int}٪'
  String incomplete({required int percent}) => 'اكتمال البيانات: ${percent}٪';
}

// Path: dataChecks.overrideErrors
class Translations$dataChecks$overrideErrors$ar_EG {
  Translations$dataChecks$overrideErrors$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'لا تملك صلاحية تعديل حالة هذه العائلة'
  String get notPermitted => 'لا تملك صلاحية تعديل حالة هذه العائلة';

  /// ar-EG: 'تعذر حفظ التعديل، حاول مرة أخرى'
  String get saveFailed => 'تعذر حفظ التعديل، حاول مرة أخرى';
}

// Path: dataChecks.detailRow
class Translations$dataChecks$detailRow$ar_EG {
  Translations$dataChecks$detailRow$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'اجتاز الفحص'
  String get passed => 'اجتاز الفحص';

  /// ar-EG: 'لم يجتز الفحص'
  String get failed => 'لم يجتز الفحص';
}

// Path: dataChecks.overrideSelector
class Translations$dataChecks$overrideSelector$ar_EG {
  Translations$dataChecks$overrideSelector$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تعديل يدوي'
  String get title => 'تعديل يدوي';

  /// ar-EG: 'تجاوز نتيجة التحقق التلقائي'
  String get explanation => 'تجاوز نتيجة التحقق التلقائي';
}

// Path: dataChecks.reportDialog
class Translations$dataChecks$reportDialog$ar_EG {
  Translations$dataChecks$reportDialog$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تقرير اكتمال البيانات'
  String get title => 'تقرير اكتمال البيانات';

  /// ar-EG: 'التفاصيل الكاملة'
  String get fullDetails => 'التفاصيل الكاملة';

  /// ar-EG: 'إغلاق'
  String get close => 'إغلاق';
}

// Path: dataChecks.reportHeader
class Translations$dataChecks$reportHeader$ar_EG {
  Translations$dataChecks$reportHeader$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'حسب التحقق التلقائي'
  String get automaticSource => 'حسب التحقق التلقائي';

  /// ar-EG: 'تم تعديلها يدويًا'
  String get manualSource => 'تم تعديلها يدويًا';

  /// ar-EG: 'اجتاز ${passed: int} من ${total: int} فحوصات'
  String passedSummary({required int passed, required int total}) =>
      'اجتاز ${passed} من ${total} فحوصات';
}

// Path: dataExport.savedFiles
class Translations$dataExport$savedFiles$ar_EG {
  Translations$dataExport$savedFiles$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'ملفات التصدير المحفوظة'
  String get title => 'ملفات التصدير المحفوظة';

  /// ar-EG: 'اضغط على ملف لفتحه، أو اضغط على بدء عملية تصدير جديدة'
  String get hint => 'اضغط على ملف لفتحه، أو اضغط على بدء عملية تصدير جديدة';

  /// ar-EG: 'بدء عملية تصدير جديدة'
  String get startNewExportButton => 'بدء عملية تصدير جديدة';

  /// ar-EG: 'لا توجد ملفات تصدير محفوظة'
  String get emptyTitle => 'لا توجد ملفات تصدير محفوظة';

  /// ar-EG: 'عند إكمال التصدير يُحفظ الملف هنا ويمكنك فتحه لاحقًا من نفس الشاشة.'
  String get emptyDescription =>
      'عند إكمال التصدير يُحفظ الملف هنا ويمكنك فتحه لاحقًا من نفس الشاشة.';

  /// ar-EG: 'بدء تصدير جديد'
  String get emptyStartNewExportButton => 'بدء تصدير جديد';
}

// Path: dataExport.selection
class Translations$dataExport$selection$ar_EG {
  Translations$dataExport$selection$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تصدير البيانات'
  String get title => 'تصدير البيانات';

  /// ar-EG: 'المناطق'
  String get areasTab => 'المناطق';

  /// ar-EG: 'الخدمات'
  String get servicesTab => 'الخدمات';

  /// ar-EG: 'الفصول'
  String get classesTab => 'الفصول';

  /// ar-EG: 'المجموعات'
  String get groupsTab => 'المجموعات';

  /// ar-EG: 'بدء التصدير'
  String get startExportButton => 'بدء التصدير';
}

// Path: dataExport.notice
class Translations$dataExport$notice$ar_EG {
  Translations$dataExport$notice$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'اختر عنصرًا واحدًا على الأقل للمتابعة'
  String get emptySelection => 'اختر عنصرًا واحدًا على الأقل للمتابعة';
}

// Path: dataExport.inProgress
class Translations$dataExport$inProgress$ar_EG {
  Translations$dataExport$inProgress$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'جاري تجهيز ملف التصدير...'
  String get preparingTitle => 'جاري تجهيز ملف التصدير...';

  /// ar-EG: 'جاري تحميل الملف'
  String get downloadingTitle => 'جاري تحميل الملف';

  /// ar-EG: 'قد يستغرق ذلك بضع دقائق حسب حجم البيانات المحددة'
  String get durationHint => 'قد يستغرق ذلك بضع دقائق حسب حجم البيانات المحددة';

  List<String> get ponderingStatements => [
    'نرتّب البيانات داخل ملف الإكسيل...',
    'نجهّز الأعمدة والصفوف لتكون القراءة أسهل...',
    'نجمع البيانات المحددة قبل إنشاء الملف...',
    'نراجع محتوى التصدير قبل حفظ الملف...',
    'نعالج البيانات التي اخترتها...',
    'نُجهّز الملف للتنزيل...',
    'نحوّل البيانات إلى تنسيق التصدير...',
    'ما زلنا نعمل في الخلفية...',
    'شكرًا لصبرك، العملية مستمرة...',
    'نضع اللمسات الأخيرة على الملف...',
    'تقريبًا انتهينا، لا تغلق التطبيق...',
  ];
}

// Path: dataExport.completed
class Translations$dataExport$completed$ar_EG {
  Translations$dataExport$completed$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تم تصدير البيانات بنجاح'
  String get title => 'تم تصدير البيانات بنجاح';

  /// ar-EG: 'فتح الملف'
  String get openFileButton => 'فتح الملف';

  /// ar-EG: 'العودة لقائمة الملفات المحفوظة'
  String get backToSavedFilesButton => 'العودة لقائمة الملفات المحفوظة';
}

// Path: downloadApp.downloadAppScreen
class Translations$downloadApp$downloadAppScreen$ar_EG {
  Translations$downloadApp$downloadAppScreen$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تنزيل التطبيق'
  String get title => 'تنزيل التطبيق';

  /// ar-EG: 'تنزيل التطبيق لنظام Android'
  String get downloadAndroid => 'تنزيل التطبيق لنظام Android';

  /// ar-EG: 'تنزيل التطبيق لنظام iOS (.ipa)'
  String get downloadIos => 'تنزيل التطبيق لنظام iOS (.ipa)';

  /// ar-EG: 'لا يمكن تحميل الرابط في الوقت الحالي يرجى المحاولة لاحقا'
  String get linkFailed =>
      'لا يمكن تحميل الرابط في الوقت الحالي\nيرجى المحاولة لاحقا';

  /// ar-EG: 'جار التنزيل'
  String get downloading => 'جار التنزيل';

  /// ar-EG: 'جاري تحميل الرابط'
  String get loadingLink => 'جاري تحميل الرابط';
}

// Path: entityKit.editObject
class Translations$entityKit$editObject$ar_EG {
  Translations$entityKit$editObject$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الاسم'
  String get name => 'الاسم';

  /// ar-EG: 'حفظ'
  String get save => 'حفظ';

  /// ar-EG: 'حذف'
  String get delete => 'حذف';

  /// ar-EG: 'تم الحذف بنجاح'
  String get deleted => 'تم الحذف بنجاح';

  /// ar-EG: 'تم النقل'
  String get movedOutOfSight => 'تم النقل';

  /// ar-EG: 'تم بنجاح'
  String get saved => 'تم بنجاح';

  /// ar-EG: 'تم الحفظ لكن تعذر رفع الصورة'
  String get savedButPhotoFailed => 'تم الحفظ لكن تعذر رفع الصورة';
}

// Path: entityKit.saveProgress
class Translations$entityKit$saveProgress$ar_EG {
  Translations$entityKit$saveProgress$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'جار رفع الصورة ...'
  String get uploadingPhoto => 'جار رفع الصورة ...';

  /// ar-EG: 'جار الحذف ...'
  String get deleting => 'جار الحذف ...';

  /// ar-EG: 'جار الحفظ ...'
  String get saving => 'جار الحفظ ...';
}

// Path: entityKit.discardChangesDialog
class Translations$entityKit$discardChangesDialog$ar_EG {
  Translations$entityKit$discardChangesDialog$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'هل تريد تجاهل التغييرات؟'
  String get title => 'هل تريد تجاهل التغييرات؟';

  /// ar-EG: 'التغييرات التي لم يتم حفظها سيتم فقدانها.'
  String get explanation => 'التغييرات التي لم يتم حفظها سيتم فقدانها.';

  /// ar-EG: 'تجاهل'
  String get confirm => 'تجاهل';

  /// ar-EG: 'متابعة التعديل'
  String get cancel => 'متابعة التعديل';
}

// Path: entityKit.deleteConfirmationDialog
class Translations$entityKit$deleteConfirmationDialog$ar_EG {
  Translations$entityKit$deleteConfirmationDialog$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'هل تريد حذف ${objectName: String}؟'
  String title({required String objectName}) => 'هل تريد حذف ${objectName}؟';

  /// ar-EG: 'لا يمكن التراجع عن الحذف.'
  String get explanation => 'لا يمكن التراجع عن الحذف.';

  /// ar-EG: 'حذف'
  String get confirm => 'حذف';
}

// Path: entityKit.moveOutOfSightDialog
class Translations$entityKit$moveOutOfSightDialog$ar_EG {
  Translations$entityKit$moveOutOfSightDialog$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'لن تتمكن من رؤية البيانات بعد الحفظ'
  String get title => 'لن تتمكن من رؤية البيانات بعد الحفظ';

  /// ar-EG: 'بعد الحفظ ستصبح هذه البيانات خارج المناطق والخدمات التي تتابعها، ولن تتمكن من رؤيتها أو تعديلها.'
  String get explanation =>
      'بعد الحفظ ستصبح هذه البيانات خارج المناطق والخدمات التي تتابعها، ولن تتمكن من رؤيتها أو تعديلها.';

  /// ar-EG: 'حفظ'
  String get confirm => 'حفظ';
}

// Path: entityKit.imagePicker
class Translations$entityKit$imagePicker$ar_EG {
  Translations$entityKit$imagePicker$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الكاميرا'
  String get camera => 'الكاميرا';

  /// ar-EG: 'من المعرض'
  String get gallery => 'من المعرض';

  /// ar-EG: 'هل تريد حذف الصورة؟'
  String get deletePhotoQuestion => 'هل تريد حذف الصورة؟';

  /// ar-EG: 'لا'
  String get no => 'لا';

  /// ar-EG: 'نعم'
  String get yes => 'نعم';

  /// ar-EG: 'حذف الصورة'
  String get deletePhotoTooltip => 'حذف الصورة';

  /// ar-EG: 'قص الصورة'
  String get cropTitle => 'قص الصورة';
}

// Path: entityKit.copiableProperty
class Translations$entityKit$copiableProperty$ar_EG {
  Translations$entityKit$copiableProperty$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'نسخ'
  String get copyTooltip => 'نسخ';

  /// ar-EG: 'بيانات غير كاملة'
  String get incompleteData => 'بيانات غير كاملة';
}

// Path: entityKit.selectAllOrNone
class Translations$entityKit$selectAllOrNone$ar_EG {
  Translations$entityKit$selectAllOrNone$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تحديد لا شئ'
  String get selectNone => 'تحديد لا شئ';

  /// ar-EG: 'تحديد الكل'
  String get selectAll => 'تحديد الكل';
}

// Path: entityKit.viewableObjectList
class Translations$entityKit$viewableObjectList$ar_EG {
  Translations$entityKit$viewableObjectList$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'لا يوجد بيانات'
  String get empty => 'لا يوجد بيانات';
}

// Path: entityKit.genderField
class Translations$entityKit$genderField$ar_EG {
  Translations$entityKit$genderField$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'النوع'
  String get label => 'النوع';

  /// ar-EG: 'ذكر'
  String get male => 'ذكر';

  /// ar-EG: 'أنثى'
  String get female => 'أنثى';

  /// ar-EG: 'غير معين'
  String get any => 'غير معين';
}

// Path: entityKit.colorField
class Translations$entityKit$colorField$ar_EG {
  Translations$entityKit$colorField$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'اللون'
  String get label => 'اللون';

  /// ar-EG: 'حذف اللون'
  String get clearTooltip => 'حذف اللون';
}

// Path: entityKit.colorPicker
class Translations$entityKit$colorPicker$ar_EG {
  Translations$entityKit$colorPicker$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'اختيار اللون'
  String get title => 'اختيار اللون';

  /// ar-EG: 'درجة اللون ١'
  String get shade => 'درجة اللون ١';

  /// ar-EG: 'درجة اللون ٢'
  String get tonalShade => 'درجة اللون ٢';

  /// ar-EG: 'ألوان جاهزة'
  String get presets => 'ألوان جاهزة';

  /// ar-EG: 'متقدم'
  String get advanced => 'متقدم';
}

// Path: entityKit.dateFields
class Translations$entityKit$dateFields$ar_EG {
  Translations$entityKit$dateFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'حذف التاريخ'
  String get clearTooltip => 'حذف التاريخ';

  /// ar-EG: 'من'
  String get rangeFrom => 'من';

  /// ar-EG: 'إلى'
  String get rangeTo => 'إلى';
}

// Path: entityKit.objectSelection
class Translations$entityKit$objectSelection$ar_EG {
  Translations$entityKit$objectSelection$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'اختيار ${label: String}'
  String choose({required String label}) => 'اختيار ${label}';

  /// ar-EG: 'إضافة ${name: String}'
  String add({required String name}) => 'إضافة ${name}';

  /// ar-EG: 'تم'
  String get done => 'تم';

  /// ar-EG: 'حذف القيمة'
  String get clearTooltip => 'حذف القيمة';
}

// Path: entityKit.requiredField
class Translations$entityKit$requiredField$ar_EG {
  Translations$entityKit$requiredField$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'هذا الحقل مطلوب'
  String get message => 'هذا الحقل مطلوب';

  /// ar-EG: 'برجاء ادخال ${label: String}'
  String enterMissing({required String label}) => 'برجاء ادخال ${label}';

  /// ar-EG: 'برجاء اختيار ${label: String}'
  String chooseMissing({required String label}) => 'برجاء اختيار ${label}';
}

// Path: entityKit.showMore
class Translations$entityKit$showMore$ar_EG {
  Translations$entityKit$showMore$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'اظهار المزيد'
  String get title => 'اظهار المزيد';
}

// Path: families.churchFields
class Translations$families$churchFields$ar_EG {
  Translations$families$churchFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الكنائس'
  String get title => 'الكنائس';

  /// ar-EG: 'الاسم'
  String get name => 'الاسم';
}

// Path: families.familyFields
class Translations$families$familyFields$ar_EG {
  Translations$families$familyFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'العائلات'
  String get title => 'العائلات';

  /// ar-EG: 'الاسم'
  String get name => 'الاسم';

  /// ar-EG: 'تفاصيل العنوان'
  String get address => 'تفاصيل العنوان';

  /// ar-EG: 'الحالة الاجتماعية'
  String get status => 'الحالة الاجتماعية';

  /// ar-EG: 'تاريخ الزواج'
  String get marriageDate => 'تاريخ الزواج';

  /// ar-EG: 'اسم الزوج المتوفي'
  String get deceasedSpouseName => 'اسم الزوج المتوفي';

  /// ar-EG: 'الكنيسة'
  String get church => 'الكنيسة';

  /// ar-EG: 'ملاحظات'
  String get notes => 'ملاحظات';

  /// ar-EG: 'اللون'
  String get color => 'اللون';

  /// ar-EG: 'أخر تحديث للصورة'
  String get photoUpdatedAt => 'أخر تحديث للصورة';

  /// ar-EG: 'أخر تحديث البيانات'
  String get lastEdit => 'أخر تحديث البيانات';

  /// ar-EG: 'أخر افتقاد'
  String get lastVisit => 'أخر افتقاد';

  /// ar-EG: 'آخر افتقاد للأب الكاهن'
  String get lastFatherVisit => 'آخر افتقاد للأب الكاهن';

  /// ar-EG: 'اكتمال البيانات'
  String get dataCheck => 'اكتمال البيانات';

  /// ar-EG: 'الموقع'
  String get geolocation => 'الموقع';
}

// Path: families.martialStatusFields
class Translations$families$martialStatusFields$ar_EG {
  Translations$families$martialStatusFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الحالات الاجتماعية'
  String get title => 'الحالات الاجتماعية';
}

// Path: families.personTypeFields
class Translations$families$personTypeFields$ar_EG {
  Translations$families$personTypeFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'نوع الفرد في العائلة'
  String get title => 'نوع الفرد في العائلة';

  /// ar-EG: 'الاسم'
  String get name => 'الاسم';

  /// ar-EG: 'الترتيب'
  String get order => 'الترتيب';

  /// ar-EG: 'مسؤول عن العائلة'
  String get isFamilyAdmin => 'مسؤول عن العائلة';

  /// ar-EG: 'مخفي'
  String get isHidden => 'مخفي';
}

// Path: families.familiesFamiliesFields
class Translations$families$familiesFamiliesFields$ar_EG {
  Translations$families$familiesFamiliesFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'العائلات'
  String get title => 'العائلات';
}

// Path: families.edit
class Translations$families$edit$ar_EG {
  Translations$families$edit$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تم نقل العائلة'
  String get movedOutOfSight => 'تم نقل العائلة';
}

// Path: families.view
class Translations$families$view$ar_EG {
  Translations$families$view$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'المخدومين'
  String get personsTab => 'المخدومين';

  /// ar-EG: 'الأبناء'
  String get childrenTab => 'الأبناء';

  /// ar-EG: 'الأباء'
  String get parentsTab => 'الأباء';

  /// ar-EG: 'المتاجر'
  String get storesTab => 'المتاجر';

  /// ar-EG: 'لم يتم العثور على العائلة'
  String get notFound => 'لم يتم العثور على العائلة';

  /// ar-EG: 'تعديل'
  String get editTooltip => 'تعديل';

  /// ar-EG: 'مخدوم'
  String get personUnit => 'مخدوم';

  /// ar-EG: 'أبناء'
  String get childrenUnit => 'أبناء';

  /// ar-EG: 'أباء'
  String get parentsUnit => 'أباء';

  /// ar-EG: 'متجر'
  String get storeUnit => 'متجر';
}

// Path: families.formFields
class Translations$families$formFields$ar_EG {
  Translations$families$formFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'اسم المتوفي/ـة'
  String get deceasedSpouseName => 'اسم المتوفي/ـة';

  /// ar-EG: 'أخر افتقاد للأب الكاهن'
  String get lastFatherVisit => 'أخر افتقاد للأب الكاهن';
}

// Path: families.editFields
class Translations$families$editFields$ar_EG {
  Translations$families$editFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'عائلات الأب والأم'
  String get parentFamilies => 'عائلات الأب والأم';

  /// ar-EG: 'عائلات الأبناء'
  String get childrenFamilies => 'عائلات الأبناء';
}

// Path: families.details
class Translations$families$details$ar_EG {
  Translations$families$details$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'المنطقة'
  String get area => 'المنطقة';

  /// ar-EG: 'الشارع'
  String get street => 'الشارع';

  /// ar-EG: 'أخر تحديث للبيانات'
  String get lastDataUpdate => 'أخر تحديث للبيانات';
}

// Path: families.location
class Translations$families$location$ar_EG {
  Translations$families$location$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'العنوان والموقع'
  String get title => 'العنوان والموقع';

  /// ar-EG: 'إظهار على الخريطة'
  String get showOnMap => 'إظهار على الخريطة';
}

// Path: fingerprintAttendance.lastSync
class Translations$fingerprintAttendance$lastSync$ar_EG {
  Translations$fingerprintAttendance$lastSync$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'جارٍ معرفة وقت آخر مزامنة للبصمة'
  String get loadingDetails => 'جارٍ معرفة وقت آخر مزامنة للبصمة';

  /// ar-EG: 'لا مزامنة بعد'
  String get neverText => 'لا مزامنة بعد';

  /// ar-EG: 'لم تتم مزامنة البصمة حتى الآن'
  String get neverDetails => 'لم تتم مزامنة البصمة حتى الآن';

  /// ar-EG: 'آخر مزامنة للبصمة: ${time: String}'
  String knownDetails({required String time}) => 'آخر مزامنة للبصمة: ${time}';

  /// ar-EG: 'تعذر معرفة وقت آخر مزامنة للبصمة'
  String get unavailableDetails => 'تعذر معرفة وقت آخر مزامنة للبصمة';
}

// Path: fingerprintAttendance.idTile
class Translations$fingerprintAttendance$idTile$ar_EG {
  Translations$fingerprintAttendance$idTile$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'بواسطة ${name: String} • ${addedOn: String}'
  String addedBy({required String name, required String addedOn}) =>
      'بواسطة ${name} • ${addedOn}';

  /// ar-EG: 'حذف الرقم'
  String get removeTooltip => 'حذف الرقم';
}

// Path: fingerprintAttendance.idsButton
class Translations$fingerprintAttendance$idsButton$ar_EG {
  Translations$fingerprintAttendance$idsButton$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'بصمة الحضور'
  String get tooltip => 'بصمة الحضور';
}

// Path: fingerprintAttendance.idsSheet
class Translations$fingerprintAttendance$idsSheet$ar_EG {
  Translations$fingerprintAttendance$idsSheet$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'بصمة الحضور'
  String get title => 'بصمة الحضور';

  /// ar-EG: 'أرقام ${personName: String} على جهاز البصمة'
  String subtitle({required String personName}) =>
      'أرقام ${personName} على جهاز البصمة';

  /// ar-EG: 'تعذر تحميل أرقام البصمة'
  String get loadErrorTitle => 'تعذر تحميل أرقام البصمة';

  /// ar-EG: 'تأكد من الاتصال بالإنترنت ثم افتح الصفحة مرة أخرى'
  String get loadErrorDetail =>
      'تأكد من الاتصال بالإنترنت ثم افتح الصفحة مرة أخرى';

  /// ar-EG: 'لا يوجد رقم بصمة بعد'
  String get emptyTitle => 'لا يوجد رقم بصمة بعد';

  /// ar-EG: 'أضف رقم هذا المخدوم على جهاز البصمة ليُسجَّل حضوره تلقائيًا كلما وضع إصبعه على الجهاز'
  String get emptyDetail =>
      'أضف رقم هذا المخدوم على جهاز البصمة ليُسجَّل حضوره تلقائيًا كلما وضع إصبعه على الجهاز';

  /// ar-EG: 'رقم البصمة الجديد'
  String get newCodeLabel => 'رقم البصمة الجديد';

  /// ar-EG: 'إضافة الرقم'
  String get addButton => 'إضافة الرقم';

  /// ar-EG: 'حذف رقم البصمة ${employeeCode: String}؟'
  String removeTitle({required String employeeCode}) =>
      'حذف رقم البصمة ${employeeCode}؟';

  /// ar-EG: 'لن يُسجَّل حضور ${personName: String} تلقائيًا بهذا الرقم بعد حذفه'
  String removeExplanation({required String personName}) =>
      'لن يُسجَّل حضور ${personName} تلقائيًا بهذا الرقم بعد حذفه';

  /// ar-EG: 'حذف'
  String get removeConfirm => 'حذف';
}

// Path: history.lastRecordedByInfoFields
class Translations$history$lastRecordedByInfoFields$ar_EG {
  Translations$history$lastRecordedByInfoFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'بيانات آخر تسجيل'
  String get title => 'بيانات آخر تسجيل';

  /// ar-EG: 'الوقت'
  String get time => 'الوقت';

  /// ar-EG: 'بيانات الخادم'
  String get user => 'بيانات الخادم';

  /// ar-EG: 'زيارة أب كاهن'
  String get isFatherVisit => 'زيارة أب كاهن';
}

// Path: history.historyProperty
class Translations$history$historyProperty$ar_EG {
  Translations$history$historyProperty$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تحديث الآن'
  String get recordNow => 'تحديث الآن';

  /// ar-EG: 'التاريخ: yyyy/M/d'
  String get datePattern => 'التاريخ: yyyy/M/d';

  /// ar-EG: 'الساعة: h:m a'
  String get timePattern => 'الساعة: h:m a';
}

// Path: home.createTabs
class Translations$home$createTabs$ar_EG {
  Translations$home$createTabs$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'إضافة خدمة'
  String get services => 'إضافة خدمة';

  /// ar-EG: 'إضافة مخدوم'
  String get sundaySchoolPersons => 'إضافة مخدوم';

  /// ar-EG: 'إضافة منطقة'
  String get areas => 'إضافة منطقة';

  /// ar-EG: 'إضافة شارع'
  String get streets => 'إضافة شارع';

  /// ar-EG: 'إضافة عائلة'
  String get families => 'إضافة عائلة';

  /// ar-EG: 'إضافة متجر'
  String get stores => 'إضافة متجر';

  /// ar-EG: 'إضافة فرد'
  String get churchDataPersons => 'إضافة فرد';
}

// Path: home.myAccount
class Translations$home$myAccount$ar_EG {
  Translations$home$myAccount$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'برجاء تسجيل الدخول للوصول إلى حسابك.'
  String get signInRequired => 'برجاء تسجيل الدخول للوصول إلى حسابك.';
}

// Path: home.summary
class Translations$home$summary$ar_EG {
  Translations$home$summary$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الخدمة'
  String get serviceHeader => 'الخدمة';
}

// Path: home.birthdaysCard
class Translations$home$birthdaysCard$ar_EG {
  Translations$home$birthdaysCard$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'أعياد الميلاد اليوم'
  String get title => 'أعياد الميلاد اليوم';
}

// Path: home.dailyRows
class Translations$home$dailyRows$ar_EG {
  Translations$home$dailyRows$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'اليوم'
  String get header => 'اليوم';
}

// Path: home.dailySheet
class Translations$home$dailySheet$ar_EG {
  Translations$home$dailySheet$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'مشاركة'
  String get share => 'مشاركة';
}

// Path: home.drawer
class Translations$home$drawer$ar_EG {
  Translations$home$drawer$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'إدارة الخدام'
  String get manageUsers => 'إدارة الخدام';

  /// ar-EG: 'البحث المتقدم'
  String get advancedSearch => 'البحث المتقدم';

  /// ar-EG: 'تصدير البيانات'
  String get exportData => 'تصدير البيانات';

  /// ar-EG: 'خريطة الافتقاد'
  String get visitsMap => 'خريطة الافتقاد';

  /// ar-EG: 'الإعدادات'
  String get settings => 'الإعدادات';

  /// ar-EG: 'حسابي'
  String get myAccount => 'حسابي';

  /// ar-EG: 'حول'
  String get about => 'حول';

  /// ar-EG: 'تسجيل الخروج'
  String get signOut => 'تسجيل الخروج';

  /// ar-EG: '${count: wholeNumber} علامة في النوتة الروحية متبعتتش قبل الخروج واتمسحت'
  String lostNotebookMarks({required num count}) =>
      '${_root.$meta.types['wholeNumber']!.format(count)} علامة في النوتة الروحية متبعتتش قبل الخروج واتمسحت';
}

// Path: home.listHeader
class Translations$home$listHeader$ar_EG {
  Translations$home$listHeader$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'قائمة'
  String get list => 'قائمة';

  /// ar-EG: 'شبكة'
  String get grid => 'شبكة';
}

// Path: home.myClass
class Translations$home$myClass$ar_EG {
  Translations$home$myClass$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'فصلي'
  String get title => 'فصلي';

  /// ar-EG: 'مخدومين'
  String get members => 'مخدومين';

  /// ar-EG: 'كمّلوا النهارده'
  String get completeToday => 'كمّلوا النهارده';

  /// ar-EG: 'عطشانين'
  String get thirsty => 'عطشانين';

  /// ar-EG: 'متابعة المخدومين ونوتتهم من هنا، قريب.'
  String get comingSoon => 'متابعة المخدومين ونوتتهم من هنا، قريب.';

  /// ar-EG: 'فصلي: ${className: String}، قريبا'
  String comingSoonSemantics({required String className}) =>
      'فصلي: ${className}، قريبا';
}

// Path: home.notebookToday
class Translations$home$notebookToday$ar_EG {
  Translations$home$notebookToday$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'نوتتي النهارده'
  String get title => 'نوتتي النهارده';

  /// ar-EG: 'افتح نوتتي'
  String get open => 'افتح نوتتي';

  /// ar-EG: 'مية النهارده ${done: wholeNumber} من ${total: wholeNumber}'
  String water({required num done, required num total}) =>
      'مية النهارده ${_root.$meta.types['wholeNumber']!.format(done)} من ${_root.$meta.types['wholeNumber']!.format(total)}';
}

// Path: home.search
class Translations$home$search$ar_EG {
  Translations$home$search$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'بحث ...'
  String get barHint => 'بحث ...';

  /// ar-EG: 'ابحث عن مخدوم، منطقة، خدمة ...'
  String get viewHint => 'ابحث عن مخدوم، منطقة، خدمة ...';

  /// ar-EG: 'ابدأ بالكتابة للبحث ...'
  String get idle => 'ابدأ بالكتابة للبحث ...';

  /// ar-EG: 'لم يتم العثور على أي نتائج'
  String get nothingFound => 'لم يتم العثور على أي نتائج';

  /// ar-EG: 'حدث خطأ أثناء البحث، حاول مرة أخرى'
  String get failed => 'حدث خطأ أثناء البحث، حاول مرة أخرى';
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

// Path: maps.optionsSheet
class Translations$maps$optionsSheet$ar_EG {
  Translations$maps$optionsSheet$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: '(areas) {المناطق} (streets) {الشوارع} (families) {العائلات} (stores) {المتاجر} (persons) {المخدومين}'
  String layer({required GeoMapLayer layer}) {
    switch (layer) {
      case GeoMapLayer.areas:
        return 'المناطق';
      case GeoMapLayer.streets:
        return 'الشوارع';
      case GeoMapLayer.families:
        return 'العائلات';
      case GeoMapLayer.stores:
        return 'المتاجر';
      case GeoMapLayer.persons:
        return 'المخدومين';
    }
  }

  /// ar-EG: 'اعدادات الخريطة'
  String get title => 'اعدادات الخريطة';

  /// ar-EG: 'تطبيق'
  String get apply => 'تطبيق';

  /// ar-EG: 'اختيار البيانات'
  String get dataSection => 'اختيار البيانات';

  /// ar-EG: 'المناطق'
  String get areas => 'المناطق';

  /// ar-EG: 'الشوارع'
  String get streets => 'الشوارع';

  /// ar-EG: 'العائلات'
  String get families => 'العائلات';

  /// ar-EG: 'المتاجر'
  String get stores => 'المتاجر';

  /// ar-EG: 'الخدمات'
  String get services => 'الخدمات';

  /// ar-EG: 'الفصول'
  String get classes => 'الفصول';

  /// ar-EG: 'المجموعات'
  String get groups => 'المجموعات';

  /// ar-EG: 'الطبقات'
  String get layersSection => 'الطبقات';

  /// ar-EG: 'تم'
  String get done => 'تم';
}

// Path: maps.pickerTitles
class Translations$maps$pickerTitles$ar_EG {
  Translations$maps$pickerTitles$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'اختيار المناطق'
  String get areas => 'اختيار المناطق';

  /// ar-EG: 'اختيار الشوارع'
  String get streets => 'اختيار الشوارع';

  /// ar-EG: 'اختيار العائلات'
  String get families => 'اختيار العائلات';

  /// ar-EG: 'اختيار المتاجر'
  String get stores => 'اختيار المتاجر';

  /// ar-EG: 'اختيار الخدمات'
  String get services => 'اختيار الخدمات';

  /// ar-EG: 'اختيار الفصول'
  String get classes => 'اختيار الفصول';

  /// ar-EG: 'اختيار المجموعات'
  String get groups => 'اختيار المجموعات';
}

// Path: maps.dataSelectionTile
class Translations$maps$dataSelectionTile$ar_EG {
  Translations$maps$dataSelectionTile$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الكل'
  String get all => 'الكل';

  /// ar-EG: 'اختيار'
  String get select => 'اختيار';
}

// Path: maps.locationActionsBar
class Translations$maps$locationActionsBar$ar_EG {
  Translations$maps$locationActionsBar$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'موقعي الحالي'
  String get fromCurrentLocation => 'موقعي الحالي';

  /// ar-EG: 'من رابط خرائط'
  String get fromMapsLink => 'من رابط خرائط';
}

// Path: maps.editObjectLocation
class Translations$maps$editObjectLocation$ar_EG {
  Translations$maps$editObjectLocation$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تعديل ${name: String}'
  String title({required String name}) => 'تعديل ${name}';

  /// ar-EG: 'حفظ'
  String get save => 'حفظ';

  /// ar-EG: 'جار تحميل الموقع'
  String get loadingLocation => 'جار تحميل الموقع';

  /// ar-EG: 'لم يتم العثور على الموقع'
  String get locationNotFound => 'لم يتم العثور على الموقع';

  /// ar-EG: 'تم العثور على الموقع'
  String get locationFound => 'تم العثور على الموقع';
}

// Path: maps.editObjectPoints
class Translations$maps$editObjectPoints$ar_EG {
  Translations$maps$editObjectPoints$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تعديل ${name: String}'
  String title({required String name}) => 'تعديل ${name}';

  /// ar-EG: 'حفظ'
  String get save => 'حفظ';

  /// ar-EG: 'يجب تحديد ثلاث نقاط على الأقل لرسم مساحة على الخريطة'
  String get tooFewPoints =>
      'يجب تحديد ثلاث نقاط على الأقل لرسم مساحة على الخريطة';
}

// Path: maps.linkDialog
class Translations$maps$linkDialog$ar_EG {
  Translations$maps$linkDialog$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تحديد الموقع من رابط خرائط'
  String get title => 'تحديد الموقع من رابط خرائط';

  /// ar-EG: 'رابط خرائط أو Plus Code'
  String get hint => 'رابط خرائط أو Plus Code';

  /// ar-EG: 'تم لصق الرابط من الحافظة، يمكنك تغييره'
  String get pastedFromClipboard => 'تم لصق الرابط من الحافظة، يمكنك تغييره';

  /// ar-EG: 'إلغاء'
  String get cancel => 'إلغاء';

  /// ar-EG: 'تحديد الموقع'
  String get submit => 'تحديد الموقع';
}

// Path: maps.objectMarker
class Translations$maps$objectMarker$ar_EG {
  Translations$maps$objectMarker$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'فتح'
  String get open => 'فتح';
}

// Path: maps.viewGeodata
class Translations$maps$viewGeodata$ar_EG {
  Translations$maps$viewGeodata$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'خريطة الافتقاد'
  String get title => 'خريطة الافتقاد';

  /// ar-EG: 'تحديث البيانات'
  String get refreshTooltip => 'تحديث البيانات';
}

// Path: meetings.classFields
class Translations$meetings$classFields$ar_EG {
  Translations$meetings$classFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الفصول'
  String get title => 'الفصول';

  /// ar-EG: 'الاسم'
  String get name => 'الاسم';

  /// ar-EG: 'اللون'
  String get color => 'اللون';

  /// ar-EG: 'أخر تحديث للصورة'
  String get photoUpdatedAt => 'أخر تحديث للصورة';

  /// ar-EG: 'الخدمة'
  String get service => 'الخدمة';

  /// ar-EG: 'السنة الدراسية'
  String get studyYear => 'السنة الدراسية';

  /// ar-EG: 'السنة الدراسية: إلى'
  String get studyYearTo => 'السنة الدراسية: إلى';

  /// ar-EG: 'نوع المخدومين المسؤول عنهم'
  String get serviceGender => 'نوع المخدومين المسؤول عنهم';

  /// ar-EG: 'أخر تحديث البيانات'
  String get lastEdit => 'أخر تحديث البيانات';
}

// Path: meetings.groupFields
class Translations$meetings$groupFields$ar_EG {
  Translations$meetings$groupFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'المجموعات'
  String get title => 'المجموعات';

  /// ar-EG: 'الاسم'
  String get name => 'الاسم';

  /// ar-EG: 'اللون'
  String get color => 'اللون';

  /// ar-EG: 'أخر تحديث للصورة'
  String get photoUpdatedAt => 'أخر تحديث للصورة';

  /// ar-EG: 'الخدمة'
  String get service => 'الخدمة';

  /// ar-EG: 'الاجتماع الافتراضي'
  String get defaultMeeting => 'الاجتماع الافتراضي';

  /// ar-EG: 'أخر تحديث البيانات'
  String get lastEdit => 'أخر تحديث البيانات';
}

// Path: meetings.meetingFields
class Translations$meetings$meetingFields$ar_EG {
  Translations$meetings$meetingFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'اجتماع'
  String get title => 'اجتماع';

  /// ar-EG: 'الاسم'
  String get name => 'الاسم';

  /// ar-EG: 'اللون'
  String get color => 'اللون';

  /// ar-EG: 'الخدمة'
  String get service => 'الخدمة';

  /// ar-EG: 'السنة الدراسية'
  String get studyYear => 'السنة الدراسية';

  /// ar-EG: 'نوع المخدومين المسؤول عنهم'
  String get serviceGender => 'نوع المخدومين المسؤول عنهم';

  /// ar-EG: 'المجموعة'
  String get group => 'المجموعة';
}

// Path: meetings.serviceFields
class Translations$meetings$serviceFields$ar_EG {
  Translations$meetings$serviceFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الخدمات'
  String get title => 'الخدمات';

  /// ar-EG: 'الاسم'
  String get name => 'الاسم';

  /// ar-EG: 'السنة الدراسية: من'
  String get studyYearFrom => 'السنة الدراسية: من';

  /// ar-EG: 'السنة الدراسية: إلى'
  String get studyYearTo => 'السنة الدراسية: إلى';

  /// ar-EG: 'الخدمة التالية'
  String get nextService => 'الخدمة التالية';

  /// ar-EG: 'الاجتماع الافتراضي'
  String get defaultMeeting => 'الاجتماع الافتراضي';

  /// ar-EG: 'اللون'
  String get color => 'اللون';

  /// ar-EG: 'أخر تحديث للصورة'
  String get photoUpdatedAt => 'أخر تحديث للصورة';

  /// ar-EG: 'الفصول'
  String get classes => 'الفصول';

  /// ar-EG: 'المجموعات'
  String get groups => 'المجموعات';

  /// ar-EG: 'أخر تحديث البيانات'
  String get lastEdit => 'أخر تحديث البيانات';
}

// Path: meetings.studyYearFields
class Translations$meetings$studyYearFields$ar_EG {
  Translations$meetings$studyYearFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'السنوات الدراسية'
  String get title => 'السنوات الدراسية';

  /// ar-EG: 'الترتيب'
  String get order => 'الترتيب';

  /// ar-EG: 'الاسم'
  String get name => 'الاسم';
}

// Path: meetings.editClass
class Translations$meetings$editClass$ar_EG {
  Translations$meetings$editClass$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'اسم الفصل'
  String get nameHint => 'اسم الفصل';

  /// ar-EG: 'بنيــن'
  String get male => 'بنيــن';

  /// ar-EG: 'بنات'
  String get female => 'بنات';

  /// ar-EG: 'بنيــن و بنات'
  String get any => 'بنيــن و بنات';

  /// ar-EG: 'الخدمة الحالية'
  String get currentService => 'الخدمة الحالية';

  /// ar-EG: 'السنوات الدراسية'
  String get studyYears => 'السنوات الدراسية';

  /// ar-EG: 'السنة الدراسية يجب ان تكون بين ${from: String} و${to: String}'
  String studyYearsOutsideService({required String from, required String to}) =>
      'السنة الدراسية يجب ان تكون بين ${from} و${to}';
}

// Path: meetings.editGroup
class Translations$meetings$editGroup$ar_EG {
  Translations$meetings$editGroup$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الصلاحية'
  String get validity => 'الصلاحية';
}

// Path: meetings.editService
class Translations$meetings$editService$ar_EG {
  Translations$meetings$editService$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'اسم الخدمة'
  String get nameHint => 'اسم الخدمة';

  /// ar-EG: 'السنوات الدراسية'
  String get studyYears => 'السنوات الدراسية';
}

// Path: meetings.meetingDetails
class Translations$meetings$meetingDetails$ar_EG {
  Translations$meetings$meetingDetails$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تعديل'
  String get editTooltip => 'تعديل';

  /// ar-EG: 'أخر تحديث للبيانات'
  String get lastDataUpdate => 'أخر تحديث للبيانات';

  /// ar-EG: 'احصائيات ${name: String}'
  String statisticsTitle({required String name}) => 'احصائيات ${name}';

  /// ar-EG: 'تسجيل الحضور ل${name: String}'
  String recordAttendance({required String name}) => 'تسجيل الحضور ل${name}';

  /// ar-EG: '${count: String} مخدوم'
  String personsCount({required String count}) => '${count} مخدوم';
}

// Path: meetings.meetingTabs
class Translations$meetings$meetingTabs$ar_EG {
  Translations$meetings$meetingTabs$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الفصول'
  String get classes => 'الفصول';

  /// ar-EG: 'المجموعات'
  String get groups => 'المجموعات';

  /// ar-EG: 'المخدومين'
  String get persons => 'المخدومين';
}

// Path: meetings.meetingUnits
class Translations$meetings$meetingUnits$ar_EG {
  Translations$meetings$meetingUnits$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'فصل'
  String get schoolClass => 'فصل';

  /// ar-EG: 'مجموعة'
  String get group => 'مجموعة';

  /// ar-EG: 'مخدوم'
  String get person => 'مخدوم';
}

// Path: meetings.viewClass
class Translations$meetings$viewClass$ar_EG {
  Translations$meetings$viewClass$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'لم يتم العثور على الفصل'
  String get notFound => 'لم يتم العثور على الفصل';

  /// ar-EG: 'الاحصائيات'
  String get statistics => 'الاحصائيات';
}

// Path: meetings.viewGroup
class Translations$meetings$viewGroup$ar_EG {
  Translations$meetings$viewGroup$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الصلاحية'
  String get validity => 'الصلاحية';

  /// ar-EG: 'من ${start: String} إلى ${end: String}'
  String validityRange({required String start, required String end}) =>
      'من ${start} إلى ${end}';

  /// ar-EG: 'احصائيات'
  String get statistics => 'احصائيات';

  /// ar-EG: 'الخدام المسؤولين'
  String get adminUsers => 'الخدام المسؤولين';

  /// ar-EG: 'لا يوجد خدام محددين للفصل'
  String get noAdminUsers => 'لا يوجد خدام محددين للفصل';

  /// ar-EG: 'لم يتم العثور على المجموعة'
  String get notFound => 'لم يتم العثور على المجموعة';

  /// ar-EG: 'لا يوجد'
  String get none => 'لا يوجد';
}

// Path: meetings.viewService
class Translations$meetings$viewService$ar_EG {
  Translations$meetings$viewService$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الاحصائيات'
  String get statistics => 'الاحصائيات';

  /// ar-EG: 'لم يتم العثور على الخدمة'
  String get notFound => 'لم يتم العثور على الخدمة';
}

// Path: meetings.defaultMeeting
class Translations$meetings$defaultMeeting$ar_EG {
  Translations$meetings$defaultMeeting$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'إنشاء اجتماع افتراضي'
  String get createTitle => 'إنشاء اجتماع افتراضي';

  /// ar-EG: 'اسم الاجتماع'
  String get nameLabel => 'اسم الاجتماع';

  /// ar-EG: 'خدمة'
  String get serviceWord => 'خدمة';

  /// ar-EG: 'اجتماع'
  String get meetingWord => 'اجتماع';
}

// Path: meetings.studyYearRange
class Translations$meetings$studyYearRange$ar_EG {
  Translations$meetings$studyYearRange$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'حذف القيمة'
  String get clearTooltip => 'حذف القيمة';

  /// ar-EG: 'من'
  String get from => 'من';

  /// ar-EG: 'إلى'
  String get to => 'إلى';

  /// ar-EG: 'السنة الدراسية من'
  String get pickFrom => 'السنة الدراسية من';

  /// ar-EG: 'السنة الدراسية إلى'
  String get pickTo => 'السنة الدراسية إلى';
}

// Path: meetings.meetingAvatar
class Translations$meetings$meetingAvatar$ar_EG {
  Translations$meetings$meetingAvatar$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: '؟'
  String get unknownInitial => '؟';
}

// Path: messageTemplates.field
class Translations$messageTemplates$field$ar_EG {
  Translations$messageTemplates$field$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'أدرج ${field: String}'
  String insert({required String field}) => 'أدرج ${field}';
}

// Path: notifications.reminders
class Translations$notifications$reminders$ar_EG {
  Translations$notifications$reminders$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations
  late final Translations$notifications$reminders$kodas$ar_EG kodas =
      Translations$notifications$reminders$kodas$ar_EG._(_root);
  late final Translations$notifications$reminders$attendance$ar_EG attendance =
      Translations$notifications$reminders$attendance$ar_EG._(_root);
  late final Translations$notifications$reminders$visit$ar_EG visit =
      Translations$notifications$reminders$visit$ar_EG._(_root);
  late final Translations$notifications$reminders$confession$ar_EG confession =
      Translations$notifications$reminders$confession$ar_EG._(_root);
  late final Translations$notifications$reminders$birthday$ar_EG birthday =
      Translations$notifications$reminders$birthday$ar_EG._(_root);

  /// ar-EG: '، '
  String get namesSeparator => '، ';
}

// Path: notifications.remoteChannel
class Translations$notifications$remoteChannel$ar_EG {
  Translations$notifications$remoteChannel$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'أخرى'
  String get name => 'أخرى';
}

// Path: notifications.details
class Translations$notifications$details$ar_EG {
  Translations$notifications$details$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'التاريخ: yyyy/M/d الساعة: h:m a'
  String get sentTimePattern => 'التاريخ: yyyy/M/d\nالساعة: h:m a';

  /// ar-EG: 'فتح نتائج البحث'
  String get openSearchResults => 'فتح نتائج البحث';

  /// ar-EG: 'حسنًا'
  String get ok => 'حسنًا';
}

// Path: people.collegeFields
class Translations$people$collegeFields$ar_EG {
  Translations$people$collegeFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الكليات'
  String get title => 'الكليات';

  /// ar-EG: 'الاسم'
  String get name => 'الاسم';
}

// Path: people.fatherFields
class Translations$people$fatherFields$ar_EG {
  Translations$people$fatherFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'أباء الاعتراف'
  String get title => 'أباء الاعتراف';

  /// ar-EG: 'الاسم'
  String get name => 'الاسم';
}

// Path: people.hobbyFields
class Translations$people$hobbyFields$ar_EG {
  Translations$people$hobbyFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الهوايات'
  String get title => 'الهوايات';

  /// ar-EG: 'الاسم'
  String get name => 'الاسم';

  /// ar-EG: 'اللون'
  String get color => 'اللون';
}

// Path: people.jobFields
class Translations$people$jobFields$ar_EG {
  Translations$people$jobFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الوظائف'
  String get title => 'الوظائف';

  /// ar-EG: 'الاسم'
  String get name => 'الاسم';
}

// Path: people.personFields
class Translations$people$personFields$ar_EG {
  Translations$people$personFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'المخدومين'
  String get title => 'المخدومين';

  /// ar-EG: 'الاسم'
  String get name => 'الاسم';

  /// ar-EG: 'تفاصيل العنوان'
  String get address => 'تفاصيل العنوان';

  /// ar-EG: 'تاريخ الميلاد'
  String get birthdate => 'تاريخ الميلاد';

  /// ar-EG: 'يوم وشهر الميلاد'
  String get birthday => 'يوم وشهر الميلاد';

  /// ar-EG: 'النوع'
  String get gender => 'النوع';

  /// ar-EG: 'شماس؟'
  String get isShammas => 'شماس؟';

  /// ar-EG: 'رتبة الشموسية'
  String get shammasLevel => 'رتبة الشموسية';

  /// ar-EG: 'المدرسة'
  String get school => 'المدرسة';

  /// ar-EG: 'الكلية'
  String get college => 'الكلية';

  /// ar-EG: 'الكنيسة'
  String get church => 'الكنيسة';

  /// ar-EG: 'اب الاعتراف'
  String get father => 'اب الاعتراف';

  /// ar-EG: 'حالة العمل'
  String get workStatus => 'حالة العمل';

  /// ar-EG: 'الوظيفة'
  String get job => 'الوظيفة';

  /// ar-EG: 'تفاصيل الوظيفة'
  String get jobDescription => 'تفاصيل الوظيفة';

  /// ar-EG: 'المؤهل'
  String get qualification => 'المؤهل';

  /// ar-EG: 'الحالة الاجتماعية'
  String get martialStatus => 'الحالة الاجتماعية';

  /// ar-EG: 'نوع الفرد في العائلة'
  String get personType => 'نوع الفرد في العائلة';

  /// ar-EG: 'الحالة الروحية'
  String get state => 'الحالة الروحية';

  /// ar-EG: 'خادم؟'
  String get isServant => 'خادم؟';

  /// ar-EG: 'الكنيسة التي يخدم بها'
  String get servingChurch => 'الكنيسة التي يخدم بها';

  /// ar-EG: 'نوع الخدمة'
  String get serviceType => 'نوع الخدمة';

  /// ar-EG: 'ملاحظات'
  String get notes => 'ملاحظات';

  /// ar-EG: 'العائلة'
  String get family => 'العائلة';

  /// ar-EG: 'المتجر'
  String get store => 'المتجر';

  /// ar-EG: 'السنة الدراسية'
  String get studyYear => 'السنة الدراسية';

  /// ar-EG: 'اللون'
  String get color => 'اللون';

  /// ar-EG: 'أخر تحديث للصورة'
  String get photoUpdatedAt => 'أخر تحديث للصورة';

  /// ar-EG: 'أخر اعتراف'
  String get lastConfession => 'أخر اعتراف';

  /// ar-EG: 'أخر تناول'
  String get lastKodas => 'أخر تناول';

  /// ar-EG: 'أخر حضور'
  String get lastAttendance => 'أخر حضور';

  /// ar-EG: 'أخر مكالمات'
  String get lastCall => 'أخر مكالمات';

  /// ar-EG: 'أخر افتقاد'
  String get lastVisit => 'أخر افتقاد';

  /// ar-EG: 'أخر تحديث البيانات'
  String get lastEdit => 'أخر تحديث البيانات';

  /// ar-EG: 'اكتمال البيانات'
  String get dataCheck => 'اكتمال البيانات';

  /// ar-EG: 'بيانات الخادم'
  String get user => 'بيانات الخادم';

  /// ar-EG: 'سجل التناول'
  String get kodasHistory => 'سجل التناول';

  /// ar-EG: 'سجل الحضور'
  String get attendanceHistory => 'سجل الحضور';

  /// ar-EG: 'سجل الاعتراف'
  String get confessionHistory => 'سجل الاعتراف';

  /// ar-EG: 'سجل المكالمات'
  String get callHistory => 'سجل المكالمات';

  /// ar-EG: 'سجل الافتقاد'
  String get visitHistory => 'سجل الافتقاد';

  /// ar-EG: 'سجل تحديث البيانات'
  String get editHistory => 'سجل تحديث البيانات';

  /// ar-EG: 'الموقع'
  String get geolocation => 'الموقع';

  /// ar-EG: 'معرف حساب المستخدم'
  String get uid => 'معرف حساب المستخدم';

  /// ar-EG: 'رقم الهاتف'
  String get mainPhone => 'رقم الهاتف';
}

// Path: people.personStateFields
class Translations$people$personStateFields$ar_EG {
  Translations$people$personStateFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الحالات الروحية'
  String get title => 'الحالات الروحية';

  /// ar-EG: 'الاسم'
  String get name => 'الاسم';

  /// ar-EG: 'اللون'
  String get color => 'اللون';
}

// Path: people.qualificationFields
class Translations$people$qualificationFields$ar_EG {
  Translations$people$qualificationFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'المؤهلات'
  String get title => 'المؤهلات';

  /// ar-EG: 'الاسم'
  String get name => 'الاسم';
}

// Path: people.classesPersonsFields
class Translations$people$classesPersonsFields$ar_EG {
  Translations$people$classesPersonsFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'فصول المخدوم'
  String get title => 'فصول المخدوم';

  /// ar-EG: 'بيانات المخدوم'
  String get person => 'بيانات المخدوم';

  /// ar-EG: 'الفصل'
  String get kClass => 'الفصل';
}

// Path: people.personsGroupsFields
class Translations$people$personsGroupsFields$ar_EG {
  Translations$people$personsGroupsFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'مجموعات المخدوم'
  String get title => 'مجموعات المخدوم';

  /// ar-EG: 'بيانات المخدوم'
  String get person => 'بيانات المخدوم';

  /// ar-EG: 'المجموعة'
  String get group => 'المجموعة';
}

// Path: people.personsHobbiesFields
class Translations$people$personsHobbiesFields$ar_EG {
  Translations$people$personsHobbiesFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'هوايات المخدوم'
  String get title => 'هوايات المخدوم';

  /// ar-EG: 'بيانات المخدوم'
  String get person => 'بيانات المخدوم';

  /// ar-EG: 'الهواية'
  String get hobby => 'الهواية';
}

// Path: people.personsServicesFields
class Translations$people$personsServicesFields$ar_EG {
  Translations$people$personsServicesFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'خدمات المخدوم'
  String get title => 'خدمات المخدوم';

  /// ar-EG: 'بيانات المخدوم'
  String get person => 'بيانات المخدوم';

  /// ar-EG: 'الخدمة'
  String get service => 'الخدمة';
}

// Path: people.personsTagsFields
class Translations$people$personsTagsFields$ar_EG {
  Translations$people$personsTagsFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'شارات المخدوم'
  String get title => 'شارات المخدوم';

  /// ar-EG: 'بيانات المخدوم'
  String get person => 'بيانات المخدوم';

  /// ar-EG: 'الشارة'
  String get tag => 'الشارة';
}

// Path: people.schoolFields
class Translations$people$schoolFields$ar_EG {
  Translations$people$schoolFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'المدارس'
  String get title => 'المدارس';

  /// ar-EG: 'الاسم'
  String get name => 'الاسم';
}

// Path: people.shammasLevelFields
class Translations$people$shammasLevelFields$ar_EG {
  Translations$people$shammasLevelFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'رتب الشموسية'
  String get title => 'رتب الشموسية';

  /// ar-EG: 'الترتيب'
  String get order => 'الترتيب';

  /// ar-EG: 'الاسم'
  String get name => 'الاسم';
}

// Path: people.tagFields
class Translations$people$tagFields$ar_EG {
  Translations$people$tagFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الشارات'
  String get title => 'الشارات';

  /// ar-EG: 'الاسم'
  String get name => 'الاسم';

  /// ar-EG: 'اللون'
  String get color => 'اللون';
}

// Path: people.workStatusFields
class Translations$people$workStatusFields$ar_EG {
  Translations$people$workStatusFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'حالات العمل'
  String get title => 'حالات العمل';
}

// Path: people.editPersonScreen
class Translations$people$editPersonScreen$ar_EG {
  Translations$people$editPersonScreen$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تم نقل المخدوم'
  String get savedAndMoved => 'تم نقل المخدوم';

  /// ar-EG: 'تم بنجاح'
  String get saved => 'تم بنجاح';

  /// ar-EG: 'تم حفظ المخدوم لكن تعذر رفع الصورة'
  String get savedWithoutPhoto => 'تم حفظ المخدوم لكن تعذر رفع الصورة';
}

// Path: people.viewPerson
class Translations$people$viewPerson$ar_EG {
  Translations$people$viewPerson$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تعديل'
  String get editTooltip => 'تعديل';

  /// ar-EG: 'لم يتم العثور على المخدوم'
  String get notFound => 'لم يتم العثور على المخدوم';
}

// Path: people.fields
class Translations$people$fields$ar_EG {
  Translations$people$fields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الرقم القومي'
  String get nationalId => 'الرقم القومي';

  /// ar-EG: 'السن'
  String get age => 'السن';

  /// ar-EG: 'أب الاعتراف'
  String get confessionFather => 'أب الاعتراف';

  /// ar-EG: 'الهوايات'
  String get hobbies => 'الهوايات';

  /// ar-EG: 'الشارات'
  String get tags => 'الشارات';

  /// ar-EG: 'أخر مكالمة'
  String get lastCall => 'أخر مكالمة';

  /// ar-EG: 'أخر تحديث للبيانات'
  String get lastDataUpdate => 'أخر تحديث للبيانات';
}

// Path: people.answers
class Translations$people$answers$ar_EG {
  Translations$people$answers$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'نعم'
  String get yes => 'نعم';

  /// ar-EG: 'لا'
  String get no => 'لا';
}

// Path: people.personDetailsList
class Translations$people$personDetailsList$ar_EG {
  Translations$people$personDetailsList$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'احصائيات'
  String get statistics => 'احصائيات';
}

// Path: people.personServantTiles
class Translations$people$personServantTiles$ar_EG {
  Translations$people$personServantTiles$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'عرض بيانات الخادم'
  String get linkedUserTooltip => 'عرض بيانات الخادم';
}

// Path: people.personAffiliationsSection
class Translations$people$personAffiliationsSection$ar_EG {
  Translations$people$personAffiliationsSection$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الخدمات التي يوجد بها'
  String get services => 'الخدمات التي يوجد بها';

  /// ar-EG: 'الفصول التي يوجد بها'
  String get classes => 'الفصول التي يوجد بها';

  /// ar-EG: 'المجموعات التي يشارك بها'
  String get groups => 'المجموعات التي يشارك بها';
}

// Path: people.personContactSection
class Translations$people$personContactSection$ar_EG {
  Translations$people$personContactSection$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'العنوان والموقع'
  String get addressAndLocation => 'العنوان والموقع';

  /// ar-EG: 'إظهار على الخريطة'
  String get showOnMapTooltip => 'إظهار على الخريطة';

  /// ar-EG: 'هل تريد اجراء مكالمة الأن'
  String get callPromptTitle => 'هل تريد اجراء مكالمة الأن';

  /// ar-EG: 'اجراء مكالمة الأن'
  String get callNow => 'اجراء مكالمة الأن';

  /// ar-EG: 'نسخ في لوحة الاتصال فقط'
  String get dialerOnly => 'نسخ في لوحة الاتصال فقط';

  /// ar-EG: 'تم بنجاح'
  String get saved => 'تم بنجاح';

  /// ar-EG: 'هل تريد تسجيل تاريخ هذه المكالمة؟'
  String get recordCallTitle => 'هل تريد تسجيل تاريخ هذه المكالمة؟';

  /// ar-EG: 'تسجيل'
  String get recordCall => 'تسجيل';

  /// ar-EG: 'تخطي'
  String get skipRecording => 'تخطي';

  /// ar-EG: 'ادخل اسم جهة الاتصال:'
  String get contactNamePrompt => 'ادخل اسم جهة الاتصال:';

  /// ar-EG: 'حفظ جهة الاتصال'
  String get saveContact => 'حفظ جهة الاتصال';
}

// Path: people.personEditIdentitySection
class Translations$people$personEditIdentitySection$ar_EG {
  Translations$people$personEditIdentitySection$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'اسم المخدوم'
  String get nameHint => 'اسم المخدوم';
}

// Path: people.personEditHouseholdSection
class Translations$people$personEditHouseholdSection$ar_EG {
  Translations$people$personEditHouseholdSection$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'عنوان وموقع العائلة'
  String get addressAndLocation => 'عنوان وموقع العائلة';
}

// Path: people.personEditMembershipsSection
class Translations$people$personEditMembershipsSection$ar_EG {
  Translations$people$personEditMembershipsSection$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الخدمات والمجموعات المشارك بها'
  String get label => 'الخدمات والمجموعات المشارك بها';
}

// Path: people.membershipsSummary
class Translations$people$membershipsSummary$ar_EG {
  Translations$people$membershipsSummary$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'لا يوجد خدمات أو مجموعات'
  String get empty => 'لا يوجد خدمات أو مجموعات';
}

// Path: people.personEditHobbiesTagsAndNotesSection
class Translations$people$personEditHobbiesTagsAndNotesSection$ar_EG {
  Translations$people$personEditHobbiesTagsAndNotesSection$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'لا يوجد هوايات'
  String get noHobbies => 'لا يوجد هوايات';

  /// ar-EG: 'لا يوجد شارات'
  String get noTags => 'لا يوجد شارات';
}

// Path: people.ruleViolations
class Translations$people$ruleViolations$ar_EG {
  Translations$people$ruleViolations$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'لا يمكن تعديل العنوان مع نقل المخدوم خارج نطاقك في نفس الحفظ. احفظ النقل أولاً أو تراجع عن تعديل العنوان'
  String get addressChangeBlockedByMove =>
      'لا يمكن تعديل العنوان مع نقل المخدوم خارج نطاقك في نفس الحفظ. احفظ النقل أولاً أو تراجع عن تعديل العنوان';

  /// ar-EG: 'يجب تحديد على الأقل واحد من الآتي: (العنوان - العائلة - خدمة أو أكثر - مجموعة أو أكثر)'
  String get nothingPlacesThePerson =>
      'يجب تحديد على الأقل واحد من الآتي:\n(العنوان - العائلة - خدمة أو أكثر - مجموعة أو أكثر)';

  /// ar-EG: 'يجب اختيار خدمة أو مجموعة'
  String get noServiceOrGroupToKeepPersonEditable =>
      'يجب اختيار خدمة أو مجموعة';

  /// ar-EG: 'بعض الخدمات لا تناسب السنة الدراسية للمخدوم يرجى تغيير السنة الدراسية او ازالة التحديد من احدى الخدمات'
  String get servicesOutsideStudyYear =>
      'بعض الخدمات لا تناسب السنة الدراسية للمخدوم\nيرجى تغيير السنة الدراسية او ازالة التحديد من احدى الخدمات';
}

// Path: people.edit
class Translations$people$edit$ar_EG {
  Translations$people$edit$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'حفظ'
  String get save => 'حفظ';

  /// ar-EG: 'جار رفع الصورة ...'
  String get uploadingPhoto => 'جار رفع الصورة ...';

  /// ar-EG: 'جار الحفظ ...'
  String get saving => 'جار الحفظ ...';

  /// ar-EG: 'جاري تحميل عضويات المخدوم، انتظر قليلاً ثم حاول مرة أخرى'
  String get membershipsNotLoadedYet =>
      'جاري تحميل عضويات المخدوم، انتظر قليلاً ثم حاول مرة أخرى';

  /// ar-EG: 'تعذر تحميل عضويات المخدوم، لا يمكن الحفظ الآن'
  String get membershipsFailedToLoad =>
      'تعذر تحميل عضويات المخدوم، لا يمكن الحفظ الآن';

  /// ar-EG: 'تعذر تحميل الخدمات والمجموعات'
  String get membershipsLoadFailed => 'تعذر تحميل الخدمات والمجموعات';

  /// ar-EG: 'حذف'
  String get delete => 'حذف';

  /// ar-EG: 'تم الحذف بنجاح'
  String get deleted => 'تم الحذف بنجاح';
}

// Path: people.view
class Translations$people$view$ar_EG {
  Translations$people$view$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'النوتة الروحية'
  String get notebook => 'النوتة الروحية';

  /// ar-EG: 'المنطقة'
  String get area => 'المنطقة';

  /// ar-EG: 'الشارع'
  String get street => 'الشارع';
}

// Path: places.addressFields
class Translations$places$addressFields$ar_EG {
  Translations$places$addressFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'العنوان'
  String get title => 'العنوان';

  /// ar-EG: 'المنطقة'
  String get area => 'المنطقة';

  /// ar-EG: 'رقم العمارة'
  String get houseCode => 'رقم العمارة';

  /// ar-EG: 'الشارع'
  String get street => 'الشارع';

  /// ar-EG: 'الشارع الفرعي'
  String get substreetName => 'الشارع الفرعي';

  /// ar-EG: 'الحي'
  String get district => 'الحي';

  /// ar-EG: 'علامة مميزة'
  String get specialLandmark => 'علامة مميزة';

  /// ar-EG: 'رقم الدور'
  String get storeyNumber => 'رقم الدور';

  /// ar-EG: 'رقم الشقة'
  String get apartmentNumber => 'رقم الشقة';

  /// ar-EG: 'العنوان الكامل'
  String get fullAddressText => 'العنوان الكامل';

  /// ar-EG: 'الموقع'
  String get geolocation => 'الموقع';

  /// ar-EG: 'العائلة'
  String get family => 'العائلة';

  /// ar-EG: 'المتجر'
  String get store => 'المتجر';
}

// Path: places.areaFields
class Translations$places$areaFields$ar_EG {
  Translations$places$areaFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'المناطق'
  String get title => 'المناطق';

  /// ar-EG: 'الاسم'
  String get name => 'الاسم';

  /// ar-EG: 'الموقع'
  String get bounds => 'الموقع';

  /// ar-EG: 'اللون'
  String get color => 'اللون';

  /// ar-EG: 'أخر تحديث للصورة'
  String get photoUpdatedAt => 'أخر تحديث للصورة';

  /// ar-EG: 'أخر افتقاد'
  String get lastVisit => 'أخر افتقاد';

  /// ar-EG: 'أخر تحديث البيانات'
  String get lastEdit => 'أخر تحديث البيانات';
}

// Path: places.districtFields
class Translations$places$districtFields$ar_EG {
  Translations$places$districtFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الأحياء السكنية'
  String get title => 'الأحياء السكنية';

  /// ar-EG: 'الاسم'
  String get name => 'الاسم';
}

// Path: places.areasStreetsFields
class Translations$places$areasStreetsFields$ar_EG {
  Translations$places$areasStreetsFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'المنطقة'
  String get title => 'المنطقة';

  /// ar-EG: 'المنطقة'
  String get area => 'المنطقة';

  /// ar-EG: 'الشارع'
  String get street => 'الشارع';
}

// Path: places.storeFields
class Translations$places$storeFields$ar_EG {
  Translations$places$storeFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'المتاجر'
  String get title => 'المتاجر';

  /// ar-EG: 'الاسم'
  String get name => 'الاسم';

  /// ar-EG: 'تفاصيل العنوان'
  String get address => 'تفاصيل العنوان';

  /// ar-EG: 'العائلة'
  String get family => 'العائلة';

  /// ar-EG: 'اللون'
  String get color => 'اللون';

  /// ar-EG: 'أخر تحديث البيانات'
  String get lastEdit => 'أخر تحديث البيانات';

  /// ar-EG: 'أخر تحديث للصورة'
  String get photoUpdatedAt => 'أخر تحديث للصورة';

  /// ar-EG: 'الموقع'
  String get geolocation => 'الموقع';
}

// Path: places.streetFields
class Translations$places$streetFields$ar_EG {
  Translations$places$streetFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الشوارع'
  String get title => 'الشوارع';

  /// ar-EG: 'الاسم'
  String get name => 'الاسم';

  /// ar-EG: 'الموقع'
  String get line => 'الموقع';

  /// ar-EG: 'اللون'
  String get color => 'اللون';

  /// ar-EG: 'أخر تحديث للصورة'
  String get photoUpdatedAt => 'أخر تحديث للصورة';

  /// ar-EG: 'أخر افتقاد'
  String get lastVisit => 'أخر افتقاد';

  /// ar-EG: 'أخر تحديث البيانات'
  String get lastEdit => 'أخر تحديث البيانات';
}

// Path: places.placeDetails
class Translations$places$placeDetails$ar_EG {
  Translations$places$placeDetails$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تعديل'
  String get edit => 'تعديل';

  /// ar-EG: 'الموقع على الخريطة'
  String get locationOnMap => 'الموقع على الخريطة';

  /// ar-EG: 'أخر افتقاد'
  String get lastVisit => 'أخر افتقاد';

  /// ar-EG: 'أخر تحديث للبيانات'
  String get lastEdit => 'أخر تحديث للبيانات';
}

// Path: places.placeTabs
class Translations$places$placeTabs$ar_EG {
  Translations$places$placeTabs$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الشوارع'
  String get streets => 'الشوارع';

  /// ar-EG: 'العائلات'
  String get families => 'العائلات';

  /// ar-EG: 'المخدومين'
  String get persons => 'المخدومين';

  /// ar-EG: 'المتاجر'
  String get stores => 'المتاجر';
}

// Path: places.placeUnits
class Translations$places$placeUnits$ar_EG {
  Translations$places$placeUnits$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'شارع'
  String get street => 'شارع';

  /// ar-EG: 'عائلة'
  String get family => 'عائلة';

  /// ar-EG: 'مخدوم'
  String get person => 'مخدوم';

  /// ar-EG: 'متجر'
  String get store => 'متجر';
}

// Path: places.viewStore
class Translations$places$viewStore$ar_EG {
  Translations$places$viewStore$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'لم يتم العثور على المتجر'
  String get notFound => 'لم يتم العثور على المتجر';

  /// ar-EG: 'العنوان والموقع'
  String get addressAndLocation => 'العنوان والموقع';

  /// ar-EG: 'إظهار على الخريطة'
  String get showOnMap => 'إظهار على الخريطة';

  /// ar-EG: 'المنطقة'
  String get area => 'المنطقة';

  /// ar-EG: 'الشارع'
  String get street => 'الشارع';

  /// ar-EG: 'العائلة المسؤولة'
  String get responsibleFamily => 'العائلة المسؤولة';

  /// ar-EG: 'لا يوجد'
  String get noResponsibleFamily => 'لا يوجد';
}

// Path: places.viewArea
class Translations$places$viewArea$ar_EG {
  Translations$places$viewArea$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الخدام المسؤولين'
  String get responsibleServants => 'الخدام المسؤولين';

  /// ar-EG: 'لا يوجد خدام محددين للمنطقة'
  String get noServants => 'لا يوجد خدام محددين للمنطقة';

  /// ar-EG: 'لم يتم العثور على المنطقة'
  String get notFound => 'لم يتم العثور على المنطقة';
}

// Path: places.viewStreet
class Translations$places$viewStreet$ar_EG {
  Translations$places$viewStreet$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'المناطق التي يظهر بها'
  String get areas => 'المناطق التي يظهر بها';

  /// ar-EG: 'لم يتم العثور على الشارع'
  String get notFound => 'لم يتم العثور على الشارع';
}

// Path: places.placeEdit
class Translations$places$placeEdit$ar_EG {
  Translations$places$placeEdit$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'المكان على الخريطة'
  String get locationOnMap => 'المكان على الخريطة';
}

// Path: places.editStreet
class Translations$places$editStreet$ar_EG {
  Translations$places$editStreet$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'المناطق'
  String get areas => 'المناطق';

  /// ar-EG: 'لا توجد مناطق'
  String get noAreas => 'لا توجد مناطق';
}

// Path: places.editStore
class Translations$places$editStore$ar_EG {
  Translations$places$editStore$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'العائلة المسؤولة'
  String get responsibleFamily => 'العائلة المسؤولة';

  /// ar-EG: 'تم نقل المتجر'
  String get movedOutOfSight => 'تم نقل المتجر';
}

// Path: places.addressForm
class Translations$places$addressForm$ar_EG {
  Translations$places$addressForm$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'العنوان والموقع'
  String get title => 'العنوان والموقع';
}

// Path: places.addressInputs
class Translations$places$addressInputs$ar_EG {
  Translations$places$addressInputs$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الشارع الرئيسي'
  String get mainStreet => 'الشارع الرئيسي';

  /// ar-EG: 'تم تحديد الموقع'
  String get locationChosen => 'تم تحديد الموقع';
}

// Path: places.addressText
class Translations$places$addressText$ar_EG {
  Translations$places$addressText$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'ش ${name: String}'
  String street({required String name}) => 'ش ${name}';

  /// ar-EG: 'متفرع من ${name: String}'
  String substreet({required String name}) => 'متفرع من ${name}';

  /// ar-EG: 'حي ${name: String}'
  String district({required String name}) => 'حي ${name}';

  /// ar-EG: 'الدور الأرضي'
  String get groundFloor => 'الدور الأرضي';

  /// ar-EG: 'الدور ${number: int}'
  String storey({required int number}) => 'الدور ${number}';

  /// ar-EG: 'شقة ${number: int}'
  String apartment({required int number}) => 'شقة ${number}';
}

// Path: places.addressPreview
class Translations$places$addressPreview$ar_EG {
  Translations$places$addressPreview$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'معاينة العنوان'
  String get title => 'معاينة العنوان';

  /// ar-EG: 'اكتب العنوان لتظهر المعاينة هنا'
  String get empty => 'اكتب العنوان لتظهر المعاينة هنا';
}

// Path: places.locationReminder
class Translations$places$locationReminder$ar_EG {
  Translations$places$locationReminder$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'هل تم نقل المنزل؟'
  String get title => 'هل تم نقل المنزل؟';

  /// ar-EG: 'تغيّر العنوان لكن الموقع على الخريطة ما زال على المكان القديم'
  String get body =>
      'تغيّر العنوان لكن الموقع على الخريطة ما زال على المكان القديم';

  /// ar-EG: 'الموقع صحيح'
  String get keepLocation => 'الموقع صحيح';

  /// ar-EG: 'تحديث الموقع'
  String get updateLocation => 'تحديث الموقع';
}

// Path: places.suggestedAddress
class Translations$places$suggestedAddress$ar_EG {
  Translations$places$suggestedAddress$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تم إيجاد عنوان مقترح'
  String get found => 'تم إيجاد عنوان مقترح';

  /// ar-EG: 'استخدام العنوان المقترح'
  String get use => 'استخدام العنوان المقترح';

  /// ar-EG: '، '
  String get partSeparator => '، ';
}

// Path: settings.screen
class Translations$settings$screen$ar_EG {
  Translations$settings$screen$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الإعدادات'
  String get title => 'الإعدادات';

  /// ar-EG: 'حفظ'
  String get save => 'حفظ';

  /// ar-EG: 'تم حفظ التغييرات'
  String get saved => 'تم حفظ التغييرات';
}

// Path: settings.appearance
class Translations$settings$appearance$ar_EG {
  Translations$settings$appearance$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'المظهر'
  String get title => 'المظهر';

  /// ar-EG: 'المظهر العام للبرنامج'
  String get subtitle => 'المظهر العام للبرنامج';

  late final Translations$settings$appearance$themeChoice$ar_EG themeChoice =
      Translations$settings$appearance$themeChoice$ar_EG._(_root);

  /// ar-EG: 'تغيير لون البرنامج حسب أسبوع الآلام وفترة الخمسين'
  String get greatFeastTheme =>
      'تغيير لون البرنامج حسب أسبوع الآلام وفترة الخمسين';

  /// ar-EG: 'تغيير'
  String get apply => 'تغيير';
}

// Path: settings.notifications
class Translations$settings$notifications$ar_EG {
  Translations$settings$notifications$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الاشعارات'
  String get title => 'الاشعارات';

  /// ar-EG: 'اعدادات الاشعارات'
  String get subtitle => 'اعدادات الاشعارات';
}

// Path: settings.unsavedChanges
class Translations$settings$unsavedChanges$ar_EG {
  Translations$settings$unsavedChanges$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'هل أنت متأكد من الخروج؟'
  String get title => 'هل أنت متأكد من الخروج؟';

  /// ar-EG: 'لم يتم حفظ التغييرات الجديدة'
  String get explanation => 'لم يتم حفظ التغييرات الجديدة';

  /// ar-EG: 'خروج بدون حفظ'
  String get confirm => 'خروج بدون حفظ';

  /// ar-EG: 'البقاء'
  String get cancel => 'البقاء';
}

// Path: underMaintenance.screen
class Translations$underMaintenance$screen$ar_EG {
  Translations$underMaintenance$screen$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'يتم العمل على بعض التحديثات في الوقت الحالي'
  String get title => 'يتم العمل على بعض التحديثات في الوقت الحالي';
}

// Path: updateUserData.spiritData
class Translations$updateUserData$spiritData$ar_EG {
  Translations$updateUserData$spiritData$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تحديث البيانات الروحية'
  String get title => 'تحديث البيانات الروحية';

  /// ar-EG: 'الخادم مثال حى للنفس التائبة - يمارس التوبة فى حياته الخاصة وفى أصوامه وصلواته ، وحب المسيح المصلوب أبونا بيشوي كامل يرجي مراجعة حياتك الروحية والاهتمام بها'
  String get reminder =>
      'الخادم مثال حى للنفس التائبة - يمارس التوبة فى حياته الخاصة وفى أصوامه وصلواته ، وحب المسيح المصلوب\nأبونا بيشوي كامل\nيرجي مراجعة حياتك الروحية والاهتمام بها';

  /// ar-EG: 'تاريخ أخر تناول'
  String get lastCommunion => 'تاريخ أخر تناول';

  /// ar-EG: 'تاريخ أخر اعتراف'
  String get lastConfession => 'تاريخ أخر اعتراف';

  /// ar-EG: 'حفظ'
  String get save => 'حفظ';

  /// ar-EG: 'جار الحفظ'
  String get saving => 'جار الحفظ';

  /// ar-EG: 'تم بنجاح'
  String get saved => 'تم بنجاح';
}

// Path: updateUserData.dateField
class Translations$updateUserData$dateField$ar_EG {
  Translations$updateUserData$dateField$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'برجاء اختيار ${label: String}'
  String pickDate({required String label}) => 'برجاء اختيار ${label}';

  /// ar-EG: 'يجب أن يكون التاريخ منذ شهرين على الأكثر'
  String get tooOld => 'يجب أن يكون التاريخ منذ شهرين على الأكثر';
}

// Path: updates.forceUpdate
class Translations$updates$forceUpdate$ar_EG {
  Translations$updates$forceUpdate$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'يوجد تحديث جديد متاح!'
  String get title => 'يوجد تحديث جديد متاح!';

  /// ar-EG: 'تحديث الآن'
  String get updateNow => 'تحديث الآن';

  /// ar-EG: 'ما الجديد؟'
  String get whatsNew => 'ما الجديد؟';
}

// Path: updates.outdatedFeature
class Translations$updates$outdatedFeature$ar_EG {
  Translations$updates$outdatedFeature$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'يجب تحديث التطبيق لاستخدام هذه الخاصية'
  String get message => 'يجب تحديث التطبيق لاستخدام هذه الخاصية';

  /// ar-EG: 'تحديث الآن'
  String get updateNow => 'تحديث الآن';
}

// Path: updates.updateBanner
class Translations$updates$updateBanner$ar_EG {
  Translations$updates$updateBanner$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'يوجد تحديث جديد متاح!'
  String get title => 'يوجد تحديث جديد متاح!';

  /// ar-EG: 'تحديث الآن!'
  String get updateNow => 'تحديث الآن!';

  /// ar-EG: 'ما الجديد؟'
  String get whatsNew => 'ما الجديد؟';
}

// Path: userManagement.adminOnDataFields
class Translations$userManagement$adminOnDataFields$ar_EG {
  Translations$userManagement$adminOnDataFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'صلاحيات الإدارة على البيانات'
  String get title => 'صلاحيات الإدارة على البيانات';

  /// ar-EG: 'المنطقة'
  String get area => 'المنطقة';

  /// ar-EG: 'يمكنه تصدير بيانات المنطقة'
  String get areaAllowExport => 'يمكنه تصدير بيانات المنطقة';

  /// ar-EG: 'يمكنه تعديل المنطقة'
  String get areaAllowEdit => 'يمكنه تعديل المنطقة';

  /// ar-EG: 'مسؤول عن خدام المنطقة'
  String get areaAdminOnUsers => 'مسؤول عن خدام المنطقة';

  /// ar-EG: 'الخدمة'
  String get service => 'الخدمة';

  /// ar-EG: 'السنة الدراسية'
  String get serviceStudyYearData => 'السنة الدراسية';

  /// ar-EG: 'نوع المخدومين المسؤول عنهم'
  String get serviceGender => 'نوع المخدومين المسؤول عنهم';

  /// ar-EG: 'يمكنه تصدير بيانات الخدمة'
  String get serviceAllowExport => 'يمكنه تصدير بيانات الخدمة';

  /// ar-EG: 'يمكنه تعديل الخدمة'
  String get serviceAllowEdit => 'يمكنه تعديل الخدمة';

  /// ar-EG: 'يمكنه تسجيل الحضور للمخدومين بالخدمة'
  String get serviceAllowRecordAttendance =>
      'يمكنه تسجيل الحضور للمخدومين بالخدمة';

  /// ar-EG: 'يمكنه تسجيل الحضور للخدام بالخدمة'
  String get serviceAllowRecordServantsAttendance =>
      'يمكنه تسجيل الحضور للخدام بالخدمة';

  /// ar-EG: 'مسؤول عن خدام الخدمة'
  String get serviceAdminOnUsers => 'مسؤول عن خدام الخدمة';

  /// ar-EG: 'يمكنه رؤية وتعديل عائلات المخدومين بالخدمة'
  String get serviceWriteRelatedFamilies =>
      'يمكنه رؤية وتعديل عائلات المخدومين بالخدمة';

  /// ar-EG: 'الفصول'
  String get classes => 'الفصول';

  /// ar-EG: 'المجموعة'
  String get group => 'المجموعة';

  /// ar-EG: 'يمكنه تصدير بيانات المجموعة'
  String get groupAllowExport => 'يمكنه تصدير بيانات المجموعة';

  /// ar-EG: 'يمكنه تعديل المجموعة'
  String get groupAllowEdit => 'يمكنه تعديل المجموعة';

  /// ar-EG: 'يمكنه تسجيل الحضور للمخدومين بالمجموعة'
  String get groupAllowRecordAttendance =>
      'يمكنه تسجيل الحضور للمخدومين بالمجموعة';

  /// ar-EG: 'يمكنه تسجيل الحضور للخدام بالمجموعة'
  String get groupAllowRecordServantsAttendance =>
      'يمكنه تسجيل الحضور للخدام بالمجموعة';

  /// ar-EG: 'مسؤول عن خدام المجموعة'
  String get groupAdminOnUsers => 'مسؤول عن خدام المجموعة';

  /// ar-EG: 'يمكنه رؤية وتعديل عائلات المخدومين بالمجموعة'
  String get groupWriteRelatedFamilies =>
      'يمكنه رؤية وتعديل عائلات المخدومين بالمجموعة';

  /// ar-EG: 'بيانات الخادم'
  String get user => 'بيانات الخادم';
}

// Path: userManagement.usersPermissionsRelFields
class Translations$userManagement$usersPermissionsRelFields$ar_EG {
  Translations$userManagement$usersPermissionsRelFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'صلاحيات المستخدم'
  String get title => 'صلاحيات المستخدم';

  /// ar-EG: 'بيانات الخادم'
  String get user => 'بيانات الخادم';

  /// ar-EG: 'الصلاحية'
  String get permission => 'الصلاحية';
}

// Path: userManagement.userFields
class Translations$userManagement$userFields$ar_EG {
  Translations$userManagement$userFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الخدام'
  String get title => 'الخدام';

  /// ar-EG: 'معرف المستخدم'
  String get uid => 'معرف المستخدم';

  /// ar-EG: 'الاسم'
  String get name => 'الاسم';

  /// ar-EG: 'البريد الإلكتروني'
  String get email => 'البريد الإلكتروني';

  /// ar-EG: 'أخر تحديث للصورة'
  String get photoUpdatedAt => 'أخر تحديث للصورة';

  /// ar-EG: 'مسؤول عن'
  String get adminOn => 'مسؤول عن';

  /// ar-EG: 'أخر تحديث البيانات'
  String get lastEdit => 'أخر تحديث البيانات';

  /// ar-EG: 'بيانات المخدوم'
  String get person => 'بيانات المخدوم';

  /// ar-EG: 'نوع الحساب'
  String get userType => 'نوع الحساب';

  /// ar-EG: 'معرف حساب Firebase'
  String get authId => 'معرف حساب Firebase';
}

// Path: userManagement.userPermissionFields
class Translations$userManagement$userPermissionFields$ar_EG {
  Translations$userManagement$userPermissionFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'صلاحيات المستخدمين'
  String get title => 'صلاحيات المستخدمين';
}

// Path: userManagement.adminGroups
class Translations$userManagement$adminGroups$ar_EG {
  Translations$userManagement$adminGroups$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'بدون مسؤولية'
  String get unscoped => 'بدون مسؤولية';

  /// ar-EG: 'حسابات آلية'
  String get automatedAccounts => 'حسابات آلية';

  /// ar-EG: 'كل السنوات الدراسية'
  String get everyStudyYear => 'كل السنوات الدراسية';

  /// ar-EG: 'مسؤلون'
  String get superAdmins => 'مسؤلون';
}

// Path: userManagement.manageUsers
class Translations$userManagement$manageUsers$ar_EG {
  Translations$userManagement$manageUsers$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'إدارة الخدام'
  String get title => 'إدارة الخدام';

  /// ar-EG: 'لا يوجد بيانات'
  String get empty => 'لا يوجد بيانات';

  /// ar-EG: 'إضافة خادم'
  String get addUser => 'إضافة خادم';

  /// ar-EG: 'عرض كقائمة'
  String get showFlatList => 'عرض كقائمة';

  /// ar-EG: 'تجميع حسب المسؤولية'
  String get showGrouped => 'تجميع حسب المسؤولية';
}

// Path: userManagement.editUser
class Translations$userManagement$editUser$ar_EG {
  Translations$userManagement$editUser$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'إضافة خادم'
  String get createTitle => 'إضافة خادم';

  /// ar-EG: 'تعديل بيانات الخادم'
  String get updateTitle => 'تعديل بيانات الخادم';

  late final Translations$userManagement$editUser$failure$ar_EG failure =
      Translations$userManagement$editUser$failure$ar_EG._(_root);
}

// Path: userManagement.editUserForm
class Translations$userManagement$editUserForm$ar_EG {
  Translations$userManagement$editUserForm$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'المخدوم'
  String get person => 'المخدوم';

  /// ar-EG: 'الحساب'
  String get account => 'الحساب';

  /// ar-EG: 'يجب تفعيل الحساب للسماح للمستخدم بالدخول'
  String get approvalHint => 'يجب تفعيل الحساب للسماح للمستخدم بالدخول';

  /// ar-EG: 'أمين على'
  String get adminOn => 'أمين على';

  /// ar-EG: 'حفظ'
  String get save => 'حفظ';
}

// Path: userManagement.identityFields
class Translations$userManagement$identityFields$ar_EG {
  Translations$userManagement$identityFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الاسم'
  String get name => 'الاسم';

  /// ar-EG: 'البريد الإلكتروني'
  String get email => 'البريد الإلكتروني';

  /// ar-EG: 'سيتم ربط هذا الحساب تلقائياً بأول مستخدم يسجل ويؤكد هذا البريد الإلكتروني'
  String get claimHint =>
      'سيتم ربط هذا الحساب تلقائياً بأول مستخدم يسجل ويؤكد هذا البريد الإلكتروني';
}

// Path: userManagement.personLinkField
class Translations$userManagement$personLinkField$ar_EG {
  Translations$userManagement$personLinkField$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'ربط بمخدوم موجود'
  String get linkExisting => 'ربط بمخدوم موجود';

  /// ar-EG: 'إنشاء مخدوم جديد'
  String get createNew => 'إنشاء مخدوم جديد';

  /// ar-EG: 'المخدوم'
  String get person => 'المخدوم';
}

// Path: userManagement.invitationField
class Translations$userManagement$invitationField$ar_EG {
  Translations$userManagement$invitationField$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'إنشاء دعوة للانضمام'
  String get create => 'إنشاء دعوة للانضمام';
}

// Path: userManagement.invitationExpiry
class Translations$userManagement$invitationExpiry$ar_EG {
  Translations$userManagement$invitationExpiry$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تاريخ انتهاء الدعوة'
  String get title => 'تاريخ انتهاء الدعوة';

  /// ar-EG: 'تغيير تاريخ الانتهاء'
  String get changeTooltip => 'تغيير تاريخ الانتهاء';
}

// Path: userManagement.invitationCode
class Translations$userManagement$invitationCode$ar_EG {
  Translations$userManagement$invitationCode$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'كود الدعوة'
  String get title => 'كود الدعوة';

  /// ar-EG: 'استُخدمت في ${date: String}'
  String claimedAt({required String date}) => 'استُخدمت في ${date}';

  /// ar-EG: 'انتهت في ${date: String}'
  String expiredAt({required String date}) => 'انتهت في ${date}';

  /// ar-EG: 'صالحة حتى ${date: String}'
  String validUntil({required String date}) => 'صالحة حتى ${date}';

  /// ar-EG: 'مشاركة'
  String get share => 'مشاركة';

  /// ar-EG: 'كود الدعوة للانضمام إلى تطبيق خدمة الكنيسة: ${code: String} صالح حتى ${date: String}'
  String shareMessage({required String code, required String date}) =>
      'كود الدعوة للانضمام إلى تطبيق خدمة الكنيسة: ${code}\nصالح حتى ${date}';

  /// ar-EG: 'نسخ'
  String get copy => 'نسخ';
}

// Path: userManagement.accountCard
class Translations$userManagement$accountCard$ar_EG {
  Translations$userManagement$accountCard$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الحساب'
  String get title => 'الحساب';
}

// Path: userManagement.accountBanner
class Translations$userManagement$accountBanner$ar_EG {
  Translations$userManagement$accountBanner$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'بدون بريد إلكتروني'
  String get noEmail => 'بدون بريد إلكتروني';
}

// Path: userManagement.userType
class Translations$userManagement$userType$ar_EG {
  Translations$userManagement$userType$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'يسجّل الحضور تلقائيًا من جهاز البصمة'
  String get fingerprintBot => 'يسجّل الحضور تلقائيًا من جهاز البصمة';

  /// ar-EG: 'يرسل تنبيهات صيانة التطبيق تلقائيًا'
  String get maintenanceBot => 'يرسل تنبيهات صيانة التطبيق تلقائيًا';

  /// ar-EG: 'يعمل تلقائيًا ولا يستخدمه أحد الخدام'
  String get unknownNonHuman => 'يعمل تلقائيًا ولا يستخدمه أحد الخدام';
}

// Path: userManagement.permissionSection
class Translations$userManagement$permissionSection$ar_EG {
  Translations$userManagement$permissionSection$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: '(general) {صلاحيات عامة} (scopeBound) {صلاحيات ضمن نطاق المستخدم}'
  String title({required UserPermissionSection section}) {
    switch (section) {
      case UserPermissionSection.general:
        return 'صلاحيات عامة';
      case UserPermissionSection.scopeBound:
        return 'صلاحيات ضمن نطاق المستخدم';
    }
  }

  /// ar-EG: 'تُطبَّق فقط على الأشخاص الذين يستطيع المستخدم تعديل بياناتهم'
  String get scopeBoundHelper =>
      'تُطبَّق فقط على الأشخاص الذين يستطيع المستخدم تعديل بياناتهم';
}

// Path: userManagement.viewUser
class Translations$userManagement$viewUser$ar_EG {
  Translations$userManagement$viewUser$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'المخدوم المرتبط'
  String get linkedPerson => 'المخدوم المرتبط';

  /// ar-EG: 'احصائيات الحضور'
  String get attendanceStats => 'احصائيات الحضور';

  /// ar-EG: 'أخر تحديث لبيانات الخادم'
  String get lastEdit => 'أخر تحديث لبيانات الخادم';

  /// ar-EG: 'حذف حسابي'
  String get deleteMyAccount => 'حذف حسابي';

  /// ar-EG: 'حساب غير مفعل'
  String get notApproved => 'حساب غير مفعل';

  /// ar-EG: 'يجب تفعيل الحساب للسماح للمستخدم بالدخول'
  String get notApprovedHint => 'يجب تفعيل الحساب للسماح للمستخدم بالدخول';

  /// ar-EG: 'تفعيل الحساب'
  String get approve => 'تفعيل الحساب';

  /// ar-EG: 'إلغاء تفعيل الحساب'
  String get unapprove => 'إلغاء تفعيل الحساب';

  /// ar-EG: 'تعديل'
  String get edit => 'تعديل';

  /// ar-EG: 'لم يتم العثور على الخادم'
  String get notFound => 'لم يتم العثور على الخادم';

  /// ar-EG: 'هل تريد حقا حذف حسابك وجميع البيانات المتعلقة به؟'
  String get deleteAccountFirstTitle =>
      'هل تريد حقا حذف حسابك وجميع البيانات المتعلقة به؟';

  /// ar-EG: 'متابعة'
  String get deleteAccountFirstConfirm => 'متابعة';

  /// ar-EG: 'تأكيد حذف الحساب'
  String get deleteAccountFinalTitle => 'تأكيد حذف الحساب';

  /// ar-EG: 'سيتم حذف حسابك في التطبيق ولا يمكن استرجاعه ولا البيانات المتعلقة به'
  String get deleteAccountFinalExplanation =>
      'سيتم حذف حسابك في التطبيق ولا يمكن استرجاعه ولا البيانات المتعلقة به';

  /// ar-EG: 'حذف حسابي نهائيًا'
  String get deleteAccountFinalConfirm => 'حذف حسابي نهائيًا';

  /// ar-EG: 'تراجع'
  String get deleteAccountFinalCancel => 'تراجع';

  /// ar-EG: 'حدث خطأ أثناء حذف الحساب، يرجى المحاولة لاحقا'
  String get deleteAccountFailed =>
      'حدث خطأ أثناء حذف الحساب، يرجى المحاولة لاحقا';

  /// ar-EG: 'تم حذف الحساب بنجاح'
  String get accountDeleted => 'تم حذف الحساب بنجاح';

  /// ar-EG: 'تم تفعيل الحساب بنجاح'
  String get accountApproved => 'تم تفعيل الحساب بنجاح';

  /// ar-EG: 'حدث خطأ أثناء تفعيل الحساب، يرجى المحاولة لاحقا'
  String get approveFailed => 'حدث خطأ أثناء تفعيل الحساب، يرجى المحاولة لاحقا';

  /// ar-EG: 'هل تريد إلغاء تفعيل هذا الحساب؟'
  String get unapproveTitle => 'هل تريد إلغاء تفعيل هذا الحساب؟';

  /// ar-EG: 'سيتم إلغاء تفعيل حساب ${name: String} ولن يتمكن من الوصول إلى التطبيق'
  String unapproveExplanation({required String name}) =>
      'سيتم إلغاء تفعيل حساب ${name} ولن يتمكن من الوصول إلى التطبيق';

  /// ar-EG: 'إلغاء التفعيل'
  String get unapproveConfirm => 'إلغاء التفعيل';

  /// ar-EG: 'تم إلغاء تفعيل الحساب بنجاح'
  String get accountUnapproved => 'تم إلغاء تفعيل الحساب بنجاح';

  /// ar-EG: 'حدث خطأ أثناء إلغاء تفعيل الحساب، يرجى المحاولة لاحقا'
  String get unapproveFailed =>
      'حدث خطأ أثناء إلغاء تفعيل الحساب، يرجى المحاولة لاحقا';

  /// ar-EG: 'الصلاحيات'
  String get permissions => 'الصلاحيات';

  /// ar-EG: 'لا يملك هذا الخادم صلاحيات محددة'
  String get noPermissions => 'لا يملك هذا الخادم صلاحيات محددة';
}

// Path: userManagement.adminOnDataIndicator
class Translations$userManagement$adminOnDataIndicator$ar_EG {
  Translations$userManagement$adminOnDataIndicator$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'ادارة وتعديل المستخدمين'
  String get manageUsers => 'ادارة وتعديل المستخدمين';

  /// ar-EG: 'رؤية وتعديل عائلات المخدومين'
  String get writeRelatedFamilies => 'رؤية وتعديل عائلات المخدومين';

  /// ar-EG: 'تعديل البيانات'
  String get edit => 'تعديل البيانات';

  /// ar-EG: 'تصدير البيانات'
  String get export => 'تصدير البيانات';

  /// ar-EG: 'تسجيل الحضور لجميع المخدومين'
  String get recordAttendance => 'تسجيل الحضور لجميع المخدومين';

  /// ar-EG: 'تسجيل الحضور لجميع الخدام'
  String get recordServantsAttendance => 'تسجيل الحضور لجميع الخدام';

  /// ar-EG: 'رؤية البيانات'
  String get read => 'رؤية البيانات';
}

// Path: userManagement.adminOnDataWidget
class Translations$userManagement$adminOnDataWidget$ar_EG {
  Translations$userManagement$adminOnDataWidget$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'أمين على مناطق'
  String get areasTitle => 'أمين على مناطق';

  /// ar-EG: 'لا يوجد مناطق محددة'
  String get areasEmpty => 'لا يوجد مناطق محددة';

  /// ar-EG: 'أمين على خدمات'
  String get servicesTitle => 'أمين على خدمات';

  /// ar-EG: 'لا يوجد خدمات محددة'
  String get servicesEmpty => 'لا يوجد خدمات محددة';

  /// ar-EG: 'أمين على مجموعات'
  String get groupsTitle => 'أمين على مجموعات';

  /// ar-EG: 'لا يوجد مجموعات محددة'
  String get groupsEmpty => 'لا يوجد مجموعات محددة';
}

// Path: userManagement.adminScopePermissions
class Translations$userManagement$adminScopePermissions$ar_EG {
  Translations$userManagement$adminScopePermissions$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'ادارة المستخدمين'
  String get manageUsersTitle => 'ادارة المستخدمين';

  /// ar-EG: 'السماح بإضافة وتعديل وحذف المستخدمين في نفس ال${objectLabel: String}'
  String manageUsersSubtitle({required String objectLabel}) =>
      'السماح بإضافة وتعديل وحذف المستخدمين في نفس ال${objectLabel}';

  /// ar-EG: 'تعديل البيانات'
  String get writeDataTitle => 'تعديل البيانات';

  /// ar-EG: 'السماح بتعديل جميع البيانات داخل ال${objectLabel: String}'
  String writeDataSubtitle({required String objectLabel}) =>
      'السماح بتعديل جميع البيانات داخل ال${objectLabel}';

  /// ar-EG: 'تسجيل الحضور لجميع المخدومين'
  String get recordAttendanceTitle => 'تسجيل الحضور لجميع المخدومين';

  /// ar-EG: 'السماح بتسجيل الحضور لجميع المخدومين في ال${objectLabel: String}'
  String recordAttendanceSubtitle({required String objectLabel}) =>
      'السماح بتسجيل الحضور لجميع المخدومين في ال${objectLabel}';

  /// ar-EG: 'تسجيل الحضور لجميع الخدام'
  String get recordServantsAttendanceTitle => 'تسجيل الحضور لجميع الخدام';

  /// ar-EG: 'السماح بتسجيل الحضور لجميع الخدام في ال${objectLabel: String}'
  String recordServantsAttendanceSubtitle({required String objectLabel}) =>
      'السماح بتسجيل الحضور لجميع الخدام في ال${objectLabel}';

  /// ar-EG: 'تصدير البيانات'
  String get exportTitle => 'تصدير البيانات';

  /// ar-EG: 'السماح بتصدير جميع البيانات داخل ال${objectLabel: String}'
  String exportSubtitle({required String objectLabel}) =>
      'السماح بتصدير جميع البيانات داخل ال${objectLabel}';

  /// ar-EG: 'رؤية وتعديل عائلات المخدومين'
  String get writeRelatedFamiliesTitle => 'رؤية وتعديل عائلات المخدومين';

  /// ar-EG: 'السماح برؤية وتعديل جميع أفراد عائلات المخدومين في ال${objectLabel: String}'
  String writeRelatedFamiliesSubtitle({required String objectLabel}) =>
      'السماح برؤية وتعديل جميع أفراد عائلات المخدومين في ال${objectLabel}';
}

// Path: userManagement.adminScopeActions
class Translations$userManagement$adminScopeActions$ar_EG {
  Translations$userManagement$adminScopeActions$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'نسخ الأمانة'
  String get duplicate => 'نسخ الأمانة';

  /// ar-EG: 'إزالة الأمانة'
  String get remove => 'إزالة الأمانة';
}

// Path: userManagement.adminScope
class Translations$userManagement$adminScope$ar_EG {
  Translations$userManagement$adminScope$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'منطقة'
  String get area => 'منطقة';

  /// ar-EG: 'خدمة (${scope: String})'
  String service({required String scope}) => 'خدمة (${scope})';

  /// ar-EG: 'مجموعة'
  String get group => 'مجموعة';

  /// ar-EG: 'جميع السنوات الدراسية'
  String get allStudyYears => 'جميع السنوات الدراسية';

  /// ar-EG: '${studyYear: String} ${gender: String} فقط'
  String serviceScope({required String studyYear, required String gender}) =>
      '${studyYear} ${gender} فقط';
}

// Path: userManagement.servicePermission
class Translations$userManagement$servicePermission$ar_EG {
  Translations$userManagement$servicePermission$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: '(any) {(جميع البيانات داخل الخدمة)} (male) {(جميع البنين في الخدمة)} (female) {(جميع البنات داخل الخدمة)}'
  String everyStudyYear({required Gender gender}) {
    switch (gender) {
      case Gender.any:
        return '(جميع البيانات داخل الخدمة)';
      case Gender.male:
        return '(جميع البنين في الخدمة)';
      case Gender.female:
        return '(جميع البنات داخل الخدمة)';
    }
  }

  late final Translations$userManagement$servicePermission$oneStudyYear$ar_EG
  oneStudyYear =
      Translations$userManagement$servicePermission$oneStudyYear$ar_EG._(_root);
}

// Path: userManagement.serviceScopeFields
class Translations$userManagement$serviceScopeFields$ar_EG {
  Translations$userManagement$serviceScopeFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'جميع السنوات الدراسية في الخدمة'
  String get allStudyYearsInService => 'جميع السنوات الدراسية في الخدمة';

  /// ar-EG: 'السنة الدراسية'
  String get studyYear => 'السنة الدراسية';
}

// Path: userManagement.editAdminOnData
class Translations$userManagement$editAdminOnData$ar_EG {
  Translations$userManagement$editAdminOnData$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'إضافة أمانة جديدة'
  String get add => 'إضافة أمانة جديدة';

  /// ar-EG: 'إضافة أمانة جديدة'
  String get addDialogTitle => 'إضافة أمانة جديدة';

  /// ar-EG: 'المناطق'
  String get tabAreas => 'المناطق';

  /// ar-EG: 'الخدمات'
  String get tabServices => 'الخدمات';

  /// ar-EG: 'المجموعات'
  String get tabGroups => 'المجموعات';
}

// Path: userManagement.passwordReset
class Translations$userManagement$passwordReset$ar_EG {
  Translations$userManagement$passwordReset$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'إرسال رابط إعادة تعيين كلمة المرور'
  String get button => 'إرسال رابط إعادة تعيين كلمة المرور';

  /// ar-EG: 'تم إرسال رابط إعادة تعيين كلمة المرور إلى ${email: String}'
  String sent({required String email}) =>
      'تم إرسال رابط إعادة تعيين كلمة المرور إلى ${email}';

  /// ar-EG: 'حدث خطأ أثناء إرسال رابط إعادة تعيين كلمة المرور، يرجى المحاولة لاحقا'
  String get failed =>
      'حدث خطأ أثناء إرسال رابط إعادة تعيين كلمة المرور، يرجى المحاولة لاحقا';

  /// ar-EG: 'إرسال رابط إعادة تعيين كلمة المرور؟'
  String get confirmTitle => 'إرسال رابط إعادة تعيين كلمة المرور؟';

  /// ar-EG: 'سيتم إرسال رابط إعادة تعيين كلمة المرور إلى ${email: String}'
  String confirmExplanation({required String email}) =>
      'سيتم إرسال رابط إعادة تعيين كلمة المرور إلى ${email}';

  /// ar-EG: 'إرسال'
  String get confirm => 'إرسال';
}

// Path: userManagement.permissionsSet
class Translations$userManagement$permissionsSet$ar_EG {
  Translations$userManagement$permissionsSet$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'لا يوجد صلاحيات'
  String get empty => 'لا يوجد صلاحيات';

  /// ar-EG: '، '
  String get separator => '، ';
}

// Path: notifications.reminders.kodas
class Translations$notifications$reminders$kodas$ar_EG {
  Translations$notifications$reminders$kodas$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'إشعارات القداس'
  String get channelName => 'إشعارات القداس';
}

// Path: notifications.reminders.attendance
class Translations$notifications$reminders$attendance$ar_EG {
  Translations$notifications$reminders$attendance$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'إنذار حضور الاجتماع'
  String get queryName => 'إنذار حضور الاجتماع';

  /// ar-EG: 'إشعارات حضور الاجتماع'
  String get channelName => 'إشعارات حضور الاجتماع';
}

// Path: notifications.reminders.visit
class Translations$notifications$reminders$visit$ar_EG {
  Translations$notifications$reminders$visit$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'إنذار الافتقاد'
  String get queryName => 'إنذار الافتقاد';

  /// ar-EG: 'إشعارات الافتقاد'
  String get channelName => 'إشعارات الافتقاد';
}

// Path: notifications.reminders.confession
class Translations$notifications$reminders$confession$ar_EG {
  Translations$notifications$reminders$confession$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'إنذار الاعتراف'
  String get queryName => 'إنذار الاعتراف';

  /// ar-EG: 'إشعارات الاعتراف'
  String get channelName => 'إشعارات الاعتراف';
}

// Path: notifications.reminders.birthday
class Translations$notifications$reminders$birthday$ar_EG {
  Translations$notifications$reminders$birthday$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'أعياد الميلاد'
  String get queryName => 'أعياد الميلاد';

  /// ar-EG: 'إشعارات أعياد الميلاد'
  String get channelName => 'إشعارات أعياد الميلاد';
}

// Path: settings.appearance.themeChoice
class Translations$settings$appearance$themeChoice$ar_EG {
  Translations$settings$appearance$themeChoice$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'المظهر الداكن'
  String get dark => 'المظهر الداكن';

  /// ar-EG: 'المظهر الفاتح'
  String get light => 'المظهر الفاتح';

  /// ar-EG: 'حسب النظام'
  String get system => 'حسب النظام';
}

// Path: userManagement.editUser.failure
class Translations$userManagement$editUser$failure$ar_EG {
  Translations$userManagement$editUser$failure$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'برجاء إكمال البيانات المطلوبة'
  String get validation => 'برجاء إكمال البيانات المطلوبة';

  /// ar-EG: 'هذا المخدوم مرتبط بحساب آخر بالفعل'
  String get personAlreadyLinked => 'هذا المخدوم مرتبط بحساب آخر بالفعل';

  /// ar-EG: 'البريد الإلكتروني مستخدم بحساب آخر'
  String get emailTaken => 'البريد الإلكتروني مستخدم بحساب آخر';

  /// ar-EG: 'الاسم مستخدم بحساب آخر'
  String get nameTaken => 'الاسم مستخدم بحساب آخر';

  /// ar-EG: 'يجب تعيين المستخدم الجديد أميناً على منطقة أو خدمة أو مجموعة'
  String get scopeRequired =>
      'يجب تعيين المستخدم الجديد أميناً على منطقة أو خدمة أو مجموعة';

  /// ar-EG: 'لا يمكنك إضافة مستخدم خارج نطاق صلاحياتك'
  String get scopeNotManageable => 'لا يمكنك إضافة مستخدم خارج نطاق صلاحياتك';
}

// Path: userManagement.servicePermission.oneStudyYear
class Translations$userManagement$servicePermission$oneStudyYear$ar_EG {
  Translations$userManagement$servicePermission$oneStudyYear$ar_EG._(
    this._root,
  );

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: '(جميع بيانات ${studyYear: String})'
  String any({required String studyYear}) => '(جميع بيانات ${studyYear})';
}
