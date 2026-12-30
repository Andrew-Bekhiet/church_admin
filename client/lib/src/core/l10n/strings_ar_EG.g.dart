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
               'decimalNumber': ValueFormatter(
                 () => NumberFormat('#.##', 'ar_EG'),
               ),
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
  late final Translations$attendanceExport$ar_EG attendanceExport =
      Translations$attendanceExport$ar_EG._(_root);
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
  late final Translations$notebook$ar_EG notebook =
      Translations$notebook$ar_EG._(_root);
  late final Translations$notebookAccount$ar_EG notebookAccount =
      Translations$notebookAccount$ar_EG._(_root);
  late final Translations$notebookAnswers$ar_EG notebookAnswers =
      Translations$notebookAnswers$ar_EG._(_root);
  late final Translations$notebookClass$ar_EG notebookClass =
      Translations$notebookClass$ar_EG._(_root);
  late final Translations$notebookDay$ar_EG notebookDay =
      Translations$notebookDay$ar_EG._(_root);
  late final Translations$notebookLibrary$ar_EG notebookLibrary =
      Translations$notebookLibrary$ar_EG._(_root);
  late final Translations$notebookMedals$ar_EG notebookMedals =
      Translations$notebookMedals$ar_EG._(_root);
  late final Translations$notebookRequests$ar_EG notebookRequests =
      Translations$notebookRequests$ar_EG._(_root);
  late final Translations$notebookRules$ar_EG notebookRules =
      Translations$notebookRules$ar_EG._(_root);
  late final Translations$notebookVerses$ar_EG notebookVerses =
      Translations$notebookVerses$ar_EG._(_root);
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

  /// ar-EG: '(service) {خدام كل السنوات} (group) {خدام المجموعة}'
  String wholeScopeServants({required WholeScope scope}) {
    switch (scope) {
      case WholeScope.service:
        return 'خدام كل السنوات';
      case WholeScope.group:
        return 'خدام المجموعة';
    }
  }

  late final Translations$attendance$groupedRoster$ar_EG groupedRoster =
      Translations$attendance$groupedRoster$ar_EG._(_root);
  late final Translations$attendance$servedStudyYears$ar_EG servedStudyYears =
      Translations$attendance$servedStudyYears$ar_EG._(_root);
  late final Translations$attendance$loadedView$ar_EG loadedView =
      Translations$attendance$loadedView$ar_EG._(_root);
  late final Translations$attendance$rosterRow$ar_EG rosterRow =
      Translations$attendance$rosterRow$ar_EG._(_root);
  late final Translations$attendance$viewOnlyChip$ar_EG viewOnlyChip =
      Translations$attendance$viewOnlyChip$ar_EG._(_root);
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
  late final Translations$attendance$presenceToggle$ar_EG presenceToggle =
      Translations$attendance$presenceToggle$ar_EG._(_root);
  late final Translations$attendance$presenceMark$ar_EG presenceMark =
      Translations$attendance$presenceMark$ar_EG._(_root);
  late final Translations$attendance$communionMark$ar_EG communionMark =
      Translations$attendance$communionMark$ar_EG._(_root);
  late final Translations$attendance$trackRecord$ar_EG trackRecord =
      Translations$attendance$trackRecord$ar_EG._(_root);
}

// Path: attendanceExport
class Translations$attendanceExport$ar_EG {
  Translations$attendanceExport$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations
  late final Translations$attendanceExport$screen$ar_EG screen =
      Translations$attendanceExport$screen$ar_EG._(_root);
  late final Translations$attendanceExport$options$ar_EG options =
      Translations$attendanceExport$options$ar_EG._(_root);
  late final Translations$attendanceExport$period$ar_EG period =
      Translations$attendanceExport$period$ar_EG._(_root);
  late final Translations$attendanceExport$forecast$ar_EG forecast =
      Translations$attendanceExport$forecast$ar_EG._(_root);
  late final Translations$attendanceExport$completed$ar_EG completed =
      Translations$attendanceExport$completed$ar_EG._(_root);
  late final Translations$attendanceExport$failed$ar_EG failed =
      Translations$attendanceExport$failed$ar_EG._(_root);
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
  late final Translations$core$loadFailedView$ar_EG loadFailedView =
      Translations$core$loadFailedView$ar_EG._(_root);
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
  late final Translations$dataAnalysis$breakdown$ar_EG breakdown =
      Translations$dataAnalysis$breakdown$ar_EG._(_root);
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

  /// ar-EG: '(onlyPersons) {المخدومين فقط} (onlyServants) {الخدام فقط} (personsAndServants) {المخدومين والخدام}'
  String audience({required MeetingAudience audience}) {
    switch (audience) {
      case MeetingAudience.onlyPersons:
        return 'المخدومين فقط';
      case MeetingAudience.onlyServants:
        return 'الخدام فقط';
      case MeetingAudience.personsAndServants:
        return 'المخدومين والخدام';
    }
  }

  late final Translations$meetings$punchWindow$ar_EG punchWindow =
      Translations$meetings$punchWindow$ar_EG._(_root);

  /// ar-EG: 'الافتراضي'
  String get defaultMeetingBadge => 'الافتراضي';

  late final Translations$meetings$summaryTile$ar_EG summaryTile =
      Translations$meetings$summaryTile$ar_EG._(_root);
  late final Translations$meetings$meetingsBar$ar_EG meetingsBar =
      Translations$meetings$meetingsBar$ar_EG._(_root);
  late final Translations$meetings$viewMeeting$ar_EG viewMeeting =
      Translations$meetings$viewMeeting$ar_EG._(_root);

  /// ar-EG: 'اجتماع مؤرشف'
  String get archivedNotice => 'اجتماع مؤرشف';

  late final Translations$meetings$factsCard$ar_EG factsCard =
      Translations$meetings$factsCard$ar_EG._(_root);
  late final Translations$meetings$recordingCard$ar_EG recordingCard =
      Translations$meetings$recordingCard$ar_EG._(_root);
  late final Translations$meetings$editMeeting$ar_EG editMeeting =
      Translations$meetings$editMeeting$ar_EG._(_root);

  /// ar-EG: '(nameRequired) {برجاء إدخال اسم الاجتماع} (studyYearRequired) {اختر السنة الدراسية} (weekdayRequired) {اختر يوم الاجتماع} (windowTimesRequired) {أدخل وقت البداية ووقت النهاية} (windowMustEndAfterItStarts) {وقت النهاية يجب أن يكون بعد وقت البداية في نفس اليوم} (communionOverlapsAttendance) {وقت التناول لا يمكن أن يتداخل مع وقت الحضور}'
  String editMeetingError({required MeetingEditError error}) {
    switch (error) {
      case MeetingEditError.nameRequired:
        return 'برجاء إدخال اسم الاجتماع';
      case MeetingEditError.studyYearRequired:
        return 'اختر السنة الدراسية';
      case MeetingEditError.weekdayRequired:
        return 'اختر يوم الاجتماع';
      case MeetingEditError.windowTimesRequired:
        return 'أدخل وقت البداية ووقت النهاية';
      case MeetingEditError.windowMustEndAfterItStarts:
        return 'وقت النهاية يجب أن يكون بعد وقت البداية في نفس اليوم';
      case MeetingEditError.communionOverlapsAttendance:
        return 'وقت التناول لا يمكن أن يتداخل مع وقت الحضور';
    }
  }

  late final Translations$meetings$editAutoAttendance$ar_EG editAutoAttendance =
      Translations$meetings$editAutoAttendance$ar_EG._(_root);
  late final Translations$meetings$meetingActions$ar_EG meetingActions =
      Translations$meetings$meetingActions$ar_EG._(_root);
  late final Translations$meetings$archiveDialog$ar_EG archiveDialog =
      Translations$meetings$archiveDialog$ar_EG._(_root);
}

// Path: messageTemplates
class Translations$messageTemplates$ar_EG {
  Translations$messageTemplates$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations
  late final Translations$messageTemplates$field$ar_EG field =
      Translations$messageTemplates$field$ar_EG._(_root);
}

// Path: notebook
class Translations$notebook$ar_EG {
  Translations$notebook$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: '، '
  String get listSeparator => '، ';

  /// ar-EG: '${value: wholeNumber} من ${goal: wholeNumber}'
  String valueOfGoal({required num value, required num goal}) =>
      '${_root.$meta.types['wholeNumber']!.format(value)} من ${_root.$meta.types['wholeNumber']!.format(goal)}';

  late final Translations$notebook$actions$ar_EG actions =
      Translations$notebook$actions$ar_EG._(_root);
  late final Translations$notebook$statusView$ar_EG statusView =
      Translations$notebook$statusView$ar_EG._(_root);
  late final Translations$notebook$error$ar_EG error =
      Translations$notebook$error$ar_EG._(_root);

  /// ar-EG: '(tooLong) {الكلام أطول من المسموح}'
  String messageError({required ServantMessageError error}) {
    switch (error) {
      case ServantMessageError.tooLong:
        return 'الكلام أطول من المسموح';
    }
  }

  late final Translations$notebook$sessionGate$ar_EG sessionGate =
      Translations$notebook$sessionGate$ar_EG._(_root);
  late final Translations$notebook$tag$ar_EG tag =
      Translations$notebook$tag$ar_EG._(_root);
  late final Translations$notebook$progressButton$ar_EG progressButton =
      Translations$notebook$progressButton$ar_EG._(_root);
  late final Translations$notebook$day$ar_EG day =
      Translations$notebook$day$ar_EG._(_root);

  /// ar-EG: '(none) {لسه مفيش شجرة} (watered) {مروية} (thirsty) {عطشانة} (wilting) {بتذبل} (lastDay) {النهارده آخر يوم لشجرته} (dead) {ماتت}'
  String treeThirst({required TreeThirstState thirst}) {
    switch (thirst) {
      case TreeThirstState.none:
        return 'لسه مفيش شجرة';
      case TreeThirstState.watered:
        return 'مروية';
      case TreeThirstState.thirsty:
        return 'عطشانة';
      case TreeThirstState.wilting:
        return 'بتذبل';
      case TreeThirstState.lastDay:
        return 'النهارده آخر يوم لشجرته';
      case TreeThirstState.dead:
        return 'ماتت';
    }
  }

  /// ar-EG: 'المستوى ${level: wholeNumber}'
  String level({required num level}) =>
      'المستوى ${_root.$meta.types['wholeNumber']!.format(level)}';

  /// ar-EG: '(zero) {${days: wholeNumber} أيام ورا بعض} (one) {أول يوم} (two) {يومين ورا بعض} (few) {${days: wholeNumber} أيام ورا بعض} (other) {${days: wholeNumber} يوم ورا بعض}'
  String streak({required num days}) =>
      (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
        days,
        zero: '${_root.$meta.types['wholeNumber']!.format(days)} أيام ورا بعض',
        one: 'أول يوم',
        two: 'يومين ورا بعض',
        few: '${_root.$meta.types['wholeNumber']!.format(days)} أيام ورا بعض',
        other: '${_root.$meta.types['wholeNumber']!.format(days)} يوم ورا بعض',
      );

  /// ar-EG: 'بند في قانونك'
  String get unknownItem => 'بند في قانونك';

  /// ar-EG: 'شجرة جديدة'
  String get unknownTreeShape => 'شجرة جديدة';

  /// ar-EG: '(prime) {صلاة باكر} (terce) {الساعة التالتة} (sext) {الساعة السادسة} (none) {الساعة التاسعة} (vespers) {صلاة الغروب} (compline) {صلاة النوم} (midnight) {صلاة نصف الليل} (bible) {قراءة الكتاب المقدس} (jesusPrayer) {صلاة يسوع} (metanoia) {الميطانيات} (fasting) {الصوم}'
  String item({required ProgramItem item}) {
    switch (item) {
      case ProgramItem.prime:
        return 'صلاة باكر';
      case ProgramItem.terce:
        return 'الساعة التالتة';
      case ProgramItem.sext:
        return 'الساعة السادسة';
      case ProgramItem.none:
        return 'الساعة التاسعة';
      case ProgramItem.vespers:
        return 'صلاة الغروب';
      case ProgramItem.compline:
        return 'صلاة النوم';
      case ProgramItem.midnight:
        return 'صلاة نصف الليل';
      case ProgramItem.bible:
        return 'قراءة الكتاب المقدس';
      case ProgramItem.jesusPrayer:
        return 'صلاة يسوع';
      case ProgramItem.metanoia:
        return 'الميطانيات';
      case ProgramItem.fasting:
        return 'الصوم';
    }
  }

  late final Translations$notebook$itemShort$ar_EG itemShort =
      Translations$notebook$itemShort$ar_EG._(_root);
  late final Translations$notebook$itemTile$ar_EG itemTile =
      Translations$notebook$itemTile$ar_EG._(_root);
  late final Translations$notebook$itemUnit$ar_EG itemUnit =
      Translations$notebook$itemUnit$ar_EG._(_root);

  /// ar-EG: 'آيات'
  String get verses => 'آيات';

  /// ar-EG: '(sunday) {الأحد} (monday) {الإثنين} (tuesday) {الثلاثاء} (wednesday) {الأربعاء} (thursday) {الخميس} (friday) {الجمعة} (saturday) {السبت}'
  String weekday({required CoreWeekday weekday}) {
    switch (weekday) {
      case CoreWeekday.sunday:
        return 'الأحد';
      case CoreWeekday.monday:
        return 'الإثنين';
      case CoreWeekday.tuesday:
        return 'الثلاثاء';
      case CoreWeekday.wednesday:
        return 'الأربعاء';
      case CoreWeekday.thursday:
        return 'الخميس';
      case CoreWeekday.friday:
        return 'الجمعة';
      case CoreWeekday.saturday:
        return 'السبت';
    }
  }

  /// ar-EG: '(sunday) {أحد} (monday) {اتنين} (tuesday) {تلات} (wednesday) {أربع} (thursday) {خميس} (friday) {جمعة} (saturday) {سبت}'
  String weekdayShort({required CoreWeekday weekday}) {
    switch (weekday) {
      case CoreWeekday.sunday:
        return 'أحد';
      case CoreWeekday.monday:
        return 'اتنين';
      case CoreWeekday.tuesday:
        return 'تلات';
      case CoreWeekday.wednesday:
        return 'أربع';
      case CoreWeekday.thursday:
        return 'خميس';
      case CoreWeekday.friday:
        return 'جمعة';
      case CoreWeekday.saturday:
        return 'سبت';
    }
  }

  /// ar-EG: '(everyDay) {كل يوم} (workWeek) {أيام الأسبوع} (weekend) {الويك إند}'
  String weekdays({required WeekdaySet weekdays}) {
    switch (weekdays) {
      case WeekdaySet.everyDay:
        return 'كل يوم';
      case WeekdaySet.workWeek:
        return 'أيام الأسبوع';
      case WeekdaySet.weekend:
        return 'الويك إند';
    }
  }

  /// ar-EG: 'الأيام'
  String get weekdaysTitle => 'الأيام';

  /// ar-EG: '(seed) {بذرة} (sprout) {برعم} (seedling) {شتلة} (youngTree) {شجرة صغيرة} (leafyTree) {شجرة مورقة} (bigTree) {شجرة كبيرة} (fruitingTree) {شجرة مثمرة} (perennialTree) {شجرة معمّرة}'
  String treeShape({required TreeShape shape}) {
    switch (shape) {
      case TreeShape.seed:
        return 'بذرة';
      case TreeShape.sprout:
        return 'برعم';
      case TreeShape.seedling:
        return 'شتلة';
      case TreeShape.youngTree:
        return 'شجرة صغيرة';
      case TreeShape.leafyTree:
        return 'شجرة مورقة';
      case TreeShape.bigTree:
        return 'شجرة كبيرة';
      case TreeShape.fruitingTree:
        return 'شجرة مثمرة';
      case TreeShape.perennialTree:
        return 'شجرة معمّرة';
    }
  }

  /// ar-EG: 'جاري التحميل'
  String get loading => 'جاري التحميل';

  /// ar-EG: ' و'
  String get andSeparator => ' و';

  late final Translations$notebook$invalid$ar_EG invalid =
      Translations$notebook$invalid$ar_EG._(_root);
  late final Translations$notebook$leaving$ar_EG leaving =
      Translations$notebook$leaving$ar_EG._(_root);

  /// ar-EG: 'الكل'
  String get all => 'الكل';
}

// Path: notebookAccount
class Translations$notebookAccount$ar_EG {
  Translations$notebookAccount$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'حسابي'
  String get title => 'حسابي';

  /// ar-EG: 'تعذر تحميل حسابك'
  String get loadFailed => 'تعذر تحميل حسابك';

  late final Translations$notebookAccount$header$ar_EG header =
      Translations$notebookAccount$header$ar_EG._(_root);
  late final Translations$notebookAccount$claimCode$ar_EG claimCode =
      Translations$notebookAccount$claimCode$ar_EG._(_root);
  late final Translations$notebookAccount$followers$ar_EG followers =
      Translations$notebookAccount$followers$ar_EG._(_root);
  late final Translations$notebookAccount$inbox$ar_EG inbox =
      Translations$notebookAccount$inbox$ar_EG._(_root);
  late final Translations$notebookAccount$notifications$ar_EG notifications =
      Translations$notebookAccount$notifications$ar_EG._(_root);
  late final Translations$notebookAccount$itemReminders$ar_EG itemReminders =
      Translations$notebookAccount$itemReminders$ar_EG._(_root);
}

// Path: notebookAnswers
class Translations$notebookAnswers$ar_EG {
  Translations$notebookAnswers$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: '(text) {كتابة} (verseText) {آية وكتابة}'
  String kind({required AnswerKind kind}) {
    switch (kind) {
      case AnswerKind.text:
        return 'كتابة';
      case AnswerKind.verseText:
        return 'آية وكتابة';
    }
  }

  /// ar-EG: '(private) {خاصة} (shared) {بتوصل لخدامك}'
  String visibility({required AnswerVisibility visibility}) {
    switch (visibility) {
      case AnswerVisibility.private:
        return 'خاصة';
      case AnswerVisibility.shared:
        return 'بتوصل لخدامك';
    }
  }

  late final Translations$notebookAnswers$visibilityToFollower$ar_EG
  visibilityToFollower =
      Translations$notebookAnswers$visibilityToFollower$ar_EG._(_root);

  /// ar-EG: '(private) {لأ، خاصة} (shared) {أيوه}'
  String visibilityChoice({required AnswerVisibility visibility}) {
    switch (visibility) {
      case AnswerVisibility.private:
        return 'لأ، خاصة';
      case AnswerVisibility.shared:
        return 'أيوه';
    }
  }

  late final Translations$notebookAnswers$readers$ar_EG readers =
      Translations$notebookAnswers$readers$ar_EG._(_root);
  late final Translations$notebookAnswers$question$ar_EG question =
      Translations$notebookAnswers$question$ar_EG._(_root);
  late final Translations$notebookAnswers$answer$ar_EG answer =
      Translations$notebookAnswers$answer$ar_EG._(_root);
  late final Translations$notebookAnswers$notSaved$ar_EG notSaved =
      Translations$notebookAnswers$notSaved$ar_EG._(_root);
  late final Translations$notebookAnswers$leaving$ar_EG leaving =
      Translations$notebookAnswers$leaving$ar_EG._(_root);
  late final Translations$notebookAnswers$own$ar_EG own =
      Translations$notebookAnswers$own$ar_EG._(_root);
  late final Translations$notebookAnswers$person$ar_EG person =
      Translations$notebookAnswers$person$ar_EG._(_root);
  late final Translations$notebookAnswers$cohort$ar_EG cohort =
      Translations$notebookAnswers$cohort$ar_EG._(_root);
}

// Path: notebookClass
class Translations$notebookClass$ar_EG {
  Translations$notebookClass$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'فصلي'
  String get title => 'فصلي';

  /// ar-EG: 'تعذر تحميل الفصول'
  String get loadFailed => 'تعذر تحميل الفصول';

  /// ar-EG: 'مفيش فصول متاحة دلوقتي'
  String get noClassesTitle => 'مفيش فصول متاحة دلوقتي';

  /// ar-EG: 'لو عندك خدمة أو فصل في Church Admin هتظهر هنا بعد المزامنة.'
  String get noClassesHint =>
      'لو عندك خدمة أو فصل في Church Admin هتظهر هنا بعد المزامنة.';

  /// ar-EG: '(service) {خدمة} (classCohort) {فصل} (group) {مجموعة} (servants) {متابعة الخدام}'
  String cohortKind({required CoreCohortKind kind}) {
    switch (kind) {
      case CoreCohortKind.service:
        return 'خدمة';
      case CoreCohortKind.classCohort:
        return 'فصل';
      case CoreCohortKind.group:
        return 'مجموعة';
      case CoreCohortKind.servants:
        return 'متابعة الخدام';
    }
  }

  late final Translations$notebookClass$people$ar_EG people =
      Translations$notebookClass$people$ar_EG._(_root);
  late final Translations$notebookClass$followUp$ar_EG followUp =
      Translations$notebookClass$followUp$ar_EG._(_root);
  late final Translations$notebookClass$encouragement$ar_EG encouragement =
      Translations$notebookClass$encouragement$ar_EG._(_root);
  late final Translations$notebookClass$person$ar_EG person =
      Translations$notebookClass$person$ar_EG._(_root);
  late final Translations$notebookClass$memberLookup$ar_EG memberLookup =
      Translations$notebookClass$memberLookup$ar_EG._(_root);
  late final Translations$notebookClass$member$ar_EG member =
      Translations$notebookClass$member$ar_EG._(_root);
  late final Translations$notebookClass$memberDay$ar_EG memberDay =
      Translations$notebookClass$memberDay$ar_EG._(_root);
  late final Translations$notebookClass$lastSevenDays$ar_EG lastSevenDays =
      Translations$notebookClass$lastSevenDays$ar_EG._(_root);
  late final Translations$notebookClass$memberStats$ar_EG memberStats =
      Translations$notebookClass$memberStats$ar_EG._(_root);
  late final Translations$notebookClass$contact$ar_EG contact =
      Translations$notebookClass$contact$ar_EG._(_root);
  late final Translations$notebookClass$memberTile$ar_EG memberTile =
      Translations$notebookClass$memberTile$ar_EG._(_root);
  late final Translations$notebookClass$memberTree$ar_EG memberTree =
      Translations$notebookClass$memberTree$ar_EG._(_root);
  late final Translations$notebookClass$leaderboard$ar_EG leaderboard =
      Translations$notebookClass$leaderboard$ar_EG._(_root);

  /// ar-EG: '(followUp) {المتابعة} (answers) {الإجابات} (requests) {الطلبات} (people) {المخدومين}'
  String tab({required ServantClassTab tab}) {
    switch (tab) {
      case ServantClassTab.followUp:
        return 'المتابعة';
      case ServantClassTab.answers:
        return 'الإجابات';
      case ServantClassTab.requests:
        return 'الطلبات';
      case ServantClassTab.people:
        return 'المخدومين';
    }
  }

  late final Translations$notebookClass$requestsTab$ar_EG requestsTab =
      Translations$notebookClass$requestsTab$ar_EG._(_root);
}

// Path: notebookDay
class Translations$notebookDay$ar_EG {
  Translations$notebookDay$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'نوتتي'
  String get title => 'نوتتي';

  late final Translations$notebookDay$screen$ar_EG screen =
      Translations$notebookDay$screen$ar_EG._(_root);
  late final Translations$notebookDay$appBar$ar_EG appBar =
      Translations$notebookDay$appBar$ar_EG._(_root);
  late final Translations$notebookDay$notice$ar_EG notice =
      Translations$notebookDay$notice$ar_EG._(_root);
  late final Translations$notebookDay$offlineBanner$ar_EG offlineBanner =
      Translations$notebookDay$offlineBanner$ar_EG._(_root);
  late final Translations$notebookDay$header$ar_EG header =
      Translations$notebookDay$header$ar_EG._(_root);
  late final Translations$notebookDay$weekStrip$ar_EG weekStrip =
      Translations$notebookDay$weekStrip$ar_EG._(_root);
  late final Translations$notebookDay$water$ar_EG water =
      Translations$notebookDay$water$ar_EG._(_root);
  late final Translations$notebookDay$checks$ar_EG checks =
      Translations$notebookDay$checks$ar_EG._(_root);
  late final Translations$notebookDay$ringCounter$ar_EG ringCounter =
      Translations$notebookDay$ringCounter$ar_EG._(_root);
  late final Translations$notebookDay$sacraments$ar_EG sacraments =
      Translations$notebookDay$sacraments$ar_EG._(_root);
  late final Translations$notebookDay$tree$ar_EG tree =
      Translations$notebookDay$tree$ar_EG._(_root);
  late final Translations$notebookDay$progressSheet$ar_EG progressSheet =
      Translations$notebookDay$progressSheet$ar_EG._(_root);
}

// Path: notebookLibrary
class Translations$notebookLibrary$ar_EG {
  Translations$notebookLibrary$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'المكتبة'
  String get title => 'المكتبة';

  /// ar-EG: 'تعذر تحميل المكتبة'
  String get loadFailed => 'تعذر تحميل المكتبة';

  /// ar-EG: 'اقرا، وشارك الكتب مع فصلك'
  String get intro => 'اقرا، وشارك الكتب مع فصلك';

  late final Translations$notebookLibrary$stats$ar_EG stats =
      Translations$notebookLibrary$stats$ar_EG._(_root);

  /// ar-EG: 'ضيف كتاب'
  String get addBook => 'ضيف كتاب';

  /// ar-EG: 'مفيش كتب في المكتبة لسه'
  String get emptyTitle => 'مفيش كتب في المكتبة لسه';

  /// ar-EG: 'الكتب اللي بيضيفها الأب الكاهن هتظهر هنا.'
  String get emptyHint => 'الكتب اللي بيضيفها الأب الكاهن هتظهر هنا.';

  late final Translations$notebookLibrary$outcome$ar_EG outcome =
      Translations$notebookLibrary$outcome$ar_EG._(_root);
  late final Translations$notebookLibrary$deleteDialog$ar_EG deleteDialog =
      Translations$notebookLibrary$deleteDialog$ar_EG._(_root);
  late final Translations$notebookLibrary$book$ar_EG book =
      Translations$notebookLibrary$book$ar_EG._(_root);
  late final Translations$notebookLibrary$form$ar_EG form =
      Translations$notebookLibrary$form$ar_EG._(_root);
}

// Path: notebookMedals
class Translations$notebookMedals$ar_EG {
  Translations$notebookMedals$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'أوسمتي'
  String get ownTitle => 'أوسمتي';

  /// ar-EG: 'أوسمة ${name: String}'
  String memberTitle({required String name}) => 'أوسمة ${name}';

  /// ar-EG: 'تعذر تحميل الأوسمة'
  String get loadFailed => 'تعذر تحميل الأوسمة';

  /// ar-EG: '(streak7) {أسبوع ثبات} (streak30) {٣٠ يوم ثبات} (streak100) {١٠٠ يوم ثبات} (streak365) {سنة ثبات} (complete10) {١٠ أيام كاملة} (complete50) {٥٠ يوم كامل} (complete200) {٢٠٠ يوم كامل} (complete500) {٥٠٠ يوم كامل} (treeSeedling) {شتلة} (treeBig) {شجرة كبيرة} (fruit1) {أول ثمرة} (fruit10) {شجرة معمّرة} (level2) {المستوى التاني} (level8) {الأجبية كاملة} (unknown) {وسام}'
  String name({required CoreMedal medal}) {
    switch (medal) {
      case CoreMedal.streak7:
        return 'أسبوع ثبات';
      case CoreMedal.streak30:
        return '٣٠ يوم ثبات';
      case CoreMedal.streak100:
        return '١٠٠ يوم ثبات';
      case CoreMedal.streak365:
        return 'سنة ثبات';
      case CoreMedal.complete10:
        return '١٠ أيام كاملة';
      case CoreMedal.complete50:
        return '٥٠ يوم كامل';
      case CoreMedal.complete200:
        return '٢٠٠ يوم كامل';
      case CoreMedal.complete500:
        return '٥٠٠ يوم كامل';
      case CoreMedal.treeSeedling:
        return 'شتلة';
      case CoreMedal.treeBig:
        return 'شجرة كبيرة';
      case CoreMedal.fruit1:
        return 'أول ثمرة';
      case CoreMedal.fruit10:
        return 'شجرة معمّرة';
      case CoreMedal.level2:
        return 'المستوى التاني';
      case CoreMedal.level8:
        return 'الأجبية كاملة';
      case CoreMedal.unknown:
        return 'وسام';
    }
  }

  /// ar-EG: '(streak7) {تكمّل نوتتك ٧ أيام ورا بعض.} (streak30) {تكمّل نوتتك ٣٠ يوم ورا بعض.} (streak100) {تكمّل نوتتك ١٠٠ يوم ورا بعض.} (streak365) {تكمّل نوتتك ٣٦٥ يوم ورا بعض.} (complete10) {تكمّل ١٠ أيام في نوتتك.} (complete50) {تكمّل ٥٠ يوم في نوتتك.} (complete200) {تكمّل ٢٠٠ يوم في نوتتك.} (complete500) {تكمّل ٥٠٠ يوم في نوتتك.} (treeSeedling) {شجرتك تبقى شتلة.} (treeBig) {شجرتك تبقى شجرة كبيرة.} (fruit1) {شجرتك تطرح أول ثمرها.} (fruit10) {شجرتك توصل لآخر مرحلة.} (level2) {توصل للمستوى التاني.} (level8) {توصل للمستوى التامن.} (unknown) {وسام من النوتة الروحية.}'
  String description({required CoreMedal medal}) {
    switch (medal) {
      case CoreMedal.streak7:
        return 'تكمّل نوتتك ٧ أيام ورا بعض.';
      case CoreMedal.streak30:
        return 'تكمّل نوتتك ٣٠ يوم ورا بعض.';
      case CoreMedal.streak100:
        return 'تكمّل نوتتك ١٠٠ يوم ورا بعض.';
      case CoreMedal.streak365:
        return 'تكمّل نوتتك ٣٦٥ يوم ورا بعض.';
      case CoreMedal.complete10:
        return 'تكمّل ١٠ أيام في نوتتك.';
      case CoreMedal.complete50:
        return 'تكمّل ٥٠ يوم في نوتتك.';
      case CoreMedal.complete200:
        return 'تكمّل ٢٠٠ يوم في نوتتك.';
      case CoreMedal.complete500:
        return 'تكمّل ٥٠٠ يوم في نوتتك.';
      case CoreMedal.treeSeedling:
        return 'شجرتك تبقى شتلة.';
      case CoreMedal.treeBig:
        return 'شجرتك تبقى شجرة كبيرة.';
      case CoreMedal.fruit1:
        return 'شجرتك تطرح أول ثمرها.';
      case CoreMedal.fruit10:
        return 'شجرتك توصل لآخر مرحلة.';
      case CoreMedal.level2:
        return 'توصل للمستوى التاني.';
      case CoreMedal.level8:
        return 'توصل للمستوى التامن.';
      case CoreMedal.unknown:
        return 'وسام من النوتة الروحية.';
    }
  }

  /// ar-EG: '(streak) {الثبات} (completeDays) {الأيام الكاملة} (tree) {الشجرة} (fruits) {الثمر} (level) {المستوى} (other) {أوسمة تانية}'
  String category({required MedalCategory category}) {
    switch (category) {
      case MedalCategory.streak:
        return 'الثبات';
      case MedalCategory.completeDays:
        return 'الأيام الكاملة';
      case MedalCategory.tree:
        return 'الشجرة';
      case MedalCategory.fruits:
        return 'الثمر';
      case MedalCategory.level:
        return 'المستوى';
      case MedalCategory.other:
        return 'أوسمة تانية';
    }
  }

  /// ar-EG: '(bronze) {برونز} (silver) {فضة} (gold) {دهب} (diamond) {ماس}'
  String grade({required MedalGrade grade}) {
    switch (grade) {
      case MedalGrade.bronze:
        return 'برونز';
      case MedalGrade.silver:
        return 'فضة';
      case MedalGrade.gold:
        return 'دهب';
      case MedalGrade.diamond:
        return 'ماس';
    }
  }

  late final Translations$notebookMedals$amount$ar_EG amount =
      Translations$notebookMedals$amount$ar_EG._(_root);
  late final Translations$notebookMedals$earnedBy$ar_EG earnedBy =
      Translations$notebookMedals$earnedBy$ar_EG._(_root);
  late final Translations$notebookMedals$collection$ar_EG collection =
      Translations$notebookMedals$collection$ar_EG._(_root);
  late final Translations$notebookMedals$status$ar_EG status =
      Translations$notebookMedals$status$ar_EG._(_root);
  late final Translations$notebookMedals$tile$ar_EG tile =
      Translations$notebookMedals$tile$ar_EG._(_root);
  late final Translations$notebookMedals$sheet$ar_EG sheet =
      Translations$notebookMedals$sheet$ar_EG._(_root);
}

// Path: notebookRequests
class Translations$notebookRequests$ar_EG {
  Translations$notebookRequests$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الطلبات'
  String get title => 'الطلبات';

  /// ar-EG: 'تعذر تحميل الطلبات'
  String get loadFailed => 'تعذر تحميل الطلبات';

  /// ar-EG: 'مفيش طلبات هنا'
  String get noClassesTitle => 'مفيش طلبات هنا';

  /// ar-EG: 'الطلبات بتوصل لخادم الفصل، ولسه مفيش فصل متسجل ليك.'
  String get noClassesHint =>
      'الطلبات بتوصل لخادم الفصل، ولسه مفيش فصل متسجل ليك.';

  /// ar-EG: 'كل فصولك في مكان واحد'
  String get allClasses => 'كل فصولك في مكان واحد';

  late final Translations$notebookRequests$sections$ar_EG sections =
      Translations$notebookRequests$sections$ar_EG._(_root);
  late final Translations$notebookRequests$bell$ar_EG bell =
      Translations$notebookRequests$bell$ar_EG._(_root);
  late final Translations$notebookRequests$outcome$ar_EG outcome =
      Translations$notebookRequests$outcome$ar_EG._(_root);
  late final Translations$notebookRequests$link$ar_EG link =
      Translations$notebookRequests$link$ar_EG._(_root);
  late final Translations$notebookRequests$rejectLinkDialog$ar_EG
  rejectLinkDialog = Translations$notebookRequests$rejectLinkDialog$ar_EG._(
    _root,
  );
  late final Translations$notebookRequests$joinedByLink$ar_EG joinedByLink =
      Translations$notebookRequests$joinedByLink$ar_EG._(_root);
  late final Translations$notebookRequests$written$ar_EG written =
      Translations$notebookRequests$written$ar_EG._(_root);
  late final Translations$notebookRequests$edit$ar_EG edit =
      Translations$notebookRequests$edit$ar_EG._(_root);
  late final Translations$notebookRequests$rejectEditDialog$ar_EG
  rejectEditDialog = Translations$notebookRequests$rejectEditDialog$ar_EG._(
    _root,
  );
  late final Translations$notebookRequests$studyYear$ar_EG studyYear =
      Translations$notebookRequests$studyYear$ar_EG._(_root);
  late final Translations$notebookRequests$invite$ar_EG invite =
      Translations$notebookRequests$invite$ar_EG._(_root);

  /// ar-EG: 'مش متاح ليك تشوف طلبات الفصل ده.'
  String get notAllowed => 'مش متاح ليك تشوف طلبات الفصل ده.';

  /// ar-EG: '(one) {طلب واحد} (two) {طلبين} (few) {${count: wholeNumber} طلبات} (other) {${count: wholeNumber} طلب}'
  String count({required num count}) =>
      (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
        count,
        one: 'طلب واحد',
        two: 'طلبين',
        few: '${_root.$meta.types['wholeNumber']!.format(count)} طلبات',
        other: '${_root.$meta.types['wholeNumber']!.format(count)} طلب',
      );
}

// Path: notebookRules
class Translations$notebookRules$ar_EG {
  Translations$notebookRules$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: '(program) {قانون المرحلة الافتراضي} (personal) {قانون شخصي} (cohort) {من قانون جماعي} (own) {ضافه لنفسه}'
  String source({required RuleSource source}) {
    switch (source) {
      case RuleSource.program:
        return 'قانون المرحلة الافتراضي';
      case RuleSource.personal:
        return 'قانون شخصي';
      case RuleSource.cohort:
        return 'من قانون جماعي';
      case RuleSource.own:
        return 'ضافه لنفسه';
    }
  }

  late final Translations$notebookRules$ruleName$ar_EG ruleName =
      Translations$notebookRules$ruleName$ar_EG._(_root);
  late final Translations$notebookRules$origin$ar_EG origin =
      Translations$notebookRules$origin$ar_EG._(_root);
  late final Translations$notebookRules$setBy$ar_EG setBy =
      Translations$notebookRules$setBy$ar_EG._(_root);
  late final Translations$notebookRules$summary$ar_EG summary =
      Translations$notebookRules$summary$ar_EG._(_root);
  late final Translations$notebookRules$item$ar_EG item =
      Translations$notebookRules$item$ar_EG._(_root);
  late final Translations$notebookRules$targetStepper$ar_EG targetStepper =
      Translations$notebookRules$targetStepper$ar_EG._(_root);
  late final Translations$notebookRules$ownRule$ar_EG ownRule =
      Translations$notebookRules$ownRule$ar_EG._(_root);
  late final Translations$notebookRules$memberRule$ar_EG memberRule =
      Translations$notebookRules$memberRule$ar_EG._(_root);
  late final Translations$notebookRules$header$ar_EG header =
      Translations$notebookRules$header$ar_EG._(_root);
  late final Translations$notebookRules$editor$ar_EG editor =
      Translations$notebookRules$editor$ar_EG._(_root);
  late final Translations$notebookRules$levelDialog$ar_EG levelDialog =
      Translations$notebookRules$levelDialog$ar_EG._(_root);
  late final Translations$notebookRules$addItem$ar_EG addItem =
      Translations$notebookRules$addItem$ar_EG._(_root);
  late final Translations$notebookRules$customItem$ar_EG customItem =
      Translations$notebookRules$customItem$ar_EG._(_root);
  late final Translations$notebookRules$readingItem$ar_EG readingItem =
      Translations$notebookRules$readingItem$ar_EG._(_root);
  late final Translations$notebookRules$bookPicker$ar_EG bookPicker =
      Translations$notebookRules$bookPicker$ar_EG._(_root);
  late final Translations$notebookRules$groupRules$ar_EG groupRules =
      Translations$notebookRules$groupRules$ar_EG._(_root);
  late final Translations$notebookRules$groupRuleCard$ar_EG groupRuleCard =
      Translations$notebookRules$groupRuleCard$ar_EG._(_root);
  late final Translations$notebookRules$endDialog$ar_EG endDialog =
      Translations$notebookRules$endDialog$ar_EG._(_root);
  late final Translations$notebookRules$groupRuleEditor$ar_EG groupRuleEditor =
      Translations$notebookRules$groupRuleEditor$ar_EG._(_root);
  late final Translations$notebookRules$sourceToItsWriter$ar_EG
  sourceToItsWriter = Translations$notebookRules$sourceToItsWriter$ar_EG._(
    _root,
  );
  late final Translations$notebookRules$sourceTag$ar_EG sourceTag =
      Translations$notebookRules$sourceTag$ar_EG._(_root);
  late final Translations$notebookRules$people$ar_EG people =
      Translations$notebookRules$people$ar_EG._(_root);
  late final Translations$notebookRules$reach$ar_EG reach =
      Translations$notebookRules$reach$ar_EG._(_root);

  /// ar-EG: '(prayers) {الصلوات} (numbers) {أرقام} (questions) {أسئلة} (others) {باقي القانون}'
  String itemSection({required RuleItemSection section}) {
    switch (section) {
      case RuleItemSection.prayers:
        return 'الصلوات';
      case RuleItemSection.numbers:
        return 'أرقام';
      case RuleItemSection.questions:
        return 'أسئلة';
      case RuleItemSection.others:
        return 'باقي القانون';
    }
  }

  late final Translations$notebookRules$levelCard$ar_EG levelCard =
      Translations$notebookRules$levelCard$ar_EG._(_root);
  late final Translations$notebookRules$ownItems$ar_EG ownItems =
      Translations$notebookRules$ownItems$ar_EG._(_root);
  late final Translations$notebookRules$ruleEditor$ar_EG ruleEditor =
      Translations$notebookRules$ruleEditor$ar_EG._(_root);
  late final Translations$notebookRules$saveFailed$ar_EG saveFailed =
      Translations$notebookRules$saveFailed$ar_EG._(_root);
  late final Translations$notebookRules$groupRuleDraft$ar_EG groupRuleDraft =
      Translations$notebookRules$groupRuleDraft$ar_EG._(_root);
}

// Path: notebookVerses
class Translations$notebookVerses$ar_EG {
  Translations$notebookVerses$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: '${book: String} ${chapter: wholeNumber}: ${verse: wholeNumber}'
  String passage({
    required String book,
    required num chapter,
    required num verse,
  }) =>
      '${book} ${_root.$meta.types['wholeNumber']!.format(chapter)}: ${_root.$meta.types['wholeNumber']!.format(verse)}';

  /// ar-EG: '${book: String} ${chapter: wholeNumber}: ${from: wholeNumber} لـ ${to: wholeNumber}'
  String passageRange({
    required String book,
    required num chapter,
    required num from,
    required num to,
  }) =>
      '${book} ${_root.$meta.types['wholeNumber']!.format(chapter)}: ${_root.$meta.types['wholeNumber']!.format(from)} لـ ${_root.$meta.types['wholeNumber']!.format(to)}';

  /// ar-EG: 'آيات ${day: String}'
  String ofDay({required String day}) => 'آيات ${day}';

  /// ar-EG: 'قريتها'
  String get read => 'قريتها';

  /// ar-EG: '(split) {قسّم إصحاح} (byDay) {أحدد كل يوم}'
  String way({required VersesWay way}) {
    switch (way) {
      case VersesWay.split:
        return 'قسّم إصحاح';
      case VersesWay.byDay:
        return 'أحدد كل يوم';
    }
  }

  late final Translations$notebookVerses$sheet$ar_EG sheet =
      Translations$notebookVerses$sheet$ar_EG._(_root);
  late final Translations$notebookVerses$picker$ar_EG picker =
      Translations$notebookVerses$picker$ar_EG._(_root);
  late final Translations$notebookVerses$split$ar_EG split =
      Translations$notebookVerses$split$ar_EG._(_root);
  late final Translations$notebookVerses$dated$ar_EG dated =
      Translations$notebookVerses$dated$ar_EG._(_root);
  late final Translations$notebookVerses$datedError$ar_EG datedError =
      Translations$notebookVerses$datedError$ar_EG._(_root);
  late final Translations$notebookVerses$outsideDates$ar_EG outsideDates =
      Translations$notebookVerses$outsideDates$ar_EG._(_root);
  late final Translations$notebookVerses$refused$ar_EG refused =
      Translations$notebookVerses$refused$ar_EG._(_root);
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
  late final Translations$people$disciplineFields$ar_EG disciplineFields =
      Translations$people$disciplineFields$ar_EG._(_root);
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
  late final Translations$people$disciplineDetail$ar_EG disciplineDetail =
      Translations$people$disciplineDetail$ar_EG._(_root);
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

  /// ar-EG: '(approved) {حساب مفعل} (manageAllUsers) {إدارة جميع الخدام} (onboardUsers) {إضافة حسابات الخدام} (readAllData) {رؤية جميع البيانات} (writeAllData) {تعديل جميع البيانات} (exportAllData) {تصدير جميع البيانات} (exportAllAttendance) {تصدير حضور جميع الاجتماعات} (recordAllAttendance) {تسجيل الحضور لجميع المخدومين} (recordAllServantsAttendance) {تسجيل الحضور لجميع الخدام} (deleteData) {حذف البيانات} (recoverDeleted) {استرجاع المحذوفات} (changeDataChecks) {تعديل حالة اكتمال البيانات} (manageFingerprintIds) {إدارة أرقام البصمة} (appMaintenance) {صيانة التطبيق} (screenCaptureNotifications) {استلام إشعارات تصوير الشاشة}'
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
      case UserPermission.exportAllAttendance:
        return 'تصدير حضور جميع الاجتماعات';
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

  /// ar-EG: '${totalCount: wholeNumber} من ${typeLabel: String}'
  String count({required num totalCount, required String typeLabel}) =>
      '${_root.$meta.types['wholeNumber']!.format(totalCount)} من ${typeLabel}';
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

  /// ar-EG: 'على بعد ${meters: decimalNumber} متر من'
  String withinDistance({required num meters}) =>
      'على بعد ${_root.$meta.types['decimalNumber']!.format(meters)} متر من';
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

  /// ar-EG: 'لم تعد لديك صلاحية تسجيل الحضور'
  String get recordingRightLost => 'لم تعد لديك صلاحية تسجيل الحضور';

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

// Path: attendance.servedStudyYears
class Translations$attendance$servedStudyYears$ar_EG {
  Translations$attendance$servedStudyYears$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'أيضًا في ${name: String}'
  String alsoIn({required String name}) => 'أيضًا في ${name}';

  /// ar-EG: '(few) {يخدم ${count: wholeNumber} سنوات} (other) {يخدم ${count: wholeNumber} سنة}'
  String count({required num count}) =>
      (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
        count,
        few: 'يخدم ${_root.$meta.types['wholeNumber']!.format(count)} سنوات',
        other: 'يخدم ${_root.$meta.types['wholeNumber']!.format(count)} سنة',
      );
}

// Path: attendance.loadedView
class Translations$attendance$loadedView$ar_EG {
  Translations$attendance$loadedView$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تعذر تحميل قائمة الحضور'
  String get loadFailed => 'تعذر تحميل قائمة الحضور';

  /// ar-EG: 'لا يوجد مخدومين'
  String get noPersons => 'لا يوجد مخدومين';

  /// ar-EG: 'يمكنك الآن تعديل حضور هذا اليوم'
  String get oldDayEditingStarted => 'يمكنك الآن تعديل حضور هذا اليوم';
}

// Path: attendance.rosterRow
class Translations$attendance$rosterRow$ar_EG {
  Translations$attendance$rosterRow$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'فتح البيانات'
  String get openDetailsHint => 'فتح البيانات';
}

// Path: attendance.viewOnlyChip
class Translations$attendance$viewOnlyChip$ar_EG {
  Translations$attendance$viewOnlyChip$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'للعرض'
  String get label => 'للعرض';

  /// ar-EG: 'للعرض فقط، ليست لديك صلاحية تسجيل الحضور'
  String get withoutRight => 'للعرض فقط، ليست لديك صلاحية تسجيل الحضور';

  /// ar-EG: 'للعرض فقط. للتعديل، اختر «تعديل حضور هذا اليوم» من القائمة'
  String get oldDay =>
      'للعرض فقط. للتعديل، اختر «${_root.attendance.overflowMenu.startOldDayEditing}» من القائمة';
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

  /// ar-EG: 'تعديل حضور هذا اليوم'
  String get startOldDayEditing => 'تعديل حضور هذا اليوم';

  /// ar-EG: 'إنهاء التعديل'
  String get endOldDayEditing => 'إنهاء التعديل';

  /// ar-EG: 'تسجيل التناول'
  String get recordCommunion => 'تسجيل التناول';

  /// ar-EG: 'بجانب الحضور لهذا الاجتماع'
  String get recordCommunionHint => 'بجانب الحضور لهذا الاجتماع';

  /// ar-EG: 'اختر «تعديل حضور هذا اليوم» أولًا لتغييره'
  String get recordCommunionNeedsEditing =>
      'اختر «${_root.attendance.overflowMenu.startOldDayEditing}» أولًا لتغييره';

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

  /// ar-EG: '${days: wholeNumber} يوم'
  String days({required num days}) =>
      '${_root.$meta.types['wholeNumber']!.format(days)} يوم';

  /// ar-EG: 'احصائيات الحضور'
  String get analysis => 'احصائيات الحضور';

  /// ar-EG: 'تصدير الحضور'
  String get exportAttendance => 'تصدير الحضور';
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

  /// ar-EG: '${present: wholeNumber} حاضر | ${absent: wholeNumber} غائب | ${total: wholeNumber} الكل'
  String counts({
    required num present,
    required num absent,
    required num total,
  }) =>
      '${_root.$meta.types['wholeNumber']!.format(present)} حاضر | ${_root.$meta.types['wholeNumber']!.format(absent)} غائب | ${_root.$meta.types['wholeNumber']!.format(total)} الكل';

  /// ar-EG: '– حاضر | – غائب | ${total: wholeNumber} الكل'
  String countsBeforeRecordsArrive({required num total}) =>
      '– حاضر | – غائب | ${_root.$meta.types['wholeNumber']!.format(total)} الكل';
}

// Path: attendance.presenceToggle
class Translations$attendance$presenceToggle$ar_EG {
  Translations$attendance$presenceToggle$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'حضور'
  String get label => 'حضور';

  /// ar-EG: 'حضور ${name: String}'
  String semantics({required String name}) => 'حضور ${name}';
}

// Path: attendance.presenceMark
class Translations$attendance$presenceMark$ar_EG {
  Translations$attendance$presenceMark$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'غائب'
  String get absent => 'غائب';

  /// ar-EG: 'حاضر، ${time: String}'
  String presentAt({required String time}) => 'حاضر، ${time}';
}

// Path: attendance.communionMark
class Translations$attendance$communionMark$ar_EG {
  Translations$attendance$communionMark$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تناول'
  String get taken => 'تناول';

  /// ar-EG: 'لم يُسجَّل تناول'
  String get notRecorded => 'لم يُسجَّل تناول';
}

// Path: attendance.trackRecord
class Translations$attendance$trackRecord$ar_EG {
  Translations$attendance$trackRecord$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'غياب ${count: wholeNumber} مرة'
  String absence({required num count}) =>
      'غياب ${_root.$meta.types['wholeNumber']!.format(count)} مرة';

  /// ar-EG: 'اليوم'
  String get today => 'اليوم';

  /// ar-EG: 'أمس'
  String get yesterday => 'أمس';

  /// ar-EG: 'منذ ${days: wholeNumber} يوم'
  String daysAgo({required num days}) =>
      'منذ ${_root.$meta.types['wholeNumber']!.format(days)} يوم';

  /// ar-EG: 'منذ ${weeks: wholeNumber} أسبوع'
  String weeksAgo({required num weeks}) =>
      'منذ ${_root.$meta.types['wholeNumber']!.format(weeks)} أسبوع';
}

// Path: attendanceExport.screen
class Translations$attendanceExport$screen$ar_EG {
  Translations$attendanceExport$screen$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تصدير الحضور'
  String get title => 'تصدير الحضور';
}

// Path: attendanceExport.options
class Translations$attendanceExport$options$ar_EG {
  Translations$attendanceExport$options$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الفئة'
  String get audienceTitle => 'الفئة';

  /// ar-EG: 'السنوات الدراسية'
  String get studyYearsTitle => 'السنوات الدراسية';

  /// ar-EG: 'الكل'
  String get allStudyYears => 'الكل';

  /// ar-EG: 'النوع'
  String get genderTitle => 'النوع';

  /// ar-EG: '(onlyPersons) {المخدومين} (onlyServants) {الخدام} (personsAndServants) {الكل}'
  String audience({required MeetingAudience audience}) {
    switch (audience) {
      case MeetingAudience.onlyPersons:
        return 'المخدومين';
      case MeetingAudience.onlyServants:
        return 'الخدام';
      case MeetingAudience.personsAndServants:
        return 'الكل';
    }
  }
}

// Path: attendanceExport.period
class Translations$attendanceExport$period$ar_EG {
  Translations$attendanceExport$period$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الفترة'
  String get label => 'الفترة';

  /// ar-EG: 'من ${start: String} إلى ${end: String}'
  String range({required String start, required String end}) =>
      'من ${start}\nإلى ${end}';
}

// Path: attendanceExport.forecast
class Translations$attendanceExport$forecast$ar_EG {
  Translations$attendanceExport$forecast$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'جاري حساب ما سيضمه الملف...'
  String get counting => 'جاري حساب ما سيضمه الملف...';

  /// ar-EG: '، '
  String get separator => '، ';

  /// ar-EG: '(one) {يوم اجتماع واحد} (two) {يومين اجتماع} (few) {${count: wholeNumber} أيام اجتماع} (other) {${count: wholeNumber} يوم اجتماع}'
  String heldDays({required num count}) =>
      (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
        count,
        one: 'يوم اجتماع واحد',
        two: 'يومين اجتماع',
        few: '${_root.$meta.types['wholeNumber']!.format(count)} أيام اجتماع',
        other: '${_root.$meta.types['wholeNumber']!.format(count)} يوم اجتماع',
      );

  /// ar-EG: 'مخدومين ليسوا في الكشف الآن'
  String get onlyFormerPersons => 'مخدومين ليسوا في الكشف الآن';

  /// ar-EG: '(zero) {بدون مخدومين} (one) {مخدوم واحد} (two) {مخدومَين} (few) {${count: wholeNumber} مخدومين} (many) {${count: wholeNumber} مخدومًا} (other) {${count: wholeNumber} مخدوم}'
  String persons({required num count}) =>
      (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
        count,
        zero: 'بدون مخدومين',
        one: 'مخدوم واحد',
        two: 'مخدومَين',
        few: '${_root.$meta.types['wholeNumber']!.format(count)} مخدومين',
        many: '${_root.$meta.types['wholeNumber']!.format(count)} مخدومًا',
        other: '${_root.$meta.types['wholeNumber']!.format(count)} مخدوم',
      );

  /// ar-EG: '(zero) {بدون خدام} (one) {خادم واحد} (two) {خادمَين} (few) {${count: wholeNumber} خدام} (many) {${count: wholeNumber} خادمًا} (other) {${count: wholeNumber} خادم}'
  String servants({required num count}) =>
      (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
        count,
        zero: 'بدون خدام',
        one: 'خادم واحد',
        two: 'خادمَين',
        few: '${_root.$meta.types['wholeNumber']!.format(count)} خدام',
        many: '${_root.$meta.types['wholeNumber']!.format(count)} خادمًا',
        other: '${_root.$meta.types['wholeNumber']!.format(count)} خادم',
      );

  /// ar-EG: 'والخدام'
  String get uncountedServants => 'والخدام';

  /// ar-EG: 'تعذر حساب ما سيضمه الملف'
  String get countFailed => 'تعذر حساب ما سيضمه الملف';

  /// ar-EG: 'يمكنك التصدير على أي حال'
  String get countFailedHint => 'يمكنك التصدير على أي حال';

  /// ar-EG: 'الفترة أطول من سنة'
  String get periodTooLong => 'الفترة أطول من سنة';

  /// ar-EG: 'اختر فترة لا تزيد عن سنة للمتابعة'
  String get periodTooLongHint => 'اختر فترة لا تزيد عن سنة للمتابعة';

  /// ar-EG: 'لا يوجد حضور مسجل في هذه الفترة'
  String get withoutDays => 'لا يوجد حضور مسجل في هذه الفترة';

  /// ar-EG: 'اختر فترة أخرى للمتابعة'
  String get withoutDaysHint => 'اختر فترة أخرى للمتابعة';

  /// ar-EG: 'لا يوجد أحد بهذه الاختيارات'
  String get withoutPeople => 'لا يوجد أحد بهذه الاختيارات';

  /// ar-EG: 'غيّر السنة الدراسية أو النوع للمتابعة'
  String get withoutPeopleFilteredHint =>
      'غيّر السنة الدراسية أو النوع للمتابعة';

  /// ar-EG: 'بدء التصدير'
  String get start => 'بدء التصدير';
}

// Path: attendanceExport.completed
class Translations$attendanceExport$completed$ar_EG {
  Translations$attendanceExport$completed$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تم تصدير الحضور بنجاح'
  String get title => 'تم تصدير الحضور بنجاح';

  /// ar-EG: 'فتح الملف'
  String get open => 'فتح الملف';

  /// ar-EG: 'مشاركة الملف'
  String get share => 'مشاركة الملف';

  /// ar-EG: 'تصدير ملف آخر'
  String get exportAnother => 'تصدير ملف آخر';

  /// ar-EG: 'تعذر فتح الملف. تأكد من وجود تطبيق يفتح ملفات Excel، أو شارك الملف.'
  String get notOpened =>
      'تعذر فتح الملف. تأكد من وجود تطبيق يفتح ملفات Excel، أو شارك الملف.';
}

// Path: attendanceExport.failed
class Translations$attendanceExport$failed$ar_EG {
  Translations$attendanceExport$failed$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تعذر تصدير الحضور'
  String get title => 'تعذر تصدير الحضور';

  /// ar-EG: '(offline) {تحقق من الاتصال بالإنترنت ثم حاول مرة أخرى. اختياراتك محفوظة.} (timedOut) {استغرق تجهيز الملف وقتًا أطول من المسموح. اختر فترة أقصر ثم حاول مرة أخرى.} (permissionDenied) {ليس لديك صلاحية تصدير حضور هذا الاجتماع.} (noAttendanceDays) {حدث خطأ أثناء تجهيز الملف. حاول مرة أخرى.} (noMatchingPeople) {حدث خطأ أثناء تجهيز الملف. حاول مرة أخرى.} (unknown) {حدث خطأ أثناء تجهيز الملف. حاول مرة أخرى.}'
  String details({required AttendanceExportFailure failure}) {
    switch (failure) {
      case AttendanceExportFailure.offline:
        return 'تحقق من الاتصال بالإنترنت ثم حاول مرة أخرى.\nاختياراتك محفوظة.';
      case AttendanceExportFailure.timedOut:
        return 'استغرق تجهيز الملف وقتًا أطول من المسموح.\nاختر فترة أقصر ثم حاول مرة أخرى.';
      case AttendanceExportFailure.permissionDenied:
        return 'ليس لديك صلاحية تصدير حضور هذا الاجتماع.';
      case AttendanceExportFailure.noAttendanceDays:
        return 'حدث خطأ أثناء تجهيز الملف. حاول مرة أخرى.';
      case AttendanceExportFailure.noMatchingPeople:
        return 'حدث خطأ أثناء تجهيز الملف. حاول مرة أخرى.';
      case AttendanceExportFailure.unknown:
        return 'حدث خطأ أثناء تجهيز الملف. حاول مرة أخرى.';
    }
  }

  /// ar-EG: 'إعادة المحاولة'
  String get retry => 'إعادة المحاولة';

  /// ar-EG: 'تعديل الاختيارات'
  String get editOptions => 'تعديل الاختيارات';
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

  /// ar-EG: 'تتكون من على الأقل ${count: wholeNumber} حروف'
  String minLength({required num count}) =>
      'تتكون من على الأقل ${_root.$meta.types['wholeNumber']!.format(count)} حروف';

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

  /// ar-EG: 'يجب ان يتم الموافقة على دخولك للبيانات من قبل أحد المشرفين أو المسؤولين في البرنامج'
  String get explanation =>
      'يجب ان يتم الموافقة على دخولك للبيانات من قبل أحد المشرفين أو المسؤولين في البرنامج';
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

  /// ar-EG: 'تعذر حفظ التغيير، ربما حُذفت هذه البيانات أو لم تعد لديك صلاحية تعديلها كود الخطأ: ${code: String}'
  String changeRefused({required String code}) =>
      'تعذر حفظ التغيير، ربما حُذفت هذه البيانات أو لم تعد لديك صلاحية تعديلها\nكود الخطأ: ${code}';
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

// Path: core.loadFailedView
class Translations$core$loadFailedView$ar_EG {
  Translations$core$loadFailedView$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'إعادة المحاولة'
  String get retry => 'إعادة المحاولة';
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

  /// ar-EG: 'تصدير الحضور'
  String get exportAttendance => 'تصدير الحضور';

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

  /// ar-EG: 'يوم واحد'
  String get singleDay => 'يوم واحد';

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

  /// ar-EG: 'الاجتماعات (${selected: wholeNumber}/${total: wholeNumber})'
  String chip({required num selected, required num total}) =>
      'الاجتماعات (${_root.$meta.types['wholeNumber']!.format(selected)}/${_root.$meta.types['wholeNumber']!.format(total)})';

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

  /// ar-EG: 'حضر ${attended: wholeNumber} من ${held: wholeNumber} يوم'
  String attended({required num attended, required num held}) =>
      'حضر ${_root.$meta.types['wholeNumber']!.format(attended)} من ${_root.$meta.types['wholeNumber']!.format(held)} يوم';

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

  /// ar-EG: 'من أصل ${count: wholeNumber}'
  String outOf({required num count}) =>
      'من أصل ${_root.$meta.types['wholeNumber']!.format(count)}';

  /// ar-EG: 'أعلى فصل حضورًا'
  String get topClass => 'أعلى فصل حضورًا';

  /// ar-EG: 'أقل فصل حضورًا'
  String get lowestClass => 'أقل فصل حضورًا';
}

// Path: dataAnalysis.breakdown
class Translations$dataAnalysis$breakdown$ar_EG {
  Translations$dataAnalysis$breakdown$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: '${attended: wholeNumber} من ${expected: wholeNumber}'
  String counts({required num attended, required num expected}) =>
      '${_root.$meta.types['wholeNumber']!.format(attended)} من ${_root.$meta.types['wholeNumber']!.format(expected)}';

  /// ar-EG: 'خدام ${attended: wholeNumber} من ${expected: wholeNumber}'
  String menServants({required num attended, required num expected}) =>
      'خدام ${_root.$meta.types['wholeNumber']!.format(attended)} من ${_root.$meta.types['wholeNumber']!.format(expected)}';

  /// ar-EG: 'خادمات ${attended: wholeNumber} من ${expected: wholeNumber}'
  String womenServants({required num attended, required num expected}) =>
      'خادمات ${_root.$meta.types['wholeNumber']!.format(attended)} من ${_root.$meta.types['wholeNumber']!.format(expected)}';

  /// ar-EG: 'الإجمالي'
  String get total => 'الإجمالي';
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

  /// ar-EG: 'اكتمال البيانات: ${percent: wholeNumber}٪'
  String incomplete({required num percent}) =>
      'اكتمال البيانات: ${_root.$meta.types['wholeNumber']!.format(percent)}٪';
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

  /// ar-EG: 'اجتاز ${passed: wholeNumber} من ${total: wholeNumber} فحوصات'
  String passedSummary({required num passed, required num total}) =>
      'اجتاز ${_root.$meta.types['wholeNumber']!.format(passed)} من ${_root.$meta.types['wholeNumber']!.format(total)} فحوصات';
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

  /// ar-EG: '${count: wholeNumber} مخدوم'
  String personsCount({required num count}) =>
      '${_root.$meta.types['wholeNumber']!.format(count)} مخدوم';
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

// Path: meetings.punchWindow
class Translations$meetings$punchWindow$ar_EG {
  Translations$meetings$punchWindow$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'من'
  String get start => 'من';

  /// ar-EG: 'إلى'
  String get end => 'إلى';

  /// ar-EG: 'من ${start: String} إلى ${end: String}'
  String label({required String start, required String end}) =>
      'من ${start} إلى ${end}';
}

// Path: meetings.summaryTile
class Translations$meetings$summaryTile$ar_EG {
  Translations$meetings$summaryTile$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: '${weekday: String}، ${window: String}'
  String punchTimes({required String weekday, required String window}) =>
      '${weekday}، ${window}';
}

// Path: meetings.meetingsBar
class Translations$meetings$meetingsBar$ar_EG {
  Translations$meetings$meetingsBar$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تسجيل الحضور'
  String get recordAttendance => 'تسجيل الحضور';

  /// ar-EG: 'عرض الحضور'
  String get viewAttendance => 'عرض الحضور';

  /// ar-EG: 'الاحصائيات'
  String get statistics => 'الاحصائيات';

  /// ar-EG: 'الاجتماعات'
  String get meetings => 'الاجتماعات';

  /// ar-EG: 'الاجتماعات (${count: wholeNumber})'
  String meetingsCount({required num count}) =>
      'الاجتماعات (${_root.$meta.types['wholeNumber']!.format(count)})';

  /// ar-EG: 'إضافة اجتماع'
  String get add => 'إضافة اجتماع';

  /// ar-EG: 'اجتماعات مؤرشفة (${count: wholeNumber})'
  String archivedCount({required num count}) =>
      'اجتماعات مؤرشفة (${_root.$meta.types['wholeNumber']!.format(count)})';
}

// Path: meetings.viewMeeting
class Translations$meetings$viewMeeting$ar_EG {
  Translations$meetings$viewMeeting$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تفاصيل الاجتماع'
  String get title => 'تفاصيل الاجتماع';

  /// ar-EG: 'تعديل'
  String get edit => 'تعديل';

  /// ar-EG: 'لم يتم العثور على الاجتماع'
  String get notFound => 'لم يتم العثور على الاجتماع';

  /// ar-EG: 'تعذر تحميل الاجتماع'
  String get loadFailed => 'تعذر تحميل الاجتماع';
}

// Path: meetings.factsCard
class Translations$meetings$factsCard$ar_EG {
  Translations$meetings$factsCard$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'من يحضر الاجتماع'
  String get audience => 'من يحضر الاجتماع';

  /// ar-EG: 'المجموعة'
  String get group => 'المجموعة';

  /// ar-EG: 'الخدمة'
  String get service => 'الخدمة';

  /// ar-EG: 'السنة الدراسية'
  String get studyYear => 'السنة الدراسية';

  /// ar-EG: 'كل السنوات'
  String get allStudyYears => 'كل السنوات';

  /// ar-EG: 'النوع'
  String get gender => 'النوع';

  /// ar-EG: 'لا يوجد'
  String get noOwner => 'لا يوجد';
}

// Path: meetings.recordingCard
class Translations$meetings$recordingCard$ar_EG {
  Translations$meetings$recordingCard$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تسجيل التناول بجانب الحضور'
  String get showsCommunionCheckbox => 'تسجيل التناول بجانب الحضور';

  /// ar-EG: 'التسجيل التلقائي بالبصمة'
  String get autoAttendance => 'التسجيل التلقائي بالبصمة';

  /// ar-EG: 'غير مفعّل'
  String get autoAttendanceOff => 'غير مفعّل';

  /// ar-EG: '${weekday: String}، بتوقيت القاهرة'
  String weekdayInCairoTime({required String weekday}) =>
      '${weekday}، بتوقيت القاهرة';

  /// ar-EG: 'وقت بصمة الحضور'
  String get attendanceWindow => 'وقت بصمة الحضور';

  /// ar-EG: 'وقت بصمة التناول'
  String get communionWindow => 'وقت بصمة التناول';

  /// ar-EG: 'لا يوجد'
  String get noCommunionWindow => 'لا يوجد';

  /// ar-EG: 'تسجيل حضور الخدام بالبصمة'
  String get recordsServants => 'تسجيل حضور الخدام بالبصمة';

  /// ar-EG: 'نعم'
  String get yes => 'نعم';

  /// ar-EG: 'لا'
  String get no => 'لا';
}

// Path: meetings.editMeeting
class Translations$meetings$editMeeting$ar_EG {
  Translations$meetings$editMeeting$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'اجتماع جديد'
  String get createTitle => 'اجتماع جديد';

  /// ar-EG: 'تعديل الاجتماع'
  String get editTitle => 'تعديل الاجتماع';

  /// ar-EG: 'الاسم'
  String get name => 'الاسم';

  /// ar-EG: 'اسم الاجتماع'
  String get nameHint => 'اسم الاجتماع';

  /// ar-EG: 'من يحضر الاجتماع'
  String get audience => 'من يحضر الاجتماع';

  /// ar-EG: 'السنة الدراسية'
  String get studyYear => 'السنة الدراسية';

  /// ar-EG: 'اتركها فارغة إذا كان الاجتماع لكل السنوات الدراسية في ${service: String}'
  String studyYearHint({required String service}) =>
      'اتركها فارغة إذا كان الاجتماع لكل السنوات الدراسية في ${service}';
}

// Path: meetings.editAutoAttendance
class Translations$meetings$editAutoAttendance$ar_EG {
  Translations$meetings$editAutoAttendance$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تفعيل التسجيل التلقائي بالبصمة'
  String get enable => 'تفعيل التسجيل التلقائي بالبصمة';

  /// ar-EG: 'سيُحذف الموعد عند الحفظ'
  String get scheduleRemoval => 'سيُحذف الموعد عند الحفظ';

  /// ar-EG: 'إيقافه يحتاج صلاحية تسجيل كل من يشملهم'
  String get turnOffRefusal => 'إيقافه يحتاج صلاحية تسجيل كل من يشملهم';

  /// ar-EG: 'كل المواعيد بتوقيت القاهرة'
  String get allTimesInCairoTime => 'كل المواعيد بتوقيت القاهرة';

  /// ar-EG: 'يوم الاجتماع'
  String get weekday => 'يوم الاجتماع';

  /// ar-EG: 'وقت بصمة الحضور'
  String get attendanceWindow => 'وقت بصمة الحضور';

  /// ar-EG: 'وقت بصمة التناول'
  String get communionWindow => 'وقت بصمة التناول';

  /// ar-EG: 'تسجيل التناول بالبصمة أيضًا'
  String get recordsCommunion => 'تسجيل التناول بالبصمة أيضًا';

  /// ar-EG: 'تسجيل حضور الخدام بالبصمة أيضًا'
  String get recordsServants => 'تسجيل حضور الخدام بالبصمة أيضًا';
}

// Path: meetings.meetingActions
class Translations$meetings$meetingActions$ar_EG {
  Translations$meetings$meetingActions$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'أرشفة الاجتماع'
  String get archive => 'أرشفة الاجتماع';

  /// ar-EG: 'تمت أرشفة الاجتماع'
  String get archived => 'تمت أرشفة الاجتماع';

  /// ar-EG: 'إلغاء الأرشفة'
  String get restore => 'إلغاء الأرشفة';

  /// ar-EG: 'تم إلغاء أرشفة الاجتماع'
  String get restored => 'تم إلغاء أرشفة الاجتماع';

  /// ar-EG: 'جعله الافتراضي'
  String get setDefault => 'جعله الافتراضي';

  /// ar-EG: 'أصبح ${name: String} الاجتماع الافتراضي للمجموعة'
  String becameDefaultOfGroup({required String name}) =>
      'أصبح ${name} الاجتماع الافتراضي للمجموعة';

  /// ar-EG: 'أصبح ${name: String} الاجتماع الافتراضي للخدمة'
  String becameDefaultOfService({required String name}) =>
      'أصبح ${name} الاجتماع الافتراضي للخدمة';

  /// ar-EG: 'تراجع'
  String get undo => 'تراجع';

  /// ar-EG: 'تعذر التراجع'
  String get undoFailed => 'تعذر التراجع';
}

// Path: meetings.archiveDialog
class Translations$meetings$archiveDialog$ar_EG {
  Translations$meetings$archiveDialog$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'هل تريد أرشفة الاجتماع؟'
  String get title => 'هل تريد أرشفة الاجتماع؟';

  /// ar-EG: 'لن يظهر عند تسجيل الحضور.'
  String get hidden => 'لن يظهر عند تسجيل الحضور.';

  /// ar-EG: 'لن يظهر عند تسجيل الحضور، وسيتوقف التسجيل التلقائي بالبصمة.'
  String get hiddenAndStopsAutoAttendance =>
      'لن يظهر عند تسجيل الحضور، وسيتوقف التسجيل التلقائي بالبصمة.';

  /// ar-EG: 'يمكنك إلغاء الأرشفة في أي وقت.'
  String get canBeRestored => 'يمكنك إلغاء الأرشفة في أي وقت.';

  /// ar-EG: 'ستبقى الخدمة بدون اجتماع افتراضي.'
  String get serviceLosesDefault => 'ستبقى الخدمة بدون اجتماع افتراضي.';

  /// ar-EG: 'ستبقى المجموعة بدون اجتماع افتراضي.'
  String get groupLosesDefault => 'ستبقى المجموعة بدون اجتماع افتراضي.';

  /// ar-EG: 'أرشفة'
  String get confirm => 'أرشفة';
}

// Path: messageTemplates.field
class Translations$messageTemplates$field$ar_EG {
  Translations$messageTemplates$field$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'أدرج ${field: String}'
  String insert({required String field}) => 'أدرج ${field}';
}

// Path: notebook.actions
class Translations$notebook$actions$ar_EG {
  Translations$notebook$actions$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'إعادة المحاولة'
  String get retry => 'إعادة المحاولة';

  /// ar-EG: 'جرّب تاني'
  String get tryAgain => 'جرّب تاني';

  /// ar-EG: 'تحديث'
  String get refresh => 'تحديث';

  /// ar-EG: 'رجوع'
  String get back => 'رجوع';

  /// ar-EG: 'إلغاء'
  String get cancel => 'إلغاء';

  /// ar-EG: 'حفظ'
  String get save => 'حفظ';

  /// ar-EG: 'تغيير'
  String get change => 'تغيير';

  /// ar-EG: 'ارفض'
  String get reject => 'ارفض';

  /// ar-EG: 'نسخ'
  String get copy => 'نسخ';

  /// ar-EG: 'مشاركة'
  String get share => 'مشاركة';

  /// ar-EG: 'تمام'
  String get done => 'تمام';

  /// ar-EG: 'إغلاق'
  String get close => 'إغلاق';

  /// ar-EG: 'المزيد'
  String get more => 'المزيد';

  /// ar-EG: 'احفظ'
  String get saveNow => 'احفظ';

  /// ar-EG: 'تعديل'
  String get edit => 'تعديل';
}

// Path: notebook.statusView
class Translations$notebook$statusView$ar_EG {
  Translations$notebook$statusView$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'جرّب تاني بعد شوية.'
  String get tryLater => 'جرّب تاني بعد شوية.';

  /// ar-EG: 'متابعة المخدومين قريبا'
  String get followUpComingSoonTitle => 'متابعة المخدومين قريبا';

  /// ar-EG: 'هتقدر تتابع نوتة كل مخدوم وتشجّعه من هنا قريب.'
  String get followUpComingSoonHint =>
      'هتقدر تتابع نوتة كل مخدوم وتشجّعه من هنا قريب.';
}

// Path: notebook.error
class Translations$notebook$error$ar_EG {
  Translations$notebook$error$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'مفيش اتصال بالإنترنت، جرّب تاني بعد شوية.'
  String get noConnection => 'مفيش اتصال بالإنترنت، جرّب تاني بعد شوية.';

  /// ar-EG: 'الجلسة انتهت، جرّب تسجّل دخول تاني.'
  String get sessionEnded => 'الجلسة انتهت، جرّب تسجّل دخول تاني.';

  /// ar-EG: 'حسابك لسه بيتجهز في النوتة الروحية.'
  String get accountNotReady => 'حسابك لسه بيتجهز في النوتة الروحية.';

  /// ar-EG: 'ليست لديك صلاحية لتنفيذ العملية دي.'
  String get forbidden => 'ليست لديك صلاحية لتنفيذ العملية دي.';

  /// ar-EG: 'الميزة دي مش مفعّلة حالياً.'
  String get featureDisabled => 'الميزة دي مش مفعّلة حالياً.';

  /// ar-EG: 'العنصر المطلوب مش موجود.'
  String get notFound => 'العنصر المطلوب مش موجود.';

  /// ar-EG: 'لسه بيتجهز، جرّب بعدين.'
  String get personNotSynced => 'لسه بيتجهز، جرّب بعدين.';

  /// ar-EG: 'العملية اتنفذت قبل كده أو فيها تعارض.'
  String get conflict => 'العملية اتنفذت قبل كده أو فيها تعارض.';

  /// ar-EG: 'البيانات المدخلة غير صحيحة، راجعها وجرّب تاني.'
  String get invalid => 'البيانات المدخلة غير صحيحة، راجعها وجرّب تاني.';

  /// ar-EG: 'وصلت للحد المسموح، جرّب تاني بعد ${seconds: wholeNumber} ثانية.'
  String rateLimited({required num seconds}) =>
      'وصلت للحد المسموح، جرّب تاني بعد ${_root.$meta.types['wholeNumber']!.format(seconds)} ثانية.';

  /// ar-EG: 'حصلت مشكلة، جرّب تاني بعد شوية.'
  String get server => 'حصلت مشكلة، جرّب تاني بعد شوية.';

  /// ar-EG: 'حصلت مشكلة، جرّب تاني بعد شوية. رقم الطلب: ${requestId: String}'
  String serverRequest({required String requestId}) =>
      'حصلت مشكلة، جرّب تاني بعد شوية. رقم الطلب: ${requestId}';
}

// Path: notebook.sessionGate
class Translations$notebook$sessionGate$ar_EG {
  Translations$notebook$sessionGate$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'حسابك لسه بيتجهز'
  String get notProvisionedTitle => 'حسابك لسه بيتجهز';

  /// ar-EG: 'أول ما بياناتك تتزامن مع النوتة الروحية هتقدر تستخدمها هنا. باقي التطبيق شغال طبيعي.'
  String get notProvisionedHint =>
      'أول ما بياناتك تتزامن مع النوتة الروحية هتقدر تستخدمها هنا. باقي التطبيق شغال طبيعي.';

  /// ar-EG: 'مش قادرين نوصل للنوتة دلوقتي'
  String get unavailableTitle => 'مش قادرين نوصل للنوتة دلوقتي';

  /// ar-EG: 'تأكد من الاتصال بالإنترنت وجرّب تاني. باقي التطبيق شغال طبيعي.'
  String get unavailableHint =>
      'تأكد من الاتصال بالإنترنت وجرّب تاني. باقي التطبيق شغال طبيعي.';

  /// ar-EG: 'محتاجين نجدد الجلسة'
  String get signedOutTitle => 'محتاجين نجدد الجلسة';

  /// ar-EG: 'اضغط إعادة المحاولة لتسجيل الدخول في النوتة الروحية.'
  String get signedOutHint =>
      'اضغط إعادة المحاولة لتسجيل الدخول في النوتة الروحية.';
}

// Path: notebook.tag
class Translations$notebook$tag$ar_EG {
  Translations$notebook$tag$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'بيتا'
  String get beta => 'بيتا';

  /// ar-EG: 'قريبا'
  String get comingSoon => 'قريبا';

  /// ar-EG: '${title: String}، قريبا'
  String comingSoonSemantics({required String title}) => '${title}، قريبا';
}

// Path: notebook.progressButton
class Translations$notebook$progressButton$ar_EG {
  Translations$notebook$progressButton$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'جاري التنفيذ'
  String get inProgress => 'جاري التنفيذ';
}

// Path: notebook.day
class Translations$notebook$day$ar_EG {
  Translations$notebook$day$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'النهارده'
  String get today => 'النهارده';

  /// ar-EG: 'بكرة'
  String get tomorrow => 'بكرة';

  /// ar-EG: 'امبارح'
  String get yesterday => 'امبارح';

  /// ar-EG: 'يوم ${date: String}'
  String onDate({required String date}) => 'يوم ${date}';

  /// ar-EG: 'يوم ${weekday: String}'
  String onWeekday({required String weekday}) => 'يوم ${weekday}';
}

// Path: notebook.itemShort
class Translations$notebook$itemShort$ar_EG {
  Translations$notebook$itemShort$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'باكر'
  String get prime => 'باكر';

  /// ar-EG: 'الغروب'
  String get vespers => 'الغروب';

  /// ar-EG: 'النوم'
  String get compline => 'النوم';

  /// ar-EG: 'نصف الليل'
  String get midnight => 'نصف الليل';

  /// ar-EG: 'الكتاب'
  String get bible => 'الكتاب';
}

// Path: notebook.itemTile
class Translations$notebook$itemTile$ar_EG {
  Translations$notebook$itemTile$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'التالتة'
  String get terce => 'التالتة';

  /// ar-EG: 'السادسة'
  String get sext => 'السادسة';

  /// ar-EG: 'التاسعة'
  String get none => 'التاسعة';
}

// Path: notebook.itemUnit
class Translations$notebook$itemUnit$ar_EG {
  Translations$notebook$itemUnit$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: '(few) {إصحاحات} (other) {إصحاح}'
  String chapters({required num count}) =>
      (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
        count,
        few: 'إصحاحات',
        other: 'إصحاح',
      );

  /// ar-EG: '(few) {ميطانيات} (other) {ميطانية}'
  String metanoias({required num count}) =>
      (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
        count,
        few: 'ميطانيات',
        other: 'ميطانية',
      );
}

// Path: notebook.invalid
class Translations$notebook$invalid$ar_EG {
  Translations$notebook$invalid$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'اختار يوم واحد على الأقل'
  String get noDay => 'اختار يوم واحد على الأقل';

  /// ar-EG: 'اكتب من ${first: wholeNumber} لـ ${last: wholeNumber}'
  String outsideRange({required num first, required num last}) =>
      'اكتب من ${_root.$meta.types['wholeNumber']!.format(first)} لـ ${_root.$meta.types['wholeNumber']!.format(last)}';
}

// Path: notebook.leaving
class Translations$notebook$leaving$ar_EG {
  Translations$notebook$leaving$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'اخرج'
  String get leave => 'اخرج';

  /// ar-EG: 'استنى'
  String get wait => 'استنى';
}

// Path: notebookAccount.header
class Translations$notebookAccount$header$ar_EG {
  Translations$notebookAccount$header$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'خ'
  String get initial => 'خ';

  /// ar-EG: 'حساب خادم في النوتة الروحية'
  String get subtitle => 'حساب خادم في النوتة الروحية';
}

// Path: notebookAccount.claimCode
class Translations$notebookAccount$claimCode$ar_EG {
  Translations$notebookAccount$claimCode$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'افتح نوتتي في تطبيق المخدوم'
  String get title => 'افتح نوتتي في تطبيق المخدوم';

  /// ar-EG: 'لو عندك تطبيق المخدوم (كولي أمر)، تقدر تفتح نوتتك كخادم هناك بكود صالح ١٠ دقائق.'
  String get explanation =>
      'لو عندك تطبيق المخدوم (كولي أمر)، تقدر تفتح نوتتك كخادم هناك بكود صالح ١٠ دقائق.';

  /// ar-EG: 'اعرض كود الربط'
  String get show => 'اعرض كود الربط';

  /// ar-EG: 'اعرض كود جديد'
  String get showNew => 'اعرض كود جديد';

  /// ar-EG: 'صالح لحد الساعة ${time: String}'
  String validUntil({required String time}) => 'صالح لحد الساعة ${time}';

  /// ar-EG: 'نسخ الكود'
  String get copy => 'نسخ الكود';

  /// ar-EG: 'تم نسخ الكود'
  String get copied => 'تم نسخ الكود';
}

// Path: notebookAccount.followers
class Translations$notebookAccount$followers$ar_EG {
  Translations$notebookAccount$followers$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'مين بيتابعني'
  String get title => 'مين بيتابعني';

  /// ar-EG: 'مفيش حد بيتابع نوتتك حالياً.'
  String get empty => 'مفيش حد بيتابع نوتتك حالياً.';

  /// ar-EG: '(priest) {الأب الكاهن} (serviceLeader) {أمين الخدمة} (servant) {خادم}'
  String role({required FollowerRole role}) {
    switch (role) {
      case FollowerRole.priest:
        return 'الأب الكاهن';
      case FollowerRole.serviceLeader:
        return 'أمين الخدمة';
      case FollowerRole.servant:
        return 'خادم';
    }
  }

  late final Translations$notebookAccount$followers$permission$ar_EG
  permission = Translations$notebookAccount$followers$permission$ar_EG._(_root);

  /// ar-EG: 'آخر مرة بص: ${date: String}'
  String lastViewed({required String date}) => 'آخر مرة بص: ${date}';

  /// ar-EG: 'لسه مبصّش على نوتتك'
  String get neverViewed => 'لسه مبصّش على نوتتك';

  /// ar-EG: 'بيقرا إجاباتك اللي بتوصل لخدامك'
  String get readsSharedAnswers => 'بيقرا إجاباتك اللي بتوصل لخدامك';
}

// Path: notebookAccount.inbox
class Translations$notebookAccount$inbox$ar_EG {
  Translations$notebookAccount$inbox$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الإشعارات (${count: wholeNumber} غير مقروء)'
  String title({required num count}) =>
      'الإشعارات (${_root.$meta.types['wholeNumber']!.format(count)} غير مقروء)';

  /// ar-EG: 'مفيش إشعارات دلوقتي.'
  String get empty => 'مفيش إشعارات دلوقتي.';

  /// ar-EG: 'عرض المزيد'
  String get loadMore => 'عرض المزيد';
}

// Path: notebookAccount.notifications
class Translations$notebookAccount$notifications$ar_EG {
  Translations$notebookAccount$notifications$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'إعدادات التنبيهات'
  String get title => 'إعدادات التنبيهات';

  /// ar-EG: 'الساعة ${time: String}'
  String time({required String time}) => 'الساعة ${time}';

  /// ar-EG: 'تنبيهات تانية'
  String get unknownKind => 'تنبيهات تانية';

  /// ar-EG: '(treeReminder) {تذكير لما شجرتك تعطش} (levelUp) {لما توصل لمستوى جديد} (medal) {لما تاخد وسام} (link) {طلبات الربط} (encouragement) {التشجيع} (ruleChanged) {لما قانونك يتغير} (levelChanged) {لما مستواك يتغير} (communionReminder) {تذكير التناول} (confessionReminder) {تذكير الاعتراف} (itemReminder) {تذكيرات بنود القانون} (library) {الكتب الجديدة في المكتبة} (editRequest) {طلبات تعديل البيانات} (fastReminder) {تذكير الصوم}'
  String kind({required NotificationKind kind}) {
    switch (kind) {
      case NotificationKind.treeReminder:
        return 'تذكير لما شجرتك تعطش';
      case NotificationKind.levelUp:
        return 'لما توصل لمستوى جديد';
      case NotificationKind.medal:
        return 'لما تاخد وسام';
      case NotificationKind.link:
        return 'طلبات الربط';
      case NotificationKind.encouragement:
        return 'التشجيع';
      case NotificationKind.ruleChanged:
        return 'لما قانونك يتغير';
      case NotificationKind.levelChanged:
        return 'لما مستواك يتغير';
      case NotificationKind.communionReminder:
        return 'تذكير التناول';
      case NotificationKind.confessionReminder:
        return 'تذكير الاعتراف';
      case NotificationKind.itemReminder:
        return 'تذكيرات بنود القانون';
      case NotificationKind.library:
        return 'الكتب الجديدة في المكتبة';
      case NotificationKind.editRequest:
        return 'طلبات تعديل البيانات';
      case NotificationKind.fastReminder:
        return 'تذكير الصوم';
    }
  }
}

// Path: notebookAccount.itemReminders
class Translations$notebookAccount$itemReminders$ar_EG {
  Translations$notebookAccount$itemReminders$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تذكيرات البنود'
  String get title => 'تذكيرات البنود';
}

// Path: notebookAnswers.visibilityToFollower
class Translations$notebookAnswers$visibilityToFollower$ar_EG {
  Translations$notebookAnswers$visibilityToFollower$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'توصل للخدام'
  String get shared => 'توصل للخدام';
}

// Path: notebookAnswers.readers
class Translations$notebookAnswers$readers$ar_EG {
  Translations$notebookAnswers$readers$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'خادم'
  String get servant => 'خادم';

  /// ar-EG: 'خادم كمان'
  String get anotherServant => 'خادم كمان';

  /// ar-EG: 'خادمين'
  String get twoServants => 'خادمين';

  /// ar-EG: '${count: wholeNumber} خدام'
  String servants({required num count}) =>
      '${_root.$meta.types['wholeNumber']!.format(count)} خدام';

  /// ar-EG: '${who: String} هيقراها'
  String oneWillRead({required String who}) => '${who} هيقراها';

  /// ar-EG: '${who: String} هيقروها'
  String manyWillRead({required String who}) => '${who} هيقروها';

  /// ar-EG: '${visibility: String}، محدش بيقراها غيرك'
  String nobodyElse({required String visibility}) =>
      '${visibility}، محدش بيقراها غيرك';

  /// ar-EG: '${visibility: String}، بنجيب أساميهم'
  String loading({required String visibility}) =>
      '${visibility}، بنجيب أساميهم';

  /// ar-EG: '${visibility: String}، ومعرفناش نجيب أساميهم دلوقتي'
  String loadFailed({required String visibility}) =>
      '${visibility}، ومعرفناش نجيب أساميهم دلوقتي';

  /// ar-EG: 'ومفيش حد بيشوف نوتتك دلوقتي'
  String get nobodyFollows => 'ومفيش حد بيشوف نوتتك دلوقتي';
}

// Path: notebookAnswers.question
class Translations$notebookAnswers$question$ar_EG {
  Translations$notebookAnswers$question$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'السؤال'
  String get title => 'السؤال';

  /// ar-EG: 'اكتب السؤال'
  String get noText => 'اكتب السؤال';

  /// ar-EG: 'السؤال أطول من ${max: wholeNumber} حرف'
  String textTooLong({required num max}) =>
      'السؤال أطول من ${_root.$meta.types['wholeNumber']!.format(max)} حرف';

  /// ar-EG: 'الإجابة'
  String get answer => 'الإجابة';

  /// ar-EG: 'الإجابة: ${kind: String}'
  String answerAs({required String kind}) => 'الإجابة: ${kind}';

  /// ar-EG: 'الإجابة توصل للخدام؟'
  String get reachesServants => 'الإجابة توصل للخدام؟';

  /// ar-EG: 'يحسب في النقط'
  String get countsInPoints => 'يحسب في النقط';

  /// ar-EG: 'سؤال تأمل'
  String get newTitle => 'سؤال تأمل';

  /// ar-EG: 'تعديل السؤال'
  String get editTitle => 'تعديل السؤال';

  /// ar-EG: 'ضيف السؤال'
  String get add => 'ضيف السؤال';

  /// ar-EG: 'شيل السؤال'
  String get remove => 'شيل السؤال';

  /// ar-EG: 'هيظهر لك كده'
  String get previewOwn => 'هيظهر لك كده';

  /// ar-EG: 'هيظهر للمخدوم كده'
  String get previewMember => 'هيظهر للمخدوم كده';

  /// ar-EG: 'الأسئلة الثابتة'
  String get standingTitle => 'الأسئلة الثابتة';

  /// ar-EG: 'تعذر تحميل الأسئلة'
  String get loadFailed => 'تعذر تحميل الأسئلة';

  /// ar-EG: 'مفيش أسئلة جاهزة دلوقتي.'
  String get noneReady => 'مفيش أسئلة جاهزة دلوقتي.';

  /// ar-EG: 'أسئلة جاهزة. شغّل السؤال مرة واحدة، وهيفضل في القانون لحد ما تقفله.'
  String get readyHint =>
      'أسئلة جاهزة. شغّل السؤال مرة واحدة، وهيفضل في القانون لحد ما تقفله.';

  /// ar-EG: '+ اكتب سؤال من عندك'
  String get writeYourOwn => '+ اكتب سؤال من عندك';

  /// ar-EG: 'سؤال ${day: String}'
  String ofDay({required String day}) => 'سؤال ${day}';

  /// ar-EG: 'الإجابات اللي اتكتبت وهي «بتوصل» هتفضل توصلك. ومن ${since: String} الإجابات الجديدة هتبقى خاصة.'
  String sharedStaysShared({required String since}) =>
      'الإجابات اللي اتكتبت وهي «بتوصل» هتفضل توصلك. ومن ${since} الإجابات الجديدة هتبقى خاصة.';

  /// ar-EG: 'الإجابات اللي اتكتبت وهي «خاصة» هتفضل خاصة. ومن ${since: String} الإجابات الجديدة هتوصلك.'
  String privateStaysPrivate({required String since}) =>
      'الإجابات اللي اتكتبت وهي «خاصة» هتفضل خاصة. ومن ${since} الإجابات الجديدة هتوصلك.';

  /// ar-EG: 'الإجابات اللي اتكتبت هتفضل على السؤال القديم.'
  String get oldAnswersStay => 'الإجابات اللي اتكتبت هتفضل على السؤال القديم.';

  /// ar-EG: 'الأسئلة مش مفعّلة'
  String get offTitle => 'الأسئلة مش مفعّلة';

  /// ar-EG: 'ميزة الأسئلة مش مفعّلة حالياً.'
  String get offHint => 'ميزة الأسئلة مش مفعّلة حالياً.';
}

// Path: notebookAnswers.answer
class Translations$notebookAnswers$answer$ar_EG {
  Translations$notebookAnswers$answer$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'إجابتك'
  String get title => 'إجابتك';

  /// ar-EG: 'اكتب إجابتك الأول'
  String get empty => 'اكتب إجابتك الأول';

  /// ar-EG: 'الإجابة أطول من اللازم، اختصرها'
  String get tooLong => 'الإجابة أطول من اللازم، اختصرها';

  /// ar-EG: 'اختار آية'
  String get pickVerse => 'اختار آية';

  /// ar-EG: 'شيل الآية'
  String get removeVerse => 'شيل الآية';

  /// ar-EG: 'فيه إجابة محفوظة أحدث من اللي بدأت عليه، ولو حفظت كلامك هيحل محلها:'
  String get newerSaved =>
      'فيه إجابة محفوظة أحدث من اللي بدأت عليه، ولو حفظت كلامك هيحل محلها:';

  /// ar-EG: 'اكتب'
  String get write => 'اكتب';

  /// ar-EG: 'افتح اللي كتبته'
  String get openWritten => 'افتح اللي كتبته';

  /// ar-EG: 'كتبت كلام لسه ما اتحفظش'
  String get unsavedWords => 'كتبت كلام لسه ما اتحفظش';

  /// ar-EG: 'اتجاوب، وكلام الإجابة مش ظاهر هنا'
  String get withheld => 'اتجاوب، وكلام الإجابة مش ظاهر هنا';

  /// ar-EG: 'إجابتك اتحفظت'
  String get saved => 'إجابتك اتحفظت';

  /// ar-EG: 'اليوم ده اتقفل'
  String get dayClosed => 'اليوم ده اتقفل';

  /// ar-EG: 'اليوم ده اتقفل، وإجابتك محفوظة'
  String get dayClosedAnswerSaved => 'اليوم ده اتقفل، وإجابتك محفوظة';

  /// ar-EG: 'السؤال ده اتشال من يومك'
  String get questionGone => 'السؤال ده اتشال من يومك';

  /// ar-EG: 'تقدر تعدّلها طول ما اليوم مفتوح'
  String get editableWhileOpen => 'تقدر تعدّلها طول ما اليوم مفتوح';
}

// Path: notebookAnswers.notSaved
class Translations$notebookAnswers$notSaved$ar_EG {
  Translations$notebookAnswers$notSaved$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الإجابة ما اتحفظتش: ${reason: String}'
  String because({required String reason}) => 'الإجابة ما اتحفظتش: ${reason}';

  /// ar-EG: 'الإجابة ما اتحفظتش، احفظ تاني'
  String get saveAgain => 'الإجابة ما اتحفظتش، احفظ تاني';

  /// ar-EG: 'الإجابة ما اتحفظتش. ${reason: String}'
  String withReason({required String reason}) =>
      'الإجابة ما اتحفظتش. ${reason}';

  /// ar-EG: 'الإجابة ما اتحفظتش زي ما كتبتها، احفظ تاني'
  String get savedDifferently => 'الإجابة ما اتحفظتش زي ما كتبتها، احفظ تاني';

  /// ar-EG: 'السؤال أو اللي بيقرا إجابتك اتغيّر، بص عليه فوق واحفظ تاني'
  String get questionChanged =>
      'السؤال أو اللي بيقرا إجابتك اتغيّر، بص عليه فوق واحفظ تاني';

  /// ar-EG: 'اليوم ده اتقفل وكلامك ما اتحفظش. انسخه لو محتاجه'
  String get dayClosed => 'اليوم ده اتقفل وكلامك ما اتحفظش. انسخه لو محتاجه';

  /// ar-EG: 'السؤال ده اتشال من يومك وكلامك ما اتحفظش. انسخه لو محتاجه'
  String get questionGone =>
      'السؤال ده اتشال من يومك وكلامك ما اتحفظش. انسخه لو محتاجه';

  /// ar-EG: 'الإجابة ما اتحفظتش، اكتب إجابتك في حدود ${max: wholeNumber} حرف'
  String tooLong({required num max}) =>
      'الإجابة ما اتحفظتش، اكتب إجابتك في حدود ${_root.$meta.types['wholeNumber']!.format(max)} حرف';
}

// Path: notebookAnswers.leaving
class Translations$notebookAnswers$leaving$ar_EG {
  Translations$notebookAnswers$leaving$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الإجابة بتتحفظ'
  String get savingTitle => 'الإجابة بتتحفظ';

  /// ar-EG: 'لو خرجت دلوقتي مش هتعرف اتحفظت ولا لأ.'
  String get savingExplanation => 'لو خرجت دلوقتي مش هتعرف اتحفظت ولا لأ.';

  /// ar-EG: 'تسيب الإجابة؟'
  String get title => 'تسيب الإجابة؟';

  /// ar-EG: 'ما اتحفظتش، ولو خرجت مش هتلاقيها تاني. انسخ كلامك لو محتاجه.'
  String get lost =>
      'ما اتحفظتش، ولو خرجت مش هتلاقيها تاني. انسخ كلامك لو محتاجه.';

  /// ar-EG: 'لسه ما اتحفظتش. اللي كتبته هيفضل على الموبايل، وتقدر تحفظه طول ما اليوم مفتوح.'
  String get keptOnPhone =>
      'لسه ما اتحفظتش. اللي كتبته هيفضل على الموبايل، وتقدر تحفظه طول ما اليوم مفتوح.';

  /// ar-EG: 'كمّل'
  String get goOn => 'كمّل';
}

// Path: notebookAnswers.own
class Translations$notebookAnswers$own$ar_EG {
  Translations$notebookAnswers$own$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'إجاباتي'
  String get title => 'إجاباتي';

  /// ar-EG: 'تعذر تحميل إجاباتك'
  String get loadFailed => 'تعذر تحميل إجاباتك';

  /// ar-EG: 'ما قدرناش نحدّث إجاباتك'
  String get refreshFailed => 'ما قدرناش نحدّث إجاباتك';

  /// ar-EG: 'لسه في إجابات ما وصلتش'
  String get moreToCome => 'لسه في إجابات ما وصلتش';

  /// ar-EG: 'دوّر في إجاباتك'
  String get search => 'دوّر في إجاباتك';

  /// ar-EG: 'من غير تاريخ'
  String get withoutDate => 'من غير تاريخ';

  /// ar-EG: 'السؤال ده مبقاش في قانون اليوم ده'
  String get questionLeftRule => 'السؤال ده مبقاش في قانون اليوم ده';

  /// ar-EG: '(all) {الكل} (verses) {آياتي} (messages) {رسايل ربنا ليّا}'
  String filter({required OwnAnswersFilter filter}) {
    switch (filter) {
      case OwnAnswersFilter.all:
        return 'الكل';
      case OwnAnswersFilter.verses:
        return 'آياتي';
      case OwnAnswersFilter.messages:
        return 'رسايل ربنا ليّا';
    }
  }

  /// ar-EG: '(one) {آية واحدة جمعتها} (two) {آيتين جمعتهم} (few) {${count: wholeNumber} آيات جمعتهم} (other) {${count: wholeNumber} آية جمعتهم}'
  String versesCollected({required num count}) =>
      (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
        count,
        one: 'آية واحدة جمعتها',
        two: 'آيتين جمعتهم',
        few: '${_root.$meta.types['wholeNumber']!.format(count)} آيات جمعتهم',
        other: '${_root.$meta.types['wholeNumber']!.format(count)} آية جمعتهم',
      );

  /// ar-EG: 'لسه مكتبتش إجابات'
  String get nothingWrittenTitle => 'لسه مكتبتش إجابات';

  /// ar-EG: 'أول ما تجاوب سؤال هتلاقيه هنا.'
  String get nothingWrittenHint => 'أول ما تجاوب سؤال هتلاقيه هنا.';

  /// ar-EG: 'لسه مفيش حاجة هنا'
  String get nothingUnderChipTitle => 'لسه مفيش حاجة هنا';

  /// ar-EG: 'مفيش إجابات تحت الاختيار ده لسه.'
  String get nothingUnderChipHint => 'مفيش إجابات تحت الاختيار ده لسه.';

  /// ar-EG: 'مفيش إجابة بالشكل ده'
  String get nothingFoundTitle => 'مفيش إجابة بالشكل ده';

  /// ar-EG: 'جرّب كلمة تانية أو اختار «الكل».'
  String get nothingFoundHint => 'جرّب كلمة تانية أو اختار «الكل».';

  /// ar-EG: 'دوّرنا في اللي وصل بس.'
  String get searchedReceivedOnly => 'دوّرنا في اللي وصل بس.';
}

// Path: notebookAnswers.person
class Translations$notebookAnswers$person$ar_EG {
  Translations$notebookAnswers$person$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'إجاباته'
  String get title => 'إجاباته';

  /// ar-EG: 'إجابات ${name: String}'
  String titleOf({required String name}) => 'إجابات ${name}';

  /// ar-EG: 'كل إجاباته'
  String get all => 'كل إجاباته';

  /// ar-EG: 'بنجيب إجاباته'
  String get loading => 'بنجيب إجاباته';

  /// ar-EG: 'تعذر تحميل إجاباته.'
  String get loadFailed => 'تعذر تحميل إجاباته.';

  /// ar-EG: 'إجابات اليوم ده أقدم من اللي بيتجاب هنا، تلاقيها في «كل إجاباته».'
  String get outOfReach =>
      'إجابات اليوم ده أقدم من اللي بيتجاب هنا، تلاقيها في «كل إجاباته».';

  /// ar-EG: 'لسه مفيش إجابات'
  String get emptyTitle => 'لسه مفيش إجابات';

  /// ar-EG: 'أول ما يجاوب سؤال هتلاقيه هنا.'
  String get emptyHint => 'أول ما يجاوب سؤال هتلاقيه هنا.';

  /// ar-EG: 'لسه مجاوبش على أسئلة.'
  String get noAnswers => 'لسه مجاوبش على أسئلة.';

  /// ar-EG: 'مفيش كلام إجابات ظاهر ليك هنا.'
  String get noWordsShown => 'مفيش كلام إجابات ظاهر ليك هنا.';

  /// ar-EG: 'السؤال وقتها: ${question: String}'
  String questionThen({required String question}) =>
      'السؤال وقتها: ${question}';

  /// ar-EG: 'جاوب'
  String get answered => 'جاوب';

  /// ar-EG: 'كلام الإجابة مش ظاهر ليك'
  String get wordsWithheld => 'كلام الإجابة مش ظاهر ليك';

  /// ar-EG: 'جاوب، وكلام الإجابة مش ظاهر ليك'
  String get answeredWordsWithheld => 'جاوب، وكلام الإجابة مش ظاهر ليك';

  /// ar-EG: 'لسه'
  String get notYet => 'لسه';
}

// Path: notebookAnswers.cohort
class Translations$notebookAnswers$cohort$ar_EG {
  Translations$notebookAnswers$cohort$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الإجابات'
  String get title => 'الإجابات';

  /// ar-EG: 'تعذر تحميل الإجابات'
  String get loadFailed => 'تعذر تحميل الإجابات';

  /// ar-EG: 'السؤال ده مبقاش في قانون شغال، فإجاباته مش بتظهر.'
  String get questionLeftRule =>
      'السؤال ده مبقاش في قانون شغال، فإجاباته مش بتظهر.';

  /// ar-EG: 'اسمه مش متاح'
  String get nameUnavailable => 'اسمه مش متاح';

  /// ar-EG: 'يوم قبل'
  String get dayBefore => 'يوم قبل';

  /// ar-EG: 'يوم بعد'
  String get dayAfter => 'يوم بعد';

  /// ar-EG: 'مش متاح ليك'
  String get forbiddenTitle => 'مش متاح ليك';

  /// ar-EG: 'ليست لديك صلاحية تشوف أسئلة الفصل ده.'
  String get forbiddenHint => 'ليست لديك صلاحية تشوف أسئلة الفصل ده.';

  /// ar-EG: 'مفيش أسئلة دلوقتي'
  String get noQuestionsTitle => 'مفيش أسئلة دلوقتي';

  /// ar-EG: 'أول ما القانون يبقى فيه سؤال هيظهر هنا.'
  String get noQuestionsHint => 'أول ما القانون يبقى فيه سؤال هيظهر هنا.';

  /// ar-EG: 'الإجابات بتوصل للخدام'
  String get answersShown => 'الإجابات بتوصل للخدام';

  /// ar-EG: 'بيظهر مين جاوب بس'
  String get onlyWhoAnswered => 'بيظهر مين جاوب بس';

  /// ar-EG: '(zero) {محدش جاوب} (one) {جاوب واحد} (two) {جاوب اتنين} (other) {جاوبوا ${count: wholeNumber}}'
  String answered({required num count}) =>
      (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
        count,
        zero: 'محدش جاوب',
        one: 'جاوب واحد',
        two: 'جاوب اتنين',
        other: 'جاوبوا ${_root.$meta.types['wholeNumber']!.format(count)}',
      );

  /// ar-EG: '(zero) {مفيش إجابة ظاهرة ليك} (one) {إجابة واحدة ظاهرة ليك} (two) {إجابتين ظاهرين ليك} (few) {${count: wholeNumber} إجابات ظاهرة ليك} (other) {${count: wholeNumber} إجابة ظاهرة ليك}'
  String shownToYou({
    required num count,
  }) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
    count,
    zero: 'مفيش إجابة ظاهرة ليك',
    one: 'إجابة واحدة ظاهرة ليك',
    two: 'إجابتين ظاهرين ليك',
    few: '${_root.$meta.types['wholeNumber']!.format(count)} إجابات ظاهرة ليك',
    other: '${_root.$meta.types['wholeNumber']!.format(count)} إجابة ظاهرة ليك',
  );

  /// ar-EG: '(zero) {محدش فاضل} (one) {لسه واحد} (two) {لسه اتنين} (other) {لسه ${count: wholeNumber}}'
  String notYet({required num count}) =>
      (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
        count,
        zero: 'محدش فاضل',
        one: 'لسه واحد',
        two: 'لسه اتنين',
        other: 'لسه ${_root.$meta.types['wholeNumber']!.format(count)}',
      );
}

// Path: notebookClass.people
class Translations$notebookClass$people$ar_EG {
  Translations$notebookClass$people$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'أول ما يتضافوا هيظهروا هنا.'
  String get addedLater => 'أول ما يتضافوا هيظهروا هنا.';

  /// ar-EG: 'الخدام اللي بتتابعهم في «المتابعة».'
  String get followedServants => 'الخدام اللي بتتابعهم في «المتابعة».';

  late final Translations$notebookClass$people$empty$ar_EG empty =
      Translations$notebookClass$people$empty$ar_EG._(_root);
}

// Path: notebookClass.followUp
class Translations$notebookClass$followUp$ar_EG {
  Translations$notebookClass$followUp$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'متابعة المخدومين'
  String get comingSoonTitle => 'متابعة المخدومين';

  /// ar-EG: 'شجرة كل مخدوم، وأيامه السبعة، والفلاتر، و«شجّع المحتاجين».'
  String get comingSoonHint =>
      'شجرة كل مخدوم، وأيامه السبعة، والفلاتر، و«شجّع المحتاجين».';

  /// ar-EG: 'حصلت مشكلة في تحميل البيانات'
  String get loadFailed => 'حصلت مشكلة في تحميل البيانات';

  /// ar-EG: 'مفيش حد في القائمة دي'
  String get emptyTitle => 'مفيش حد في القائمة دي';

  /// ar-EG: 'جرّب تغيّر الفلتر أو تعمل تحديث.'
  String get emptyHint => 'جرّب تغيّر الفلتر أو تعمل تحديث.';

  /// ar-EG: 'كمّلوا النهارده'
  String get completedToday => 'كمّلوا النهارده';

  /// ar-EG: 'محتاجين متابعة'
  String get needsFollowUp => 'محتاجين متابعة';

  /// ar-EG: 'اضغط لعرض المحتاجين متابعة'
  String get needsFollowUpHint => 'اضغط لعرض المحتاجين متابعة';

  /// ar-EG: 'شجرتهم عطشانة'
  String get thirsty => 'شجرتهم عطشانة';

  /// ar-EG: 'اضغط لعرض اللي شجرتهم عطشانة'
  String get thirstyHint => 'اضغط لعرض اللي شجرتهم عطشانة';

  /// ar-EG: 'شجّع المحتاجين (${count: wholeNumber})'
  String encourageAll({required num count}) =>
      'شجّع المحتاجين (${_root.$meta.types['wholeNumber']!.format(count)})';

  /// ar-EG: 'شوف نقط وترتيب السنة الدراسية'
  String get leaderboardHint => 'شوف نقط وترتيب السنة الدراسية';

  /// ar-EG: '(all) {الكل} (thirsty) {عطشانين} (notCompletedToday) {ما كمّلوش النهارده} (needsFollowUp) {محتاجين متابعة} (notLinked) {لسه مفعّلوش}'
  String filter({required ServantCohortFilter filter}) {
    switch (filter) {
      case ServantCohortFilter.all:
        return 'الكل';
      case ServantCohortFilter.thirsty:
        return 'عطشانين';
      case ServantCohortFilter.notCompletedToday:
        return 'ما كمّلوش النهارده';
      case ServantCohortFilter.needsFollowUp:
        return 'محتاجين متابعة';
      case ServantCohortFilter.notLinked:
        return 'لسه مفعّلوش';
    }
  }
}

// Path: notebookClass.encouragement
class Translations$notebookClass$encouragement$ar_EG {
  Translations$notebookClass$encouragement$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تشجيع لكل اللي محتاجين تشجيع'
  String get forAllTitle => 'تشجيع لكل اللي محتاجين تشجيع';

  /// ar-EG: 'تشجيع لـ ${name: String}'
  String forMemberTitle({required String name}) => 'تشجيع لـ ${name}';

  /// ar-EG: 'اتبعت تشجيع لـ ${count: wholeNumber}'
  String sentToAll({required num count}) =>
      'اتبعت تشجيع لـ ${_root.$meta.types['wholeNumber']!.format(count)}';

  /// ar-EG: 'وصلت للحد اليومي للتشجيع (٥ مرات يومياً)'
  String get dailyLimit => 'وصلت للحد اليومي للتشجيع (٥ مرات يومياً)';

  /// ar-EG: 'لسه مفعّلش الأبلكيشن، التشجيع ما اتبعتش'
  String get notLinked => 'لسه مفعّلش الأبلكيشن، التشجيع ما اتبعتش';

  /// ar-EG: 'تعذر إرسال التشجيع'
  String get notSent => 'تعذر إرسال التشجيع';

  /// ar-EG: 'هتوصله في الإشعارات، وأوّلها اسمه.'
  String get hint => 'هتوصله في الإشعارات، وأوّلها اسمه.';

  /// ar-EG: 'أو اكتب بكلامك'
  String get ownWords => 'أو اكتب بكلامك';

  /// ar-EG: 'ابعت'
  String get send => 'ابعت';

  late final Translations$notebookClass$encouragement$idea$ar_EG idea =
      Translations$notebookClass$encouragement$idea$ar_EG._(_root);
}

// Path: notebookClass.person
class Translations$notebookClass$person$ar_EG {
  Translations$notebookClass$person$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'انضم من الأبلكيشن'
  String get joinedFromApp => 'انضم من الأبلكيشن';

  /// ar-EG: '؟'
  String get unknownInitial => '؟';
}

// Path: notebookClass.memberLookup
class Translations$notebookClass$memberLookup$ar_EG {
  Translations$notebookClass$memberLookup$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'مش من المخدومين اللي بتتابعهم'
  String get notFollowedTitle => 'مش من المخدومين اللي بتتابعهم';

  /// ar-EG: 'النوتة الروحية بتظهر للمخدومين اللي في فصولك وخدماتك بس.'
  String get notFollowedHint =>
      'النوتة الروحية بتظهر للمخدومين اللي في فصولك وخدماتك بس.';
}

// Path: notebookClass.member
class Translations$notebookClass$member$ar_EG {
  Translations$notebookClass$member$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'لسه بيتجهز، جرّب بعدين'
  String get notSyncedTitle => 'لسه بيتجهز، جرّب بعدين';

  /// ar-EG: 'بيانات المخدوم لسه موصلتش للنوتة الروحية.'
  String get notSyncedHint => 'بيانات المخدوم لسه موصلتش للنوتة الروحية.';

  /// ar-EG: 'النوتة مقفولة للخدمة دي'
  String get notebookOffTitle => 'النوتة مقفولة للخدمة دي';

  /// ar-EG: 'ميزة النوتة الروحية مش مفعّلة حالياً للمخدوم ده.'
  String get notebookOffHint =>
      'ميزة النوتة الروحية مش مفعّلة حالياً للمخدوم ده.';

  /// ar-EG: 'تعذر تحميل بيانات المخدوم'
  String get loadFailed => 'تعذر تحميل بيانات المخدوم';

  /// ar-EG: 'لسه مفعّلش الأبلكيشن'
  String get notLinkedTitle => 'لسه مفعّلش الأبلكيشن';

  /// ar-EG: 'أول ما يسجّل ويدخل في فصلك هتظهر متابعته هنا.'
  String get notLinkedHint => 'أول ما يسجّل ويدخل في فصلك هتظهر متابعته هنا.';

  /// ar-EG: 'مش بتشوف كتابته ولا خزنته ولا مراجعة نفسه.'
  String get privacyNote => 'مش بتشوف كتابته ولا خزنته ولا مراجعة نفسه.';

  /// ar-EG: 'قانونه الروحي'
  String get rule => 'قانونه الروحي';

  /// ar-EG: 'جاري الإرسال...'
  String get sendingEncouragement => 'جاري الإرسال...';

  /// ar-EG: 'ابعتله تشجيع'
  String get encourage => 'ابعتله تشجيع';

  /// ar-EG: 'اتبعتت لـ ${name: String}، هتوصله في الإشعارات'
  String encouragementSent({required String name}) =>
      'اتبعتت لـ ${name}، هتوصله في الإشعارات';

  /// ar-EG: 'مش بتشوف خزنته ولا مراجعة نفسه، ولا إجاباته الخاصة.'
  String get privateParts =>
      'مش بتشوف خزنته ولا مراجعة نفسه، ولا إجاباته الخاصة.';
}

// Path: notebookClass.memberDay
class Translations$notebookClass$memberDay$ar_EG {
  Translations$notebookClass$memberDay$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تعذر تحميل علامات اليوم'
  String get loadFailed => 'تعذر تحميل علامات اليوم';

  /// ar-EG: 'علامات يوم ${date: String}'
  String title({required String date}) => 'علامات يوم ${date}';
}

// Path: notebookClass.lastSevenDays
class Translations$notebookClass$lastSevenDays$ar_EG {
  Translations$notebookClass$lastSevenDays$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'آخر ٧ أيام'
  String get title => 'آخر ٧ أيام';

  /// ar-EG: '${count: wholeNumber} من ٧ كاملين'
  String complete({required num count}) =>
      '${_root.$meta.types['wholeNumber']!.format(count)} من ٧ كاملين';

  /// ar-EG: 'اضغط لعرض علامات اليوم'
  String get dayHint => 'اضغط لعرض علامات اليوم';

  /// ar-EG: 'كمّل ${count: wholeNumber} من ${days: wholeNumber} أيام'
  String semantics({required num count, required num days}) =>
      'كمّل ${_root.$meta.types['wholeNumber']!.format(count)} من ${_root.$meta.types['wholeNumber']!.format(days)} أيام';
}

// Path: notebookClass.memberStats
class Translations$notebookClass$memberStats$ar_EG {
  Translations$notebookClass$memberStats$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'سلسلة الأيام'
  String get streak => 'سلسلة الأيام';

  /// ar-EG: 'المستوى (ج${part: wholeNumber})'
  String levelAndPart({required num part}) =>
      'المستوى (ج${_root.$meta.types['wholeNumber']!.format(part)})';

  /// ar-EG: 'وسام'
  String get medals => 'وسام';

  /// ar-EG: 'اضغط لعرض الأوسمة'
  String get medalsHint => 'اضغط لعرض الأوسمة';
}

// Path: notebookClass.contact
class Translations$notebookClass$contact$ar_EG {
  Translations$notebookClass$contact$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'آخر تناول'
  String get lastCommunion => 'آخر تناول';

  /// ar-EG: 'آخر اعتراف'
  String get lastConfession => 'آخر اعتراف';

  /// ar-EG: 'غير مسجل'
  String get notRecorded => 'غير مسجل';

  /// ar-EG: 'تاريخ الميلاد'
  String get birthDate => 'تاريخ الميلاد';

  /// ar-EG: 'التليفون'
  String get phone => 'التليفون';

  /// ar-EG: 'اتصال'
  String get call => 'اتصال';
}

// Path: notebookClass.memberTile
class Translations$notebookClass$memberTile$ar_EG {
  Translations$notebookClass$memberTile$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'لسه مفعّلش الأبلكيشن'
  String get notLinked => 'لسه مفعّلش الأبلكيشن';

  /// ar-EG: 'النهارده آخر يوم لشجرته، سلسلة ${streak: wholeNumber}'
  String lastDay({required num streak}) =>
      'النهارده آخر يوم لشجرته، سلسلة ${_root.$meta.types['wholeNumber']!.format(streak)}';

  /// ar-EG: 'محتاج تشجيع، ${days: wholeNumber} من ٧ أيام'
  String needsEncouragement({required num days}) =>
      'محتاج تشجيع، ${_root.$meta.types['wholeNumber']!.format(days)} من ٧ أيام';

  /// ar-EG: '${days: wholeNumber} من ٧ أيام، المستوى ${level: wholeNumber}، سلسلة ${streak: wholeNumber}'
  String status({required num days, required num level, required num streak}) =>
      '${_root.$meta.types['wholeNumber']!.format(days)} من ٧ أيام، المستوى ${_root.$meta.types['wholeNumber']!.format(level)}، سلسلة ${_root.$meta.types['wholeNumber']!.format(streak)}';

  /// ar-EG: '${name: String}، ${status: String}'
  String semantics({required String name, required String status}) =>
      '${name}، ${status}';

  /// ar-EG: 'اضغط لفتح صفحة المخدوم'
  String get openHint => 'اضغط لفتح صفحة المخدوم';
}

// Path: notebookClass.memberTree
class Translations$notebookClass$memberTree$ar_EG {
  Translations$notebookClass$memberTree$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'مفيش شجرة لسه'
  String get none => 'مفيش شجرة لسه';

  /// ar-EG: 'عطشانة من ${duration: String}'
  String thirstyFor({required String duration}) => 'عطشانة من ${duration}';

  /// ar-EG: '(one) {يوم} (two) {يومين} (few) {${count: wholeNumber} أيام} (other) {${count: wholeNumber} يوم}'
  String thirstyDays({required num count}) =>
      (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
        count,
        one: 'يوم',
        two: 'يومين',
        few: '${_root.$meta.types['wholeNumber']!.format(count)} أيام',
        other: '${_root.$meta.types['wholeNumber']!.format(count)} يوم',
      );

  /// ar-EG: '${tree: String}، ${thirst: String}'
  String semantics({required String tree, required String thirst}) =>
      '${tree}، ${thirst}';
}

// Path: notebookClass.leaderboard
class Translations$notebookClass$leaderboard$ar_EG {
  Translations$notebookClass$leaderboard$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الترتيب'
  String get title => 'الترتيب';

  /// ar-EG: 'النقط بتتحسب إزاي؟'
  String get howItCounts => 'النقط بتتحسب إزاي؟';

  /// ar-EG: 'الترتيب غير مفعّل'
  String get offTitle => 'الترتيب غير مفعّل';

  /// ar-EG: 'ميزة النقط والترتيب مقفولة حالياً للسنة دي.'
  String get offHint => 'ميزة النقط والترتيب مقفولة حالياً للسنة دي.';

  /// ar-EG: 'تعذر تحميل الترتيب'
  String get loadFailed => 'تعذر تحميل الترتيب';

  /// ar-EG: 'مفيش نقط مسجلة دلوقتي'
  String get emptyTitle => 'مفيش نقط مسجلة دلوقتي';

  /// ar-EG: 'أول ما المخدومين يعلّموا في نوتتهم هيظهر الترتيب هنا.'
  String get emptyHint =>
      'أول ما المخدومين يعلّموا في نوتتهم هيظهر الترتيب هنا.';

  /// ar-EG: 'كل بند مكتمل'
  String get completeItem => 'كل بند مكتمل';

  /// ar-EG: 'اليوم الكامل'
  String get completeDay => 'اليوم الكامل';

  /// ar-EG: 'كتاب مكتمل'
  String get finishedBook => 'كتاب مكتمل';

  /// ar-EG: 'البنود (${count: wholeNumber})'
  String items({required num count}) =>
      'البنود (${_root.$meta.types['wholeNumber']!.format(count)})';

  /// ar-EG: 'الأيام الكاملة (${count: wholeNumber})'
  String completeDays({required num count}) =>
      'الأيام الكاملة (${_root.$meta.types['wholeNumber']!.format(count)})';

  /// ar-EG: 'الكتب (${count: wholeNumber})'
  String books({required num count}) =>
      'الكتب (${_root.$meta.types['wholeNumber']!.format(count)})';

  /// ar-EG: 'صفحة المخدوم'
  String get openMember => 'صفحة المخدوم';

  /// ar-EG: 'مشوار الكل'
  String get everyone => 'مشوار الكل';

  /// ar-EG: 'اضغط لعرض تفاصيل النقط'
  String get rowHint => 'اضغط لعرض تفاصيل النقط';

  /// ar-EG: 'السنة'
  String get studyYear => 'السنة';

  /// ar-EG: 'الفترة'
  String get period => 'الفترة';

  /// ar-EG: '(year) {السنة (من النيروز)} (month) {الشهر ده}'
  String periodChoice({required LeaderboardPeriod period}) {
    switch (period) {
      case LeaderboardPeriod.year:
        return 'السنة (من النيروز)';
      case LeaderboardPeriod.month:
        return 'الشهر ده';
    }
  }

  /// ar-EG: '(one) {نقطة واحدة} (two) {نقطتين} (few) {${points: wholeNumber} نقط} (other) {${points: wholeNumber} نقطة}'
  String points({required num points}) =>
      (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
        points,
        one: 'نقطة واحدة',
        two: 'نقطتين',
        few: '${_root.$meta.types['wholeNumber']!.format(points)} نقط',
        other: '${_root.$meta.types['wholeNumber']!.format(points)} نقطة',
      );

  /// ar-EG: 'المركز ${rank: wholeNumber}، ${name: String}، ${points: String}'
  String entrySemantics({
    required num rank,
    required String name,
    required String points,
  }) =>
      'المركز ${_root.$meta.types['wholeNumber']!.format(rank)}، ${name}، ${points}';
}

// Path: notebookClass.requestsTab
class Translations$notebookClass$requestsTab$ar_EG {
  Translations$notebookClass$requestsTab$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الطلبات (${count: wholeNumber})'
  String count({required num count}) =>
      'الطلبات (${_root.$meta.types['wholeNumber']!.format(count)})';

  /// ar-EG: 'الطلبات، ${requests: String}'
  String semantics({required String requests}) => 'الطلبات، ${requests}';
}

// Path: notebookDay.screen
class Translations$notebookDay$screen$ar_EG {
  Translations$notebookDay$screen$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تعذر تحميل النوتة'
  String get loadFailed => 'تعذر تحميل النوتة';

  /// ar-EG: 'النوتة مش متاحة لحسابك دلوقتي'
  String get offTitle => 'النوتة مش متاحة لحسابك دلوقتي';

  /// ar-EG: 'أول ما تتفتح لحسابك هتلاقيها هنا.'
  String get offHint => 'أول ما تتفتح لحسابك هتلاقيها هنا.';
}

// Path: notebookDay.appBar
class Translations$notebookDay$appBar$ar_EG {
  Translations$notebookDay$appBar$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'قانوني الروحي'
  String get ownRule => 'قانوني الروحي';

  /// ar-EG: 'أوسمتي'
  String get medals => 'أوسمتي';

  /// ar-EG: 'حسابي'
  String get account => 'حسابي';

  /// ar-EG: 'إجاباتي'
  String get answers => 'إجاباتي';
}

// Path: notebookDay.notice
class Translations$notebookDay$notice$ar_EG {
  Translations$notebookDay$notice$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: '(communion) {تم تسجيل التناول} (confession) {تم تسجيل الاعتراف}'
  String sacramentRecorded({required SacramentKind kind}) {
    switch (kind) {
      case SacramentKind.communion:
        return 'تم تسجيل التناول';
      case SacramentKind.confession:
        return 'تم تسجيل الاعتراف';
    }
  }

  /// ar-EG: '(one) {علامة كانت محفوظة من غير نت متسجلتش: النوتة رفضتها.} (two) {علامتين كانوا محفوظين من غير نت متسجلوش: النوتة رفضتهم.} (few) {${count: wholeNumber} علامات كانت محفوظة من غير نت متسجلتش: النوتة رفضتها.} (other) {${count: wholeNumber} علامة كانت محفوظة من غير نت متسجلتش: النوتة رفضتها.}'
  String marksRefused({
    required num count,
  }) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
    count,
    one: 'علامة كانت محفوظة من غير نت متسجلتش: النوتة رفضتها.',
    two: 'علامتين كانوا محفوظين من غير نت متسجلوش: النوتة رفضتهم.',
    few:
        '${_root.$meta.types['wholeNumber']!.format(count)} علامات كانت محفوظة من غير نت متسجلتش: النوتة رفضتها.',
    other:
        '${_root.$meta.types['wholeNumber']!.format(count)} علامة كانت محفوظة من غير نت متسجلتش: النوتة رفضتها.',
  );

  /// ar-EG: '(one) {مبروك! وصلت لسلسلة يوم واحد} (two) {مبروك! وصلت لسلسلة يومين متواصلين} (few) {مبروك! وصلت لسلسلة ${days: wholeNumber} أيام متواصلة} (other) {مبروك! وصلت لسلسلة ${days: wholeNumber} يوم متواصل}'
  String streakMilestone({
    required num days,
  }) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
    days,
    one: 'مبروك! وصلت لسلسلة يوم واحد',
    two: 'مبروك! وصلت لسلسلة يومين متواصلين',
    few:
        'مبروك! وصلت لسلسلة ${_root.$meta.types['wholeNumber']!.format(days)} أيام متواصلة',
    other:
        'مبروك! وصلت لسلسلة ${_root.$meta.types['wholeNumber']!.format(days)} يوم متواصل',
  );
}

// Path: notebookDay.offlineBanner
class Translations$notebookDay$offlineBanner$ar_EG {
  Translations$notebookDay$offlineBanner$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: '(one) {فيه علامة محفوظة وهتتبعت أول ما النت يرجع} (two) {فيه علامتين محفوظين وهيتبعتوا أول ما النت يرجع} (few) {فيه ${count: wholeNumber} علامات محفوظة وهتتبعت أول ما النت يرجع} (other) {فيه ${count: wholeNumber} علامة محفوظة وهتتبعت أول ما النت يرجع}'
  String queuedMarks({
    required num count,
  }) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
    count,
    one: 'فيه علامة محفوظة وهتتبعت أول ما النت يرجع',
    two: 'فيه علامتين محفوظين وهيتبعتوا أول ما النت يرجع',
    few:
        'فيه ${_root.$meta.types['wholeNumber']!.format(count)} علامات محفوظة وهتتبعت أول ما النت يرجع',
    other:
        'فيه ${_root.$meta.types['wholeNumber']!.format(count)} علامة محفوظة وهتتبعت أول ما النت يرجع',
  );
}

// Path: notebookDay.header
class Translations$notebookDay$header$ar_EG {
  Translations$notebookDay$header$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'اضغط لعرض تفاصيل شجرتك ومستواك'
  String get openProgressHint => 'اضغط لعرض تفاصيل شجرتك ومستواك';

  /// ar-EG: 'شجرتك شربت ${dayName: String}'
  String watered({required String dayName}) => 'شجرتك شربت ${dayName}';

  /// ar-EG: 'فاضل ${count: wholeNumber} من مية ${dayName: String}'
  String waterLeft({required num count, required String dayName}) =>
      'فاضل ${_root.$meta.types['wholeNumber']!.format(count)} من مية ${dayName}';

  /// ar-EG: '${levelName: String}، ج${part: wholeNumber}'
  String level({required String levelName, required num part}) =>
      '${levelName}، ج${_root.$meta.types['wholeNumber']!.format(part)}';

  /// ar-EG: 'شجرتك ${shape: String}، ${thirst: String}'
  String treeSemantics({required String shape, required String thirst}) =>
      'شجرتك ${shape}، ${thirst}';

  /// ar-EG: '${shape: String} · المرحلة ${stage: wholeNumber}'
  String treeStage({required String shape, required num stage}) =>
      '${shape} · المرحلة ${_root.$meta.types['wholeNumber']!.format(stage)}';
}

// Path: notebookDay.weekStrip
class Translations$notebookDay$weekStrip$ar_EG {
  Translations$notebookDay$weekStrip$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'اضغط لاختيار اليوم'
  String get selectHint => 'اضغط لاختيار اليوم';

  /// ar-EG: 'مكتمل'
  String get complete => 'مكتمل';

  /// ar-EG: 'معلّم جزئياً'
  String get partlyMarked => 'معلّم جزئياً';

  /// ar-EG: 'غير معلّم'
  String get notMarked => 'غير معلّم';

  /// ar-EG: 'يوم ${day: String}: ${status: String}'
  String semantics({required String day, required String status}) =>
      'يوم ${day}: ${status}';

  /// ar-EG: 'يوم ${weekday: String} ${day: wholeNumber}: ${status: String}'
  String daySemantics({
    required String weekday,
    required num day,
    required String status,
  }) =>
      'يوم ${weekday} ${_root.$meta.types['wholeNumber']!.format(day)}: ${status}';
}

// Path: notebookDay.water
class Translations$notebookDay$water$ar_EG {
  Translations$notebookDay$water$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'مية ${dayName: String}'
  String title({required String dayName}) => 'مية ${dayName}';

  /// ar-EG: 'مية النهارده'
  String get titleToday => 'مية النهارده';

  /// ar-EG: 'اتسقت'
  String get watered => 'اتسقت';

  /// ar-EG: 'لسه'
  String get notYet => 'لسه';

  /// ar-EG: 'مكتمل'
  String get full => 'مكتمل';

  /// ar-EG: 'غير مكتمل'
  String get notFull => 'غير مكتمل';
}

// Path: notebookDay.checks
class Translations$notebookDay$checks$ar_EG {
  Translations$notebookDay$checks$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'باقي الصلوات'
  String get otherPrayers => 'باقي الصلوات';

  /// ar-EG: 'باقي القانون'
  String get restOfRule => 'باقي القانون';
}

// Path: notebookDay.ringCounter
class Translations$notebookDay$ringCounter$ar_EG {
  Translations$notebookDay$ringCounter$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'إنقاص ${label: String}'
  String decrease({required String label}) => 'إنقاص ${label}';

  /// ar-EG: 'زيادة ${label: String}'
  String increase({required String label}) => 'زيادة ${label}';

  /// ar-EG: '${label: String}: ${count: wholeNumber} من ${target: wholeNumber}'
  String semantics({
    required String label,
    required num count,
    required num target,
  }) =>
      '${label}: ${_root.$meta.types['wholeNumber']!.format(count)} من ${_root.$meta.types['wholeNumber']!.format(target)}';

  /// ar-EG: '${label: String}: ${count: wholeNumber} من ${target: wholeNumber}، مكتمل'
  String completeSemantics({
    required String label,
    required num count,
    required num target,
  }) =>
      '${label}: ${_root.$meta.types['wholeNumber']!.format(count)} من ${_root.$meta.types['wholeNumber']!.format(target)}، مكتمل';
}

// Path: notebookDay.sacraments
class Translations$notebookDay$sacraments$ar_EG {
  Translations$notebookDay$sacraments$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'التناول'
  String get communion => 'التناول';

  /// ar-EG: 'الاعتراف'
  String get confession => 'الاعتراف';
}

// Path: notebookDay.tree
class Translations$notebookDay$tree$ar_EG {
  Translations$notebookDay$tree$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'اسقيها قبل يوم ${date: String} عشان متدبلش'
  String waterBefore({required String date}) =>
      'اسقيها قبل يوم ${date} عشان متدبلش';

  /// ar-EG: '${shape: String}، الحالة: ${thirst: String}، المرحلة ${stage: wholeNumber}'
  String statusSemantics({
    required String shape,
    required String thirst,
    required num stage,
  }) =>
      '${shape}، الحالة: ${thirst}، المرحلة ${_root.$meta.types['wholeNumber']!.format(stage)}';

  /// ar-EG: 'الحالة: ${thirst: String} · المرحلة ${stage: wholeNumber}'
  String status({required String thirst, required num stage}) =>
      'الحالة: ${thirst} · المرحلة ${_root.$meta.types['wholeNumber']!.format(stage)}';
}

// Path: notebookDay.progressSheet
class Translations$notebookDay$progressSheet$ar_EG {
  Translations$notebookDay$progressSheet$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'شجرتي ومستوايا'
  String get title => 'شجرتي ومستوايا';

  /// ar-EG: 'سلسلة الأيام'
  String get streak => 'سلسلة الأيام';

  /// ar-EG: 'أطول سلسلة'
  String get longestStreak => 'أطول سلسلة';

  /// ar-EG: 'بيتحسب في السلسلة: ${items: String}'
  String countedItems({required String items}) => 'بيتحسب في السلسلة: ${items}';

  /// ar-EG: '${levelName: String}، الجزء ${part: wholeNumber}'
  String levelAndPart({required String levelName, required num part}) =>
      '${levelName}، الجزء ${_root.$meta.types['wholeNumber']!.format(part)}';

  /// ar-EG: '${done: wholeNumber} من ${needed: wholeNumber} يوم مكتمل'
  String completeDays({required num done, required num needed}) =>
      '${_root.$meta.types['wholeNumber']!.format(done)} من ${_root.$meta.types['wholeNumber']!.format(needed)} يوم مكتمل';

  /// ar-EG: 'تقدم المستوى: ${done: wholeNumber} من ${needed: wholeNumber} يوم مكتمل'
  String levelProgressSemantics({required num done, required num needed}) =>
      'تقدم المستوى: ${_root.$meta.types['wholeNumber']!.format(done)} من ${_root.$meta.types['wholeNumber']!.format(needed)} يوم مكتمل';

  /// ar-EG: '(one) {الهدف الجاي: سلسلة يوم واحد} (two) {الهدف الجاي: سلسلة يومين} (few) {الهدف الجاي: سلسلة ${days: wholeNumber} أيام} (other) {الهدف الجاي: سلسلة ${days: wholeNumber} يوم}'
  String nextMilestone({
    required num days,
  }) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
    days,
    one: 'الهدف الجاي: سلسلة يوم واحد',
    two: 'الهدف الجاي: سلسلة يومين',
    few:
        'الهدف الجاي: سلسلة ${_root.$meta.types['wholeNumber']!.format(days)} أيام',
    other:
        'الهدف الجاي: سلسلة ${_root.$meta.types['wholeNumber']!.format(days)} يوم',
  );
}

// Path: notebookLibrary.stats
class Translations$notebookLibrary$stats$ar_EG {
  Translations$notebookLibrary$stats$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'كتاب'
  String get books => 'كتاب';

  /// ar-EG: 'خلّصوا كتاب'
  String get finished => 'خلّصوا كتاب';

  /// ar-EG: 'فتحوا كتب'
  String get opened => 'فتحوا كتب';
}

// Path: notebookLibrary.outcome
class Translations$notebookLibrary$outcome$ar_EG {
  Translations$notebookLibrary$outcome$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تمت إضافة الكتاب للمكتبة'
  String get added => 'تمت إضافة الكتاب للمكتبة';

  /// ar-EG: 'اتمسح «${title: String}»'
  String deleted({required String title}) => 'اتمسح «${title}»';

  /// ar-EG: 'إضافة الكتب ومسحها للأب الكاهن بس'
  String get forbidden => 'إضافة الكتب ومسحها للأب الكاهن بس';
}

// Path: notebookLibrary.deleteDialog
class Translations$notebookLibrary$deleteDialog$ar_EG {
  Translations$notebookLibrary$deleteDialog$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'امسح «${title: String}»؟'
  String title({required String title}) => 'امسح «${title}»؟';

  /// ar-EG: 'هيختفي من مكتبة كل المخدومين، وقراياتهم بتفضل محفوظة.'
  String get explanation =>
      'هيختفي من مكتبة كل المخدومين، وقراياتهم بتفضل محفوظة.';

  /// ar-EG: 'امسح'
  String get confirm => 'امسح';
}

// Path: notebookLibrary.book
class Translations$notebookLibrary$book$ar_EG {
  Translations$notebookLibrary$book$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'فتحوه ${count: wholeNumber}'
  String opened({required num count}) =>
      'فتحوه ${_root.$meta.types['wholeNumber']!.format(count)}';

  /// ar-EG: 'خلّصوه ${count: wholeNumber}'
  String finished({required num count}) =>
      'خلّصوه ${_root.$meta.types['wholeNumber']!.format(count)}';

  /// ar-EG: 'مسح الكتاب'
  String get delete => 'مسح الكتاب';

  /// ar-EG: '(one) {صفحة واحدة} (two) {صفحتين} (few) {${count: wholeNumber} صفحات} (other) {${count: wholeNumber} صفحة}'
  String pages({required num count}) =>
      (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
        count,
        one: 'صفحة واحدة',
        two: 'صفحتين',
        few: '${_root.$meta.types['wholeNumber']!.format(count)} صفحات',
        other: '${_root.$meta.types['wholeNumber']!.format(count)} صفحة',
      );
}

// Path: notebookLibrary.form
class Translations$notebookLibrary$form$ar_EG {
  Translations$notebookLibrary$form$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'ضيف كتاب للمكتبة'
  String get title => 'ضيف كتاب للمكتبة';

  /// ar-EG: 'لينك الكتاب من جوجل درايف'
  String get driveUrl => 'لينك الكتاب من جوجل درايف';

  /// ar-EG: 'اسم الكتاب'
  String get bookTitle => 'اسم الكتاب';

  /// ar-EG: 'الكاتب (اختياري)'
  String get author => 'الكاتب (اختياري)';

  /// ar-EG: 'التصنيف (اختياري)'
  String get category => 'التصنيف (اختياري)';

  /// ar-EG: 'عدد الصفحات'
  String get pages => 'عدد الصفحات';

  /// ar-EG: 'كلمة للمخدومين (اختياري)'
  String get note => 'كلمة للمخدومين (اختياري)';

  /// ar-EG: '(primary) {ابتدائي} (prep) {إعدادي} (secondary) {ثانوي} (university) {جامعة} (servant) {خدام}'
  String stage({required LibraryStage stage}) {
    switch (stage) {
      case LibraryStage.primary:
        return 'ابتدائي';
      case LibraryStage.prep:
        return 'إعدادي';
      case LibraryStage.secondary:
        return 'ثانوي';
      case LibraryStage.university:
        return 'جامعة';
      case LibraryStage.servant:
        return 'خدام';
    }
  }

  /// ar-EG: 'من غير اختيار: الكنيسة كلها تشوفه'
  String get stagesHint => 'من غير اختيار: الكنيسة كلها تشوفه';

  /// ar-EG: 'ابعتلهم إشعار'
  String get notify => 'ابعتلهم إشعار';

  /// ar-EG: 'في كتاب جديد في المكتبة'
  String get defaultNotification => 'في كتاب جديد في المكتبة';

  /// ar-EG: '«في كتاب جديد في المكتبة»'
  String get notifyHint => '«في كتاب جديد في المكتبة»';

  /// ar-EG: 'نص الإشعار (اختياري)'
  String get notifyText => 'نص الإشعار (اختياري)';

  /// ar-EG: 'ضيف الكتاب'
  String get submit => 'ضيف الكتاب';

  /// ar-EG: '(titleMissing) {اكتب عنوان الكتاب} (driveUrlInvalid) {اكتب لينك ملف من جوجل درايف (https)} (pagesInvalid) {اكتب عدد صفحات من ١ لـ ١٠٠٠٠}'
  String error({required AddBookError error}) {
    switch (error) {
      case AddBookError.titleMissing:
        return 'اكتب عنوان الكتاب';
      case AddBookError.driveUrlInvalid:
        return 'اكتب لينك ملف من جوجل درايف (https)';
      case AddBookError.pagesInvalid:
        return 'اكتب عدد صفحات من ١ لـ ١٠٠٠٠';
    }
  }
}

// Path: notebookMedals.amount
class Translations$notebookMedals$amount$ar_EG {
  Translations$notebookMedals$amount$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: '(one) {يوم} (two) {يومين} (few) {${count: wholeNumber} أيام} (other) {${count: wholeNumber} يوم}'
  String days({required num count}) =>
      (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
        count,
        one: 'يوم',
        two: 'يومين',
        few: '${_root.$meta.types['wholeNumber']!.format(count)} أيام',
        other: '${_root.$meta.types['wholeNumber']!.format(count)} يوم',
      );

  /// ar-EG: '(one) {مرحلة} (two) {مرحلتين} (few) {${count: wholeNumber} مراحل} (other) {${count: wholeNumber} مرحلة}'
  String stages({required num count}) =>
      (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
        count,
        one: 'مرحلة',
        two: 'مرحلتين',
        few: '${_root.$meta.types['wholeNumber']!.format(count)} مراحل',
        other: '${_root.$meta.types['wholeNumber']!.format(count)} مرحلة',
      );

  /// ar-EG: '(one) {ثمرة} (two) {ثمرتين} (few) {${count: wholeNumber} ثمرات} (other) {${count: wholeNumber} ثمرة}'
  String fruits({required num count}) =>
      (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
        count,
        one: 'ثمرة',
        two: 'ثمرتين',
        few: '${_root.$meta.types['wholeNumber']!.format(count)} ثمرات',
        other: '${_root.$meta.types['wholeNumber']!.format(count)} ثمرة',
      );

  /// ar-EG: '(one) {مستوى} (two) {مستويين} (few) {${count: wholeNumber} مستويات} (other) {${count: wholeNumber} مستوى}'
  String levels({required num count}) =>
      (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
        count,
        one: 'مستوى',
        two: 'مستويين',
        few: '${_root.$meta.types['wholeNumber']!.format(count)} مستويات',
        other: '${_root.$meta.types['wholeNumber']!.format(count)} مستوى',
      );
}

// Path: notebookMedals.earnedBy
class Translations$notebookMedals$earnedBy$ar_EG {
  Translations$notebookMedals$earnedBy$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'شجرتك توصل للمرحلة ${stage: wholeNumber}.'
  String treeStage({required num stage}) =>
      'شجرتك توصل للمرحلة ${_root.$meta.types['wholeNumber']!.format(stage)}.';

  /// ar-EG: 'شجرتك تطرح أول ثمرها.'
  String get firstFruit => 'شجرتك تطرح أول ثمرها.';

  List<String> get levelOrdinals => [
    'الأول',
    'التاني',
    'التالت',
    'الرابع',
    'الخامس',
    'السادس',
    'السابع',
    'التامن',
    'التاسع',
    'العاشر',
  ];

  /// ar-EG: 'توصل للمستوى ${ordinal: String}.'
  String level({required String ordinal}) => 'توصل للمستوى ${ordinal}.';

  /// ar-EG: 'توصل للمستوى ${level: wholeNumber}.'
  String laterLevel({required num level}) =>
      'توصل للمستوى ${_root.$meta.types['wholeNumber']!.format(level)}.';

  /// ar-EG: 'تكمّل نوتتك (one) {يوم} (two) {يومين} (few) {${count: wholeNumber} أيام} (other) {${count: wholeNumber} يوم} ورا بعض.'
  String longestStreak({required num count}) =>
      'تكمّل نوتتك ${_root.notebookMedals.amount.days(count: count)} ورا بعض.';

  /// ar-EG: 'تكمّل (one) {يوم} (two) {يومين} (few) {${count: wholeNumber} أيام} (other) {${count: wholeNumber} يوم} في نوتتك.'
  String completeDays({required num count}) =>
      'تكمّل ${_root.notebookMedals.amount.days(count: count)} في نوتتك.';

  /// ar-EG: 'شجرتك تطرح (one) {ثمرة} (two) {ثمرتين} (few) {${count: wholeNumber} ثمرات} (other) {${count: wholeNumber} ثمرة}.'
  String fruits({required num count}) =>
      'شجرتك تطرح ${_root.notebookMedals.amount.fruits(count: count)}.';
}

// Path: notebookMedals.collection
class Translations$notebookMedals$collection$ar_EG {
  Translations$notebookMedals$collection$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: '${value: wholeNumber} من ${goal: wholeNumber} وسام'
  String count({required num value, required num goal}) =>
      '${_root.$meta.types['wholeNumber']!.format(value)} من ${_root.$meta.types['wholeNumber']!.format(goal)} وسام';

  /// ar-EG: 'الجاي: ${medal: String}'
  String next({required String medal}) => 'الجاي: ${medal}';

  /// ar-EG: 'آخر وسام: ${medal: String}'
  String lastEarned({required String medal}) => 'آخر وسام: ${medal}';

  /// ar-EG: 'لسه مفيش أوسمة، وأول وسام قريب'
  String get noneEarned => 'لسه مفيش أوسمة، وأول وسام قريب';
}

// Path: notebookMedals.status
class Translations$notebookMedals$status$ar_EG {
  Translations$notebookMedals$status$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'اتاخد في ${date: String}'
  String earnedOn({required String date}) => 'اتاخد في ${date}';

  /// ar-EG: 'فاضل ${amount: String}'
  String left({required String amount}) => 'فاضل ${amount}';

  /// ar-EG: 'لحد دلوقتي ${progress: String}'
  String soFar({required String progress}) => 'لحد دلوقتي ${progress}';
}

// Path: notebookMedals.tile
class Translations$notebookMedals$tile$ar_EG {
  Translations$notebookMedals$tile$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'وسام ${medal: String}'
  String earned({required String medal}) => 'وسام ${medal}';

  /// ar-EG: 'وسام لسه مقفول: ${medal: String}'
  String locked({required String medal}) => 'وسام لسه مقفول: ${medal}';

  /// ar-EG: 'اضغط لعرض التفاصيل'
  String get openHint => 'اضغط لعرض التفاصيل';
}

// Path: notebookMedals.sheet
class Translations$notebookMedals$sheet$ar_EG {
  Translations$notebookMedals$sheet$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'إزاي يتاخد'
  String get howToEarn => 'إزاي يتاخد';
}

// Path: notebookRequests.sections
class Translations$notebookRequests$sections$ar_EG {
  Translations$notebookRequests$sections$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'انضمام (${count: wholeNumber})'
  String join({required num count}) =>
      'انضمام (${_root.$meta.types['wholeNumber']!.format(count)})';

  /// ar-EG: 'تعديل بيانات (${count: wholeNumber})'
  String edit({required num count}) =>
      'تعديل بيانات (${_root.$meta.types['wholeNumber']!.format(count)})';
}

// Path: notebookRequests.bell
class Translations$notebookRequests$bell$ar_EG {
  Translations$notebookRequests$bell$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: '(one) {الطلبات، طلب جديد} (two) {الطلبات، طلبين جداد} (other) {الطلبات، ${count: wholeNumber} جديدة}'
  String newRequests({required num count}) =>
      (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
        count,
        one: 'الطلبات، طلب جديد',
        two: 'الطلبات، طلبين جداد',
        other:
            'الطلبات، ${_root.$meta.types['wholeNumber']!.format(count)} جديدة',
      );
}

// Path: notebookRequests.outcome
class Translations$notebookRequests$outcome$ar_EG {
  Translations$notebookRequests$outcome$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تم قبول طلب ${name: String}'
  String linkApproved({required String name}) => 'تم قبول طلب ${name}';

  /// ar-EG: 'تم رفض طلب ${name: String}'
  String linkRejected({required String name}) => 'تم رفض طلب ${name}';

  /// ar-EG: '${name: String} فضل في الفصل'
  String joinedKept({required String name}) => '${name} فضل في الفصل';

  /// ar-EG: '${name: String} اتشال من الفصل'
  String joinedRemoved({required String name}) => '${name} اتشال من الفصل';

  /// ar-EG: 'تمت الموافقة على تعديل ${name: String}'
  String editApproved({required String name}) =>
      'تمت الموافقة على تعديل ${name}';

  /// ar-EG: 'تمت الموافقة على تعديل ${name: String}، وهيظهر في بياناته بعد شوية'
  String editApprovedWaits({required String name}) =>
      'تمت الموافقة على تعديل ${name}، وهيظهر في بياناته بعد شوية';

  /// ar-EG: 'تم رفض تعديل ${name: String}'
  String editRejected({required String name}) => 'تم رفض تعديل ${name}';

  /// ar-EG: 'الطلب ده اتحسم قبل كده بشكل تاني، حدّثنا القائمة'
  String get alreadyDecided =>
      'الطلب ده اتحسم قبل كده بشكل تاني، حدّثنا القائمة';

  /// ar-EG: '(zero) {مفيش طلبات اتأكدت} (one) {تم تأكيد طلب واحد} (two) {تم تأكيد طلبين} (few) {تم تأكيد ${count: wholeNumber} طلبات} (other) {تم تأكيد ${count: wholeNumber} طلب}'
  String linksApproved({
    required num count,
  }) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
    count,
    zero: 'مفيش طلبات اتأكدت',
    one: 'تم تأكيد طلب واحد',
    two: 'تم تأكيد طلبين',
    few: 'تم تأكيد ${_root.$meta.types['wholeNumber']!.format(count)} طلبات',
    other: 'تم تأكيد ${_root.$meta.types['wholeNumber']!.format(count)} طلب',
  );
}

// Path: notebookRequests.link
class Translations$notebookRequests$link$ar_EG {
  Translations$notebookRequests$link$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: '(high) {تطابق قوي} (medium) {تطابق متوسط} (weak) {مفيش تطابق}'
  String tier({required LinkRequestTier tier}) {
    switch (tier) {
      case LinkRequestTier.high:
        return 'تطابق قوي';
      case LinkRequestTier.medium:
        return 'تطابق متوسط';
      case LinkRequestTier.weak:
        return 'مفيش تطابق';
    }
  }

  /// ar-EG: '(join) {بيانات مكتوبة} (sibling) {أخ أو أخت} (written) {سجّل من لينك الفصل}'
  String source({required LinkRequestSource source}) {
    switch (source) {
      case LinkRequestSource.join:
        return 'بيانات مكتوبة';
      case LinkRequestSource.sibling:
        return 'أخ أو أخت';
      case LinkRequestSource.written:
        return 'سجّل من لينك الفصل';
    }
  }

  /// ar-EG: '(provisional) {مربوط مؤقتاً} (pending) {بانتظار الموافقة} (approved) {اتقبل} (rejected) {اترفض}'
  String state({required LinkRequestState state}) {
    switch (state) {
      case LinkRequestState.provisional:
        return 'مربوط مؤقتاً';
      case LinkRequestState.pending:
        return 'بانتظار الموافقة';
      case LinkRequestState.approved:
        return 'اتقبل';
      case LinkRequestState.rejected:
        return 'اترفض';
    }
  }

  /// ar-EG: '(self) {رقمه هو} (father) {رقم الأب} (mother) {رقم الأم}'
  String phoneMatch({required PhoneMatch match}) {
    switch (match) {
      case PhoneMatch.self:
        return 'رقمه هو';
      case PhoneMatch.father:
        return 'رقم الأب';
      case PhoneMatch.mother:
        return 'رقم الأم';
    }
  }

  /// ar-EG: 'توأم'
  String get twin => 'توأم';

  /// ar-EG: 'تاريخ الميلاد المكتوب: ${date: String}'
  String typedBirthDate({required String date}) =>
      'تاريخ الميلاد المكتوب: ${date}';

  /// ar-EG: 'المطابق في الكنيسة: ${names: String}'
  String held({required String names}) => 'المطابق في الكنيسة: ${names}';

  /// ar-EG: 'اقبل في الفصل'
  String get approve => 'اقبل في الفصل';

  /// ar-EG: 'أكّد المطابقين'
  String get approveAll => 'أكّد المطابقين';

  /// ar-EG: 'مفيش طلبات انضمام دلوقتي'
  String get emptyTitle => 'مفيش طلبات انضمام دلوقتي';

  /// ar-EG: 'أول ما حد يطلب ينضم لفصل من فصولك أو يدخل من لينك الفصل، هيظهر هنا.'
  String get emptyHint =>
      'أول ما حد يطلب ينضم لفصل من فصولك أو يدخل من لينك الفصل، هيظهر هنا.';

  /// ar-EG: 'الموبايل المكتوب هو ${owner: String}'
  String typedPhoneIs({required String owner}) =>
      'الموبايل المكتوب هو ${owner}';
}

// Path: notebookRequests.rejectLinkDialog
class Translations$notebookRequests$rejectLinkDialog$ar_EG {
  Translations$notebookRequests$rejectLinkDialog$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'ترفض طلب ${name: String}؟'
  String title({required String name}) => 'ترفض طلب ${name}؟';

  /// ar-EG: 'هنقوله إن الطلب ما اتقبلش. يقدر يكلّمك أو يطلب تاني من الأبلكيشن.'
  String get explanation =>
      'هنقوله إن الطلب ما اتقبلش. يقدر يكلّمك أو يطلب تاني من الأبلكيشن.';

  /// ar-EG: 'ارفض الطلب'
  String get confirm => 'ارفض الطلب';
}

// Path: notebookRequests.joinedByLink
class Translations$notebookRequests$joinedByLink$ar_EG {
  Translations$notebookRequests$joinedByLink$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'دخل من لينك الفصل'
  String get title => 'دخل من لينك الفصل';

  /// ar-EG: 'اتضاف للفصل على طول، راجعه'
  String get note => 'اتضاف للفصل على طول، راجعه';

  /// ar-EG: 'موجود في بيانات الفصل'
  String get inClassData => 'موجود في بيانات الفصل';

  /// ar-EG: 'مش في بيانات الفصل'
  String get notInClassData => 'مش في بيانات الفصل';

  /// ar-EG: 'تمام، سيبه'
  String get keep => 'تمام، سيبه';

  /// ar-EG: 'شيله من الفصل'
  String get remove => 'شيله من الفصل';

  /// ar-EG: 'تشيل ${name: String} من الفصل؟'
  String removeTitle({required String name}) => 'تشيل ${name} من الفصل؟';

  /// ar-EG: 'هيخرج من الفصل ويتفك ربط حسابه، والعلامات اللي سجّلها من ساعة ما دخل هتتمسح.'
  String get removeExplanation =>
      'هيخرج من الفصل ويتفك ربط حسابه، والعلامات اللي سجّلها من ساعة ما دخل هتتمسح.';
}

// Path: notebookRequests.written
class Translations$notebookRequests$written$ar_EG {
  Translations$notebookRequests$written$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'موبايله: ${number: String}'
  String phone({required String number}) => 'موبايله: ${number}';

  /// ar-EG: 'الأب: ${number: String}'
  String fatherPhone({required String number}) => 'الأب: ${number}';

  /// ar-EG: 'الأم: ${number: String}'
  String motherPhone({required String number}) => 'الأم: ${number}';
}

// Path: notebookRequests.edit
class Translations$notebookRequests$edit$ar_EG {
  Translations$notebookRequests$edit$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: '(name) {الاسم} (birthDate) {تاريخ الميلاد} (gender) {النوع} (studyYear) {السنة الدراسية} (phone) {رقم الموبايل} (fatherPhone) {رقم الأب} (motherPhone) {رقم الأم}'
  String field({required EditRequestField field}) {
    switch (field) {
      case EditRequestField.name:
        return 'الاسم';
      case EditRequestField.birthDate:
        return 'تاريخ الميلاد';
      case EditRequestField.gender:
        return 'النوع';
      case EditRequestField.studyYear:
        return 'السنة الدراسية';
      case EditRequestField.phone:
        return 'رقم الموبايل';
      case EditRequestField.fatherPhone:
        return 'رقم الأب';
      case EditRequestField.motherPhone:
        return 'رقم الأم';
    }
  }

  /// ar-EG: 'عايز يبقى: ${value: String}'
  String asked({required String value}) => 'عايز يبقى: ${value}';

  /// ar-EG: 'ملاحظة: ${note: String}'
  String note({required String note}) => 'ملاحظة: ${note}';

  /// ar-EG: 'وافق'
  String get approve => 'وافق';

  /// ar-EG: 'مفيش طلبات تعديل دلوقتي'
  String get emptyTitle => 'مفيش طلبات تعديل دلوقتي';

  /// ar-EG: 'لما حد من فصولك يطلب يعدّل بياناته من الأبلكيشن، هيظهر هنا.'
  String get emptyHint =>
      'لما حد من فصولك يطلب يعدّل بياناته من الأبلكيشن، هيظهر هنا.';

  /// ar-EG: '${field: String} دلوقتي: ${value: String}'
  String current({required String field, required String value}) =>
      '${field} دلوقتي: ${value}';

  /// ar-EG: 'مسح'
  String get cleared => 'مسح';
}

// Path: notebookRequests.rejectEditDialog
class Translations$notebookRequests$rejectEditDialog$ar_EG {
  Translations$notebookRequests$rejectEditDialog$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'ترفض تعديل ${name: String}؟'
  String title({required String name}) => 'ترفض تعديل ${name}؟';

  /// ar-EG: 'سبب الرفض (اختياري)'
  String get reason => 'سبب الرفض (اختياري)';

  /// ar-EG: 'ارفض التعديل'
  String get confirm => 'ارفض التعديل';
}

// Path: notebookRequests.studyYear
class Translations$notebookRequests$studyYear$ar_EG {
  Translations$notebookRequests$studyYear$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations
  late final Translations$notebookRequests$studyYear$school$ar_EG school =
      Translations$notebookRequests$studyYear$school$ar_EG._(_root);

  /// ar-EG: 'جامعة (سنة ${year: wholeNumber})'
  String university({required num year}) =>
      'جامعة (سنة ${_root.$meta.types['wholeNumber']!.format(year)})';
}

// Path: notebookRequests.invite
class Translations$notebookRequests$invite$ar_EG {
  Translations$notebookRequests$invite$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'لينك الدعوة'
  String get title => 'لينك الدعوة';

  /// ar-EG: 'اعمل لينك دعوة لـ${className: String}'
  String create({required String className}) => 'اعمل لينك دعوة لـ${className}';

  /// ar-EG: 'اللي يدخل منه بينضم للفصل على طول، فشاركه مع فصلك بس'
  String get joinsDirectly =>
      'اللي يدخل منه بينضم للفصل على طول، فشاركه مع فصلك بس';

  /// ar-EG: 'صالح لحد ${date: String}'
  String validUntil({required String date}) => 'صالح لحد ${date}';

  /// ar-EG: 'رمز QR لدعوة ${className: String}'
  String qrSemantics({required String className}) =>
      'رمز QR لدعوة ${className}';

  /// ar-EG: 'تم نسخ لينك الدعوة'
  String get copied => 'تم نسخ لينك الدعوة';

  /// ar-EG: 'انضم لفصل ${className: String} في تطبيق خين اتفي: ${link: String}'
  String shareMessage({required String className, required String link}) =>
      'انضم لفصل ${className} في تطبيق خين اتفي:\n${link}';
}

// Path: notebookRules.ruleName
class Translations$notebookRules$ruleName$ar_EG {
  Translations$notebookRules$ruleName$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'القانون الجماعي'
  String get unnamed => 'القانون الجماعي';

  /// ar-EG: 'قانون ${name: String}'
  String named({required String name}) => 'قانون ${name}';
}

// Path: notebookRules.origin
class Translations$notebookRules$origin$ar_EG {
  Translations$notebookRules$origin$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'من ${from: String}'
  String from({required String from}) => 'من ${from}';

  /// ar-EG: 'حطّه ${name: String}'
  String setBy({required String name}) => 'حطّه ${name}';

  /// ar-EG: 'زوّده ${rule: String} لـ ${target: wholeNumber}'
  String raised({required String rule, required num target}) =>
      'زوّده ${rule} لـ ${_root.$meta.types['wholeNumber']!.format(target)}';
}

// Path: notebookRules.setBy
class Translations$notebookRules$setBy$ar_EG {
  Translations$notebookRules$setBy$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'من البرنامج'
  String get program => 'من البرنامج';

  /// ar-EG: 'شخصي'
  String get personal => 'شخصي';

  /// ar-EG: 'من يوم: ${date: String}'
  String since({required String date}) => 'من يوم: ${date}';
}

// Path: notebookRules.summary
class Translations$notebookRules$summary$ar_EG {
  Translations$notebookRules$summary$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: '(one) {وبند زيادة} (two) {وبندين زيادة} (few) {و${count: wholeNumber} بنود زيادة} (other) {و${count: wholeNumber} بند زيادة}'
  String addedItems({required num count}) =>
      (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
        count,
        one: 'وبند زيادة',
        two: 'وبندين زيادة',
        few: 'و${_root.$meta.types['wholeNumber']!.format(count)} بنود زيادة',
        other: 'و${_root.$meta.types['wholeNumber']!.format(count)} بند زيادة',
      );

  /// ar-EG: '${rule: String} هو اللي ماشي دلوقتي. لو حفظت قانون شخصي، هيبقى هو اللي ماشي.'
  String ownRuleTakesOver({required String rule}) =>
      '${rule} هو اللي ماشي دلوقتي. لو حفظت قانون شخصي، هيبقى هو اللي ماشي.';

  /// ar-EG: '(one) {بند واحد} (two) {بندين} (few) {${count: wholeNumber} بنود} (other) {${count: wholeNumber} بند}'
  String items({required num count}) =>
      (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
        count,
        one: 'بند واحد',
        two: 'بندين',
        few: '${_root.$meta.types['wholeNumber']!.format(count)} بنود',
        other: '${_root.$meta.types['wholeNumber']!.format(count)} بند',
      );

  /// ar-EG: '(one) {سؤال واحد} (two) {سؤالين} (few) {${count: wholeNumber} أسئلة} (other) {${count: wholeNumber} سؤال}'
  String questions({required num count}) =>
      (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
        count,
        one: 'سؤال واحد',
        two: 'سؤالين',
        few: '${_root.$meta.types['wholeNumber']!.format(count)} أسئلة',
        other: '${_root.$meta.types['wholeNumber']!.format(count)} سؤال',
      );
}

// Path: notebookRules.item
class Translations$notebookRules$item$ar_EG {
  Translations$notebookRules$item$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: '(one) {إصحاح في اليوم} (two) {إصحاحين في اليوم} (few) {${count: wholeNumber} إصحاحات في اليوم} (other) {${count: wholeNumber} إصحاح في اليوم}'
  String chaptersPerDay({
    required num count,
  }) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
    count,
    one: 'إصحاح في اليوم',
    two: 'إصحاحين في اليوم',
    few: '${_root.$meta.types['wholeNumber']!.format(count)} إصحاحات في اليوم',
    other: '${_root.$meta.types['wholeNumber']!.format(count)} إصحاح في اليوم',
  );

  /// ar-EG: 'من إصحاح ${from: wholeNumber} لحد ${to: wholeNumber}'
  String chapterRange({required num from, required num to}) =>
      'من إصحاح ${_root.$meta.types['wholeNumber']!.format(from)} لحد ${_root.$meta.types['wholeNumber']!.format(to)}';

  /// ar-EG: 'بند حر'
  String get free => 'بند حر';

  /// ar-EG: 'علامة'
  String get check => 'علامة';

  /// ar-EG: '${chapters: String}، ${perDay: String}'
  String detail({required String chapters, required String perDay}) =>
      '${chapters}، ${perDay}';

  /// ar-EG: '${from: wholeNumber} لحد ${to: wholeNumber}'
  String dayChapters({required num from, required num to}) =>
      '${_root.$meta.types['wholeNumber']!.format(from)} لحد ${_root.$meta.types['wholeNumber']!.format(to)}';

  /// ar-EG: '${chapters: String}، إصحاحات في اليوم'
  String differingChaptersPerDay({required String chapters}) =>
      '${chapters}، إصحاحات في اليوم';

  /// ar-EG: '${least: wholeNumber} لـ ${most: wholeNumber}'
  String targetRange({required num least, required num most}) =>
      '${_root.$meta.types['wholeNumber']!.format(least)} لـ ${_root.$meta.types['wholeNumber']!.format(most)}';

  /// ar-EG: 'اكتب رقم من ${least: wholeNumber} لـ ${most: wholeNumber}'
  String targetOutOfRange({required num least, required num most}) =>
      'اكتب رقم من ${_root.$meta.types['wholeNumber']!.format(least)} لـ ${_root.$meta.types['wholeNumber']!.format(most)}';

  /// ar-EG: 'بيتغير من هناك'
  String get changedThere => 'بيتغير من هناك';

  /// ar-EG: 'في القانون'
  String get inRule => 'في القانون';

  /// ar-EG: 'مش في القانون'
  String get notInRule => 'مش في القانون';

  /// ar-EG: 'مقفول هنا'
  String get lockedHere => 'مقفول هنا';

  /// ar-EG: 'شيل البند'
  String get remove => 'شيل البند';

  /// ar-EG: 'اتشال'
  String get removed => 'اتشال';

  /// ar-EG: 'هيتشال لما تحفظ'
  String get removedOnSave => 'هيتشال لما تحفظ';

  /// ar-EG: 'مختلف حسب اليوم: لو غيّرت الرقم هنا، يبقى لكل الأيام'
  String get targetDiffers =>
      'مختلف حسب اليوم: لو غيّرت الرقم هنا، يبقى لكل الأيام';
}

// Path: notebookRules.targetStepper
class Translations$notebookRules$targetStepper$ar_EG {
  Translations$notebookRules$targetStepper$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الهدف اليومي'
  String get dailyTarget => 'الهدف اليومي';

  /// ar-EG: 'إصحاحات في اليوم'
  String get chaptersPerDay => 'إصحاحات في اليوم';

  /// ar-EG: 'تقليل الهدف'
  String get decrease => 'تقليل الهدف';

  /// ar-EG: 'زيادة الهدف'
  String get increase => 'زيادة الهدف';
}

// Path: notebookRules.ownRule
class Translations$notebookRules$ownRule$ar_EG {
  Translations$notebookRules$ownRule$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'قانوني الروحي'
  String get title => 'قانوني الروحي';

  /// ar-EG: 'تعذر تحميل القانون الروحي'
  String get loadFailed => 'تعذر تحميل القانون الروحي';
}

// Path: notebookRules.memberRule
class Translations$notebookRules$memberRule$ar_EG {
  Translations$notebookRules$memberRule$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'قانون ${name: String}'
  String title({required String name}) => 'قانون ${name}';

  /// ar-EG: 'تعديل المستوى'
  String get editLevel => 'تعديل المستوى';

  /// ar-EG: 'تعذر تحميل القانون'
  String get loadFailed => 'تعذر تحميل القانون';

  /// ar-EG: 'تم حفظ القانون الروحي'
  String get saved => 'تم حفظ القانون الروحي';

  /// ar-EG: 'تم تحديث المستوى ويبدأ من ${date: String}'
  String levelSaved({required String date}) =>
      'تم تحديث المستوى ويبدأ من ${date}';

  /// ar-EG: 'ليست لديك صلاحية تعديل القانون والمستوى'
  String get forbidden => 'ليست لديك صلاحية تعديل القانون والمستوى';

  /// ar-EG: 'من قوانين جماعية'
  String get groupItemsTitle => 'من قوانين جماعية';

  /// ar-EG: 'بتتغير من قانون الفصل أو الخدمة، مش من هنا.'
  String get groupItemsNote => 'بتتغير من قانون الفصل أو الخدمة، مش من هنا.';

  /// ar-EG: 'التعديل يبدأ من'
  String get changeStartsFrom => 'التعديل يبدأ من';

  /// ar-EG: 'التعديل ده على القانون اللي بيبدأ من ${date: String}'
  String changesComingRule({required String date}) =>
      'التعديل ده على القانون اللي بيبدأ من ${date}';
}

// Path: notebookRules.header
class Translations$notebookRules$header$ar_EG {
  Translations$notebookRules$header$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'قانون جديد يبدأ من ${date: String}'
  String upcomingFrom({required String date}) => 'قانون جديد يبدأ من ${date}';

  /// ar-EG: 'قانونك من ${setter: String}'
  String yoursFrom({required String setter}) => 'قانونك من ${setter}';

  /// ar-EG: 'مفيش بنود هنا.'
  String get empty => 'مفيش بنود هنا.';
}

// Path: notebookRules.editor
class Translations$notebookRules$editor$ar_EG {
  Translations$notebookRules$editor$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'حفظ القانون الروحي'
  String get save => 'حفظ القانون الروحي';
}

// Path: notebookRules.levelDialog
class Translations$notebookRules$levelDialog$ar_EG {
  Translations$notebookRules$levelDialog$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تعديل المستوى'
  String get title => 'تعديل المستوى';

  /// ar-EG: 'المستوى'
  String get level => 'المستوى';

  /// ar-EG: 'الجزء'
  String get part => 'الجزء';

  /// ar-EG: 'الجزء ${part: wholeNumber}'
  String partOption({required num part}) =>
      'الجزء ${_root.$meta.types['wholeNumber']!.format(part)}';

  /// ar-EG: 'الجزء الجديد بيبدأ من بكرة، والأيام الكاملة بتبدأ من الأول.'
  String get startsTomorrow =>
      'الجزء الجديد بيبدأ من بكرة، والأيام الكاملة بتبدأ من الأول.';
}

// Path: notebookRules.addItem
class Translations$notebookRules$addItem$ar_EG {
  Translations$notebookRules$addItem$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'ضيف بند'
  String get title => 'ضيف بند';

  /// ar-EG: '(program) {بند من القانون} (custom) {بند حر} (reading) {قراية من الكتاب} (question) {سؤال تأمل} (verses) {آيات}'
  String choice({required AddRuleItemChoice choice}) {
    switch (choice) {
      case AddRuleItemChoice.program:
        return 'بند من القانون';
      case AddRuleItemChoice.custom:
        return 'بند حر';
      case AddRuleItemChoice.reading:
        return 'قراية من الكتاب';
      case AddRuleItemChoice.question:
        return 'سؤال تأمل';
      case AddRuleItemChoice.verses:
        return 'آيات';
    }
  }

  /// ar-EG: 'ضيف بند أو سؤال'
  String get itemOrQuestion => 'ضيف بند أو سؤال';
}

// Path: notebookRules.customItem
class Translations$notebookRules$customItem$ar_EG {
  Translations$notebookRules$customItem$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'اسم البند'
  String get title => 'اسم البند';

  /// ar-EG: 'اكتب اسم البند'
  String get titleMissing => 'اكتب اسم البند';

  /// ar-EG: 'علامة'
  String get check => 'علامة';

  /// ar-EG: 'عدد'
  String get count => 'عدد';

  /// ar-EG: 'الهدف اليومي'
  String get dailyTarget => 'الهدف اليومي';

  /// ar-EG: 'ضيف البند'
  String get submit => 'ضيف البند';
}

// Path: notebookRules.readingItem
class Translations$notebookRules$readingItem$ar_EG {
  Translations$notebookRules$readingItem$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'تعذر تحميل أسفار الكتاب'
  String get booksFailed => 'تعذر تحميل أسفار الكتاب';

  /// ar-EG: 'إصحاحات في اليوم'
  String get chaptersPerDay => 'إصحاحات في اليوم';

  /// ar-EG: 'أقل'
  String get less => 'أقل';

  /// ar-EG: 'أكتر'
  String get more => 'أكتر';

  /// ar-EG: 'ضيف القراية'
  String get submit => 'ضيف القراية';

  /// ar-EG: '(one) {إصحاح واحد} (two) {إصحاحين} (few) {${count: wholeNumber} إصحاحات} (other) {${count: wholeNumber} إصحاح}'
  String chaptersInBook({required num count}) =>
      (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
        count,
        one: 'إصحاح واحد',
        two: 'إصحاحين',
        few: '${_root.$meta.types['wholeNumber']!.format(count)} إصحاحات',
        other: '${_root.$meta.types['wholeNumber']!.format(count)} إصحاح',
      );

  /// ar-EG: '${book: String} فيه ${chapters: String}: اكتب من ${first: wholeNumber} لـ ${last: wholeNumber}'
  String outsideBook({
    required String book,
    required String chapters,
    required num first,
    required num last,
  }) =>
      '${book} فيه ${chapters}: اكتب من ${_root.$meta.types['wholeNumber']!.format(first)} لـ ${_root.$meta.types['wholeNumber']!.format(last)}';

  /// ar-EG: 'إصحاح البداية لازم يكون قبل النهاية'
  String get startAfterEnd => 'إصحاح البداية لازم يكون قبل النهاية';

  /// ar-EG: 'من إصحاح'
  String get fromChapter => 'من إصحاح';

  /// ar-EG: 'لحد إصحاح'
  String get toChapter => 'لحد إصحاح';
}

// Path: notebookRules.bookPicker
class Translations$notebookRules$bookPicker$ar_EG {
  Translations$notebookRules$bookPicker$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'دوّر على السفر'
  String get hint => 'دوّر على السفر';

  /// ar-EG: 'مفيش سفر بالاسم ده'
  String get noMatch => 'مفيش سفر بالاسم ده';

  /// ar-EG: 'عدد الإصحاحات: ${count: wholeNumber}'
  String chapterCount({required num count}) =>
      'عدد الإصحاحات: ${_root.$meta.types['wholeNumber']!.format(count)}';
}

// Path: notebookRules.groupRules
class Translations$notebookRules$groupRules$ar_EG {
  Translations$notebookRules$groupRules$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'قانون ${cohortName: String}'
  String title({required String cohortName}) => 'قانون ${cohortName}';

  /// ar-EG: 'القوانين'
  String get fallbackTitle => 'القوانين';

  /// ar-EG: 'الميزة دي لسه مش متاحة'
  String get featureOff => 'الميزة دي لسه مش متاحة';

  /// ar-EG: 'قانون جديد'
  String get add => 'قانون جديد';

  /// ar-EG: 'تعذر تحميل القوانين'
  String get loadFailed => 'تعذر تحميل القوانين';

  /// ar-EG: 'تم إنهاء القانون'
  String get ended => 'تم إنهاء القانون';

  /// ar-EG: 'مفيش قانون شغال أو جاي دلوقتي.'
  String get empty => 'مفيش قانون شغال أو جاي دلوقتي.';

  /// ar-EG: 'مفيش قوانين خلصت.'
  String get endedEmpty => 'مفيش قوانين خلصت.';

  /// ar-EG: '(active) {شغال دلوقتي} (upcoming) {جاي} (ended) {خلص}'
  String status({required GroupRuleStatus status}) {
    switch (status) {
      case GroupRuleStatus.active:
        return 'شغال دلوقتي';
      case GroupRuleStatus.upcoming:
        return 'جاي';
      case GroupRuleStatus.ended:
        return 'خلص';
    }
  }

  /// ar-EG: '(add) {بنود زيادة} (replace) {قانون كامل}'
  String mode({required GroupRuleMode mode}) {
    switch (mode) {
      case GroupRuleMode.add:
        return 'بنود زيادة';
      case GroupRuleMode.replace:
        return 'قانون كامل';
    }
  }

  late final Translations$notebookRules$groupRules$rulesOf$ar_EG rulesOf =
      Translations$notebookRules$groupRules$rulesOf$ar_EG._(_root);

  /// ar-EG: 'القانون'
  String get single => 'القانون';

  /// ar-EG: 'القانون خلص'
  String get over => 'القانون خلص';
}

// Path: notebookRules.groupRuleCard
class Translations$notebookRules$groupRuleCard$ar_EG {
  Translations$notebookRules$groupRuleCard$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'خيارات القانون'
  String get menu => 'خيارات القانون';

  /// ar-EG: 'إنهاء'
  String get end => 'إنهاء';

  /// ar-EG: 'اللي حطّه ${name: String}'
  String setBy({required String name}) => 'اللي حطّه ${name}';

  /// ar-EG: 'من ${start: String}'
  String starts({required String start}) => 'من ${start}';

  /// ar-EG: 'من ${date: String}: ${change: String}'
  String next({required String date, required String change}) =>
      'من ${date}: ${change}';

  /// ar-EG: 'بنود جديدة'
  String get newItems => 'بنود جديدة';

  /// ar-EG: 'من الخدمة'
  String get fromService => 'من الخدمة';

  /// ar-EG: 'لحد ${end: String}'
  String until({required String end}) => 'لحد ${end}';
}

// Path: notebookRules.endDialog
class Translations$notebookRules$endDialog$ar_EG {
  Translations$notebookRules$endDialog$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'إنهاء القانون'
  String get title => 'إنهاء القانون';

  /// ar-EG: 'النهارده آخر يوم'
  String get today => 'النهارده آخر يوم';

  /// ar-EG: 'اختار آخر يوم'
  String get otherDay => 'اختار آخر يوم';

  /// ar-EG: 'تنهي ${rule: String}؟'
  String confirmTitle({required String rule}) => 'تنهي ${rule}؟';

  /// ar-EG: 'اليوم اتغيّر، راجع وأكّد تاني.'
  String get dayChanged => 'اليوم اتغيّر، راجع وأكّد تاني.';

  /// ar-EG: 'أنهيه'
  String get confirm => 'أنهيه';

  /// ar-EG: 'الأيام اللي فاتت بتفضل زي ما هي.'
  String get pastStays => 'الأيام اللي فاتت بتفضل زي ما هي.';

  /// ar-EG: 'الأيام اللي فاتت والإجابات بتفضل زي ما هي.'
  String get pastAndAnswersStay => 'الأيام اللي فاتت والإجابات بتفضل زي ما هي.';

  /// ar-EG: 'القانون لسه ما وصلش لحد، وهيشتغل يوم ${day: String} بس.'
  String runsOneDay({required String day}) =>
      'القانون لسه ما وصلش لحد، وهيشتغل يوم ${day} بس.';

  /// ar-EG: 'القانون لسه ما وصلش لحد. هيبدأ يوم ${start: String}، وآخر يوم ليه ${end: String}.'
  String runsUntil({required String start, required String end}) =>
      'القانون لسه ما وصلش لحد. هيبدأ يوم ${start}، وآخر يوم ليه ${end}.';

  /// ar-EG: 'القانون هيخلص النهارده بالليل، ومش هيوصل لحد من بكرة. ${past: String}'
  String endsToday({required String past}) =>
      'القانون هيخلص النهارده بالليل، ومش هيوصل لحد من بكرة. ${past}';

  /// ar-EG: 'القانون هيخلص يوم ${day: String} بالليل، ومش هيوصل لحد من بعده. ${past: String}'
  String endsOn({required String day, required String past}) =>
      'القانون هيخلص يوم ${day} بالليل، ومش هيوصل لحد من بعده. ${past}';
}

// Path: notebookRules.groupRuleEditor
class Translations$notebookRules$groupRuleEditor$ar_EG {
  Translations$notebookRules$groupRuleEditor$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'قانون جديد'
  String get createTitle => 'قانون جديد';

  /// ar-EG: 'تعديل القانون'
  String get editTitle => 'تعديل القانون';

  /// ar-EG: 'ده هيبقى قانونهم كله.'
  String get becomesFullRule => 'ده هيبقى قانونهم كله.';

  /// ar-EG: 'لمين؟'
  String get audienceTitle => 'لمين؟';

  /// ar-EG: '(members) {المخدومين} (servants) {الخدام}'
  String audience({required GroupAudience audience}) {
    switch (audience) {
      case GroupAudience.members:
        return 'المخدومين';
      case GroupAudience.servants:
        return 'الخدام';
    }
  }

  /// ar-EG: 'لسه مفيش بنود. دوس «ضيف بند» وضيف أول بند.'
  String get noItems => 'لسه مفيش بنود. دوس «ضيف بند» وضيف أول بند.';

  /// ar-EG: 'حفظ القانون'
  String get save => 'حفظ القانون';

  /// ar-EG: 'النوع'
  String get kind => 'النوع';

  /// ar-EG: '(add) {زوّد بنود} (replace) {قانون كامل}'
  String modeChoice({required GroupRuleMode mode}) {
    switch (mode) {
      case GroupRuleMode.add:
        return 'زوّد بنود';
      case GroupRuleMode.replace:
        return 'قانون كامل';
    }
  }

  /// ar-EG: '(add) {بيتضاف على قانون كل واحد} (replace) {بياخد مكان قانون كل واحد}'
  String modeEffect({required GroupRuleMode mode}) {
    switch (mode) {
      case GroupRuleMode.add:
        return 'بيتضاف على قانون كل واحد';
      case GroupRuleMode.replace:
        return 'بياخد مكان قانون كل واحد';
    }
  }

  /// ar-EG: 'يبدأ من'
  String get startsFrom => 'يبدأ من';

  /// ar-EG: 'لحد'
  String get endsOn => 'لحد';

  /// ar-EG: 'مفتوح'
  String get endOpen => 'مفتوح';

  /// ar-EG: 'تاريخ'
  String get otherDay => 'تاريخ';

  /// ar-EG: '(noItems) {ضيف بند واحد على الأقل} (dayWithoutCoreItem) {كل يوم فيه بنود لازم يكون فيه بند واحد على الأقل من القانون الأساسي} (endsBeforeStart) {آخر يوم مينفعش يكون قبل أول يوم} (versesOutsideDates) {فيه آيات في يوم برة أيام القانون}'
  String problem({required GroupRuleDraftProblem problem}) {
    switch (problem) {
      case GroupRuleDraftProblem.noItems:
        return 'ضيف بند واحد على الأقل';
      case GroupRuleDraftProblem.dayWithoutCoreItem:
        return 'كل يوم فيه بنود لازم يكون فيه بند واحد على الأقل من القانون الأساسي';
      case GroupRuleDraftProblem.endsBeforeStart:
        return 'آخر يوم مينفعش يكون قبل أول يوم';
      case GroupRuleDraftProblem.versesOutsideDates:
        return 'فيه آيات في يوم برة أيام القانون';
    }
  }
}

// Path: notebookRules.sourceToItsWriter
class Translations$notebookRules$sourceToItsWriter$ar_EG {
  Translations$notebookRules$sourceToItsWriter$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'ضفته لنفسك'
  String get own => 'ضفته لنفسك';
}

// Path: notebookRules.sourceTag
class Translations$notebookRules$sourceTag$ar_EG {
  Translations$notebookRules$sourceTag$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'قانون المرحلة'
  String get program => 'قانون المرحلة';
}

// Path: notebookRules.people
class Translations$notebookRules$people$ar_EG {
  Translations$notebookRules$people$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: '(one) {${count: wholeNumber} مخدوم وخادم} (two) {${count: wholeNumber} مخدومين وخدام} (few) {${count: wholeNumber} مخدومين وخدام} (other) {${count: wholeNumber} مخدوم وخادم}'
  String everyone({required num count}) =>
      (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
        count,
        one: '${_root.$meta.types['wholeNumber']!.format(count)} مخدوم وخادم',
        two: '${_root.$meta.types['wholeNumber']!.format(count)} مخدومين وخدام',
        few: '${_root.$meta.types['wholeNumber']!.format(count)} مخدومين وخدام',
        other: '${_root.$meta.types['wholeNumber']!.format(count)} مخدوم وخادم',
      );

  /// ar-EG: '(one) {مخدوم واحد} (two) {مخدومين} (few) {${count: wholeNumber} مخدومين} (other) {${count: wholeNumber} مخدوم}'
  String members({required num count}) =>
      (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
        count,
        one: 'مخدوم واحد',
        two: 'مخدومين',
        few: '${_root.$meta.types['wholeNumber']!.format(count)} مخدومين',
        other: '${_root.$meta.types['wholeNumber']!.format(count)} مخدوم',
      );

  /// ar-EG: '(one) {خادم واحد} (two) {خادمين} (few) {${count: wholeNumber} خدام} (other) {${count: wholeNumber} خادم}'
  String servants({required num count}) =>
      (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
        count,
        one: 'خادم واحد',
        two: 'خادمين',
        few: '${_root.$meta.types['wholeNumber']!.format(count)} خدام',
        other: '${_root.$meta.types['wholeNumber']!.format(count)} خادم',
      );
}

// Path: notebookRules.reach
class Translations$notebookRules$reach$ar_EG {
  Translations$notebookRules$reach$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'هيوصل للمخدومين والخدام'
  String get allMembersAndServants => 'هيوصل للمخدومين والخدام';

  /// ar-EG: 'هيوصل لكل الخدام'
  String get allServants => 'هيوصل لكل الخدام';

  /// ar-EG: 'هيوصل للخدمة كلها'
  String get wholeService => 'هيوصل للخدمة كلها';

  /// ar-EG: 'هيوصل للفصل كله'
  String get wholeClass => 'هيوصل للفصل كله';

  /// ar-EG: '(one) {هيوصل لمخدوم واحد} (two) {هيوصل لمخدومين اتنين} (few) {هيوصل لـ ${count: wholeNumber} مخدومين} (other) {هيوصل لـ ${count: wholeNumber} مخدوم}'
  String members({
    required num count,
  }) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
    count,
    one: 'هيوصل لمخدوم واحد',
    two: 'هيوصل لمخدومين اتنين',
    few: 'هيوصل لـ ${_root.$meta.types['wholeNumber']!.format(count)} مخدومين',
    other: 'هيوصل لـ ${_root.$meta.types['wholeNumber']!.format(count)} مخدوم',
  );

  /// ar-EG: '(one) {هيوصل لخادم واحد} (two) {هيوصل لخادمين اتنين} (few) {هيوصل لـ ${count: wholeNumber} خدام} (other) {هيوصل لـ ${count: wholeNumber} خادم}'
  String servants({required num count}) =>
      (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
        count,
        one: 'هيوصل لخادم واحد',
        two: 'هيوصل لخادمين اتنين',
        few: 'هيوصل لـ ${_root.$meta.types['wholeNumber']!.format(count)} خدام',
        other:
            'هيوصل لـ ${_root.$meta.types['wholeNumber']!.format(count)} خادم',
      );

  /// ar-EG: '(one) {هيوصل لـ ${count: wholeNumber} مخدوم وخادم} (two) {هيوصل لـ ${count: wholeNumber} مخدومين وخدام} (few) {هيوصل لـ ${count: wholeNumber} مخدومين وخدام} (other) {هيوصل لـ ${count: wholeNumber} مخدوم وخادم}'
  String everyone({
    required num count,
  }) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
    count,
    one:
        'هيوصل لـ ${_root.$meta.types['wholeNumber']!.format(count)} مخدوم وخادم',
    two:
        'هيوصل لـ ${_root.$meta.types['wholeNumber']!.format(count)} مخدومين وخدام',
    few:
        'هيوصل لـ ${_root.$meta.types['wholeNumber']!.format(count)} مخدومين وخدام',
    other:
        'هيوصل لـ ${_root.$meta.types['wholeNumber']!.format(count)} مخدوم وخادم',
  );
}

// Path: notebookRules.levelCard
class Translations$notebookRules$levelCard$ar_EG {
  Translations$notebookRules$levelCard$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'جاري حفظ المستوى...'
  String get saving => 'جاري حفظ المستوى...';
}

// Path: notebookRules.ownItems
class Translations$notebookRules$ownItems$ar_EG {
  Translations$notebookRules$ownItems$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'بنودي أنا'
  String get title => 'بنودي أنا';

  /// ar-EG: 'أبونا والمسؤولين بيشوفوا البنود والأسئلة اللي ضفتها، بس إجاباتك ليك لوحدك'
  String get readersNote =>
      'أبونا والمسؤولين بيشوفوا البنود والأسئلة اللي ضفتها، بس إجاباتك ليك لوحدك';

  /// ar-EG: 'ضيف لنفسك بند أو قراية أو سؤال فوق قانونك.'
  String get invitationWithQuestions =>
      'ضيف لنفسك بند أو قراية أو سؤال فوق قانونك.';

  /// ar-EG: 'ضيف لنفسك بند أو قراية فوق قانونك.'
  String get invitation => 'ضيف لنفسك بند أو قراية فوق قانونك.';

  /// ar-EG: 'ما قدرناش نجيب بنودك.'
  String get sectionLoadFailed => 'ما قدرناش نجيب بنودك.';

  /// ar-EG: '+ ضيف'
  String get add => '+ ضيف';

  /// ar-EG: 'هو اللي ضافها لنفسه، ومش بتتغير من هنا.'
  String get addedByHimself => 'هو اللي ضافها لنفسه، ومش بتتغير من هنا.';

  /// ar-EG: 'يوم ${day: String} فيه أكتر من ${max: wholeNumber} بند، وده أقصى حاجة. شيل بند عشان تحفظ.'
  String dayOverfull({required String day, required num max}) =>
      'يوم ${day} فيه أكتر من ${_root.$meta.types['wholeNumber']!.format(max)} بند، وده أقصى حاجة. شيل بند عشان تحفظ.';

  /// ar-EG: 'ما ضفناهوش: يوم ${day: String} فيه ${max: wholeNumber} بند، وده أقصى حاجة.'
  String dayFull({required String day, required num max}) =>
      'ما ضفناهوش: يوم ${day} فيه ${_root.$meta.types['wholeNumber']!.format(max)} بند، وده أقصى حاجة.';

  /// ar-EG: 'ما ضفناهوش. جرّب تاني.'
  String get notAdded => 'ما ضفناهوش. جرّب تاني.';

  /// ar-EG: 'بنودك مش متاحة دلوقتي'
  String get unavailableTitle => 'بنودك مش متاحة دلوقتي';

  /// ar-EG: 'ارجع لقانونك وجرّب بعدين.'
  String get unavailableHint => 'ارجع لقانونك وجرّب بعدين.';

  /// ar-EG: 'تعذر تحميل بنودك'
  String get loadFailed => 'تعذر تحميل بنودك';

  /// ar-EG: 'اتحفظت بنودك'
  String get saved => 'اتحفظت بنودك';

  /// ar-EG: 'اتحفظت بنودك. اللي في قانونك ما حفظناهوش تاني في أيامه: ${item: String}'
  String savedWithoutOne({required String item}) =>
      'اتحفظت بنودك. اللي في قانونك ما حفظناهوش تاني في أيامه: ${item}';

  /// ar-EG: 'اتحفظت بنودك. اللي في قانونك ما حفظناهمش تاني في أيامهم: ${items: String}'
  String savedWithoutSome({required String items}) =>
      'اتحفظت بنودك. اللي في قانونك ما حفظناهمش تاني في أيامهم: ${items}';

  /// ar-EG: 'ما اتأكدناش إن بنودك اتحفظت. راجع تاريخ الموبايل ووقته وجرّب تاني.'
  String get saveUnconfirmed =>
      'ما اتأكدناش إن بنودك اتحفظت. راجع تاريخ الموبايل ووقته وجرّب تاني.';

  /// ar-EG: 'بنودك مش متاحة دلوقتي، فما حفظناش حاجة.'
  String get saveWithdrawn => 'بنودك مش متاحة دلوقتي، فما حفظناش حاجة.';

  /// ar-EG: 'ما قدرناش نراجع قانونك، فما حفظناش حاجة. ${reason: String}'
  String ruleNotChecked({required String reason}) =>
      'ما قدرناش نراجع قانونك، فما حفظناش حاجة. ${reason}';

  /// ar-EG: 'بنودك اتغيّرت من مكان تاني. حطينا تعديلاتك على الموجود دلوقتي، راجعها واحفظ تاني.'
  String get changedElsewhere =>
      'بنودك اتغيّرت من مكان تاني. حطينا تعديلاتك على الموجود دلوقتي، راجعها واحفظ تاني.';
}

// Path: notebookRules.ruleEditor
class Translations$notebookRules$ruleEditor$ar_EG {
  Translations$notebookRules$ruleEditor$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'دوسة تضيف أو تعدّل الأيام'
  String get tapHint => 'دوسة تضيف أو تعدّل الأيام';

  /// ar-EG: 'القانون بيتحفظ'
  String get savingTitle => 'القانون بيتحفظ';

  /// ar-EG: 'لو خرجت دلوقتي مش هتعرف اتحفظ ولا لأ.'
  String get savingExplanation => 'لو خرجت دلوقتي مش هتعرف اتحفظ ولا لأ.';

  /// ar-EG: 'تسيب التعديلات؟'
  String get leaveTitle => 'تسيب التعديلات؟';

  /// ar-EG: 'اللي غيّرته لسه ما اتحفظش.'
  String get leaveExplanation => 'اللي غيّرته لسه ما اتحفظش.';

  /// ar-EG: 'سيبها'
  String get discard => 'سيبها';

  /// ar-EG: 'كمّل تعديل'
  String get keepEditing => 'كمّل تعديل';
}

// Path: notebookRules.saveFailed
class Translations$notebookRules$saveFailed$ar_EG {
  Translations$notebookRules$saveFailed$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'القانون ما اتحفظش. ممكن الأسئلة تكون مقفولة ${where: String}. شيل السؤال الجديد وتقدر تحفظ الباقي.'
  String questionsClosed({required String where}) =>
      'القانون ما اتحفظش. ممكن الأسئلة تكون مقفولة ${where}. شيل السؤال الجديد وتقدر تحفظ الباقي.';

  /// ar-EG: 'القانون ما اتحفظش. ممكن الآيات تكون مقفولة ${where: String}. شيل بند الآيات وتقدر تحفظ الباقي.'
  String versesClosed({required String where}) =>
      'القانون ما اتحفظش. ممكن الآيات تكون مقفولة ${where}. شيل بند الآيات وتقدر تحفظ الباقي.';

  /// ar-EG: 'في ${cohort: String}'
  String inCohort({required String cohort}) => 'في ${cohort}';

  /// ar-EG: 'عندك'
  String get withYou => 'عندك';

  /// ar-EG: 'عند المخدوم ده'
  String get withMember => 'عند المخدوم ده';
}

// Path: notebookRules.groupRuleDraft
class Translations$notebookRules$groupRuleDraft$ar_EG {
  Translations$notebookRules$groupRuleDraft$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: '${kind: String}، ${audiences: String}'
  String kindAndAudiences({required String kind, required String audiences}) =>
      '${kind}، ${audiences}';

  /// ar-EG: 'من ${start: String}'
  String startsOn({required String start}) => 'من ${start}';

  /// ar-EG: '${start: String} لحد ${end: String}'
  String until({required String start, required String end}) =>
      '${start} لحد ${end}';

  /// ar-EG: '${start: String}، مفتوح'
  String openEnded({required String start}) => '${start}، مفتوح';
}

// Path: notebookVerses.sheet
class Translations$notebookVerses$sheet$ar_EG {
  Translations$notebookVerses$sheet$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'ضيف الآيات'
  String get add => 'ضيف الآيات';

  /// ar-EG: 'رسالة (لو حابب)'
  String get message => 'رسالة (لو حابب)';

  /// ar-EG: 'الرسالة أطول من ${max: wholeNumber} حرف'
  String messageTooLong({required num max}) =>
      'الرسالة أطول من ${_root.$meta.types['wholeNumber']!.format(max)} حرف';

  /// ar-EG: 'في الرسالة رمز مش هينفع يتحفظ، امسحه'
  String get messageUnreadable => 'في الرسالة رمز مش هينفع يتحفظ، امسحه';

  /// ar-EG: 'ساعة الإشعار'
  String get pushHour => 'ساعة الإشعار';

  /// ar-EG: 'من غير إشعار'
  String get noPush => 'من غير إشعار';

  /// ar-EG: 'هيظهر لك كده'
  String get previewOwn => 'هيظهر لك كده';

  /// ar-EG: 'هيظهر للمخدوم كده'
  String get previewMember => 'هيظهر للمخدوم كده';
}

// Path: notebookVerses.picker
class Translations$notebookVerses$picker$ar_EG {
  Translations$notebookVerses$picker$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الأصحاح'
  String get chapter => 'الأصحاح';

  /// ar-EG: 'الآية'
  String get verse => 'الآية';

  /// ar-EG: '${field: String} من ${first: wholeNumber} لـ ${last: wholeNumber}'
  String outsideRange({
    required String field,
    required num first,
    required num last,
  }) =>
      '${field} من ${_root.$meta.types['wholeNumber']!.format(first)} لـ ${_root.$meta.types['wholeNumber']!.format(last)}';
}

// Path: notebookVerses.split
class Translations$notebookVerses$split$ar_EG {
  Translations$notebookVerses$split$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الإصحاح'
  String get chapter => 'الإصحاح';

  /// ar-EG: 'كام آية في اليوم'
  String get perDay => 'كام آية في اليوم';

  /// ar-EG: '(one) {آية في اليوم} (two) {آيتين في اليوم} (few) {${count: wholeNumber} آيات في اليوم} (other) {${count: wholeNumber} آية في اليوم}'
  String pace({required num count}) =>
      (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
        count,
        one: 'آية في اليوم',
        two: 'آيتين في اليوم',
        few: '${_root.$meta.types['wholeNumber']!.format(count)} آيات في اليوم',
        other:
            '${_root.$meta.types['wholeNumber']!.format(count)} آية في اليوم',
      );

  /// ar-EG: '${pace: String}، لحد ${day: String}'
  String paceUntil({required String pace, required String day}) =>
      '${pace}، لحد ${day}';

  /// ar-EG: '${pace: String}، ${ruleEnd: String}'
  String paceRuleEndsFirst({required String pace, required String ruleEnd}) =>
      '${pace}، ${ruleEnd}';

  /// ar-EG: 'القانون هيخلص يوم ${day: String}، قبل ما الإصحاح يخلص'
  String ruleEndsFirst({required String day}) =>
      'القانون هيخلص يوم ${day}، قبل ما الإصحاح يخلص';

  /// ar-EG: 'هيخلص يوم ${day: String}'
  String endsOn({required String day}) => 'هيخلص يوم ${day}';

  /// ar-EG: '(one) {الإصحاح فيه آية واحدة} (two) {الإصحاح فيه آيتين} (few) {الإصحاح فيه ${count: wholeNumber} آيات} (other) {الإصحاح فيه ${count: wholeNumber} آية}'
  String versesInChapter({
    required num count,
  }) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
    count,
    one: 'الإصحاح فيه آية واحدة',
    two: 'الإصحاح فيه آيتين',
    few: 'الإصحاح فيه ${_root.$meta.types['wholeNumber']!.format(count)} آيات',
    other: 'الإصحاح فيه ${_root.$meta.types['wholeNumber']!.format(count)} آية',
  );

  /// ar-EG: 'مش هينفع تتقسم كده. غيّر الإصحاح أو عدد الآيات أو الأيام.'
  String get notPossible =>
      'مش هينفع تتقسم كده. غيّر الإصحاح أو عدد الآيات أو الأيام.';

  /// ar-EG: 'الآيات هتتعد من تاني من يوم ${day: String} بالعدد والأيام دول.'
  String recounted({required String day}) =>
      'الآيات هتتعد من تاني من يوم ${day} بالعدد والأيام دول.';
}

// Path: notebookVerses.dated
class Translations$notebookVerses$dated$ar_EG {
  Translations$notebookVerses$dated$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'ضيف يوم'
  String get addDay => 'ضيف يوم';

  /// ar-EG: 'عدّل اليوم'
  String get editDay => 'عدّل اليوم';

  /// ar-EG: 'شيل اليوم'
  String get removeDay => 'شيل اليوم';

  /// ar-EG: 'ضيف اليوم'
  String get submitDay => 'ضيف اليوم';

  /// ar-EG: 'اختار التاريخ'
  String get pickDate => 'اختار التاريخ';

  /// ar-EG: 'من آية'
  String get fromVerse => 'من آية';

  /// ar-EG: 'لحد آية'
  String get toVerse => 'لحد آية';

  /// ar-EG: 'القانون خلص، مفيش تاريخ ينفع تضيفه'
  String get ruleIsOver => 'القانون خلص، مفيش تاريخ ينفع تضيفه';

  /// ar-EG: 'أقصى حاجة ${max: wholeNumber} يوم'
  String atMost({required num max}) =>
      'أقصى حاجة ${_root.$meta.types['wholeNumber']!.format(max)} يوم';

  /// ar-EG: '(one) {يوم واحد} (two) {يومين} (few) {${count: wholeNumber} أيام} (other) {${count: wholeNumber} يوم}'
  String count({required num count}) =>
      (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(
        count,
        one: 'يوم واحد',
        two: 'يومين',
        few: '${_root.$meta.types['wholeNumber']!.format(count)} أيام',
        other: '${_root.$meta.types['wholeNumber']!.format(count)} يوم',
      );

  /// ar-EG: '${count: String}، مفيش أيام جاية'
  String noneToCome({required String count}) => '${count}، مفيش أيام جاية';

  /// ar-EG: '${count: String}، الجاي ${day: String}'
  String next({required String count, required String day}) =>
      '${count}، الجاي ${day}';
}

// Path: notebookVerses.datedError
class Translations$notebookVerses$datedError$ar_EG {
  Translations$notebookVerses$datedError$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'ضيف يوم واحد على الأقل'
  String get noDates => 'ضيف يوم واحد على الأقل';

  /// ar-EG: 'اختار من ${day: String} أو بعده'
  String beforeFirstDay({required String day}) => 'اختار من ${day} أو بعده';

  /// ar-EG: 'آخر يوم ينفع ${day: String}'
  String afterLastDay({required String day}) => 'آخر يوم ينفع ${day}';

  /// ar-EG: 'التاريخ ده متضاف قبل كده'
  String get dateTaken => 'التاريخ ده متضاف قبل كده';

  /// ar-EG: 'اختار السفر'
  String get noBook => 'اختار السفر';

  /// ar-EG: 'اكتب رقم الآية'
  String get noVerse => 'اكتب رقم الآية';

  /// ar-EG: 'آخر آية قبل أول آية'
  String get toBeforeFrom => 'آخر آية قبل أول آية';
}

// Path: notebookVerses.outsideDates
class Translations$notebookVerses$outsideDates$ar_EG {
  Translations$notebookVerses$outsideDates$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: '${item: String}: يوم ${day: String} ${bound: String}. غيّر تاريخه أو شيله، أو غيّر ${change: String}.'
  String message({
    required String item,
    required String day,
    required String bound,
    required String change,
  }) => '${item}: يوم ${day} ${bound}. غيّر تاريخه أو شيله، أو غيّر ${change}.';

  /// ar-EG: 'بعد آخر يوم في القانون'
  String get afterLastDay => 'بعد آخر يوم في القانون';

  /// ar-EG: 'قبل أول يوم في القانون'
  String get beforeFirstDay => 'قبل أول يوم في القانون';

  /// ar-EG: 'قبل اليوم اللي التعديل بيبدأ منه'
  String get beforeChangeStarts => 'قبل اليوم اللي التعديل بيبدأ منه';

  /// ar-EG: 'آخر يوم'
  String get lastDay => 'آخر يوم';

  /// ar-EG: 'أول يوم'
  String get firstDay => 'أول يوم';

  /// ar-EG: 'يوم البداية'
  String get startDay => 'يوم البداية';
}

// Path: notebookVerses.refused
class Translations$notebookVerses$refused$ar_EG {
  Translations$notebookVerses$refused$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'الآيات'
  String get unnamedItem => 'الآيات';

  /// ar-EG: '${item: String}، يوم ${day: String}'
  String onDay({required String item, required String day}) =>
      '${item}، يوم ${day}';

  /// ar-EG: '${item: String}: مفيش آية ${verse: wholeNumber} في الإصحاح ده. افتح البند وعدّلها.'
  String missingVerse({required String item, required num verse}) =>
      '${item}: مفيش آية ${_root.$meta.types['wholeNumber']!.format(verse)} في الإصحاح ده. افتح البند وعدّلها.';

  /// ar-EG: '${item: String}: الآية ${verse: wholeNumber} مكتوبة في سطر واحد مع الآية ${instead: wholeNumber}، اختار ${instead: wholeNumber}.'
  String joinedVerse({
    required String item,
    required num verse,
    required num instead,
  }) =>
      '${item}: الآية ${_root.$meta.types['wholeNumber']!.format(verse)} مكتوبة في سطر واحد مع الآية ${_root.$meta.types['wholeNumber']!.format(instead)}، اختار ${_root.$meta.types['wholeNumber']!.format(instead)}.';

  /// ar-EG: '${item: String}: اليوم ده قبل أول يوم في القانون (${start: String}). غيّر تاريخه أو شيله.'
  String dateBeforeRule({required String item, required String start}) =>
      '${item}: اليوم ده قبل أول يوم في القانون (${start}). غيّر تاريخه أو شيله.';

  /// ar-EG: '${item: String}: الآيات دي بتبدأ بعد أول يوم للتعديل (${start: String}). غيّر أول يوم، أو شيل البند وضيفه من جديد.'
  String startsAfterRule({required String item, required String start}) =>
      '${item}: الآيات دي بتبدأ بعد أول يوم للتعديل (${start}). غيّر أول يوم، أو شيل البند وضيفه من جديد.';

  /// ar-EG: '${item: String}: أقصى حاجة ${max: wholeNumber} يوم. شيل من الأيام.'
  String tooManyDates({required String item, required num max}) =>
      '${item}: أقصى حاجة ${_root.$meta.types['wholeNumber']!.format(max)} يوم. شيل من الأيام.';

  /// ar-EG: '${item: String}: ما اتحفظش. ممكن الآيات تكون مقفولة ${where: String}. شيل بند الآيات وتقدر تحفظ الباقي.'
  String notAllowed({required String item, required String where}) =>
      '${item}: ما اتحفظش. ممكن الآيات تكون مقفولة ${where}. شيل بند الآيات وتقدر تحفظ الباقي.';

  /// ar-EG: '${item: String}: الآيات دي ما اتقبلتش. افتح البند وراجعها، أو شيله واحفظ الباقي.'
  String other({required String item}) =>
      '${item}: الآيات دي ما اتقبلتش. افتح البند وراجعها، أو شيله واحفظ الباقي.';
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

// Path: people.disciplineFields
class Translations$people$disciplineFields$ar_EG {
  Translations$people$disciplineFields$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'التخصصات'
  String get title => 'التخصصات';

  /// ar-EG: 'الاسم'
  String get name => 'الاسم';

  /// ar-EG: 'المؤهل'
  String get qualification => 'المؤهل';

  /// ar-EG: 'الكلية'
  String get college => 'الكلية';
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

  /// ar-EG: 'التخصص'
  String get discipline => 'التخصص';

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

// Path: people.disciplineDetail
class Translations$people$disciplineDetail$ar_EG {
  Translations$people$disciplineDetail$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: '${qualification: String}، ${college: String}'
  String qualificationAndCollege({
    required String qualification,
    required String college,
  }) => '${qualification}، ${college}';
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

  /// ar-EG: 'الدور ${number: wholeNumber}'
  String storey({required num number}) =>
      'الدور ${_root.$meta.types['wholeNumber']!.format(number)}';

  /// ar-EG: 'شقة ${number: wholeNumber}'
  String apartment({required num number}) =>
      'شقة ${_root.$meta.types['wholeNumber']!.format(number)}';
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

  /// ar-EG: 'يمكنه تصدير حضور الخدمة'
  String get serviceAllowExportAttendance => 'يمكنه تصدير حضور الخدمة';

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

  /// ar-EG: 'يمكنه تصدير حضور المجموعة'
  String get groupAllowExportAttendance => 'يمكنه تصدير حضور المجموعة';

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

  /// ar-EG: 'مسؤولون'
  String get superAdmins => 'مسؤولون';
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

  /// ar-EG: 'تصدير الحضور'
  String get exportAttendance => 'تصدير الحضور';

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

  /// ar-EG: 'تصدير الحضور'
  String get exportAttendanceTitle => 'تصدير الحضور';

  /// ar-EG: 'السماح بتصدير حضور المخدومين والخدام في ال${objectLabel: String}'
  String exportAttendanceSubtitle({required String objectLabel}) =>
      'السماح بتصدير حضور المخدومين والخدام في ال${objectLabel}';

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

// Path: notebookAccount.followers.permission
class Translations$notebookAccount$followers$permission$ar_EG {
  Translations$notebookAccount$followers$permission$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'بيشوف نوتتك'
  String get view => 'بيشوف نوتتك';

  /// ar-EG: 'بيحدد قانونك'
  String get setRule => 'بيحدد قانونك';

  /// ar-EG: 'بيتابع الخدام'
  String get followServants => 'بيتابع الخدام';
}

// Path: notebookClass.people.empty
class Translations$notebookClass$people$empty$ar_EG {
  Translations$notebookClass$people$empty$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'مفيش قايمة مخدومين هنا'
  String get servants => 'مفيش قايمة مخدومين هنا';

  /// ar-EG: 'مفيش مخدومين في الفصل ده لسه'
  String get classCohort => 'مفيش مخدومين في الفصل ده لسه';

  /// ar-EG: 'مفيش مخدومين في الخدمة دي لسه'
  String get service => 'مفيش مخدومين في الخدمة دي لسه';

  /// ar-EG: 'مفيش مخدومين في المجموعة دي لسه'
  String get group => 'مفيش مخدومين في المجموعة دي لسه';
}

// Path: notebookClass.encouragement.idea
class Translations$notebookClass$encouragement$idea$ar_EG {
  Translations$notebookClass$encouragement$idea$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'وحشتنا يا بطل، مستنيينك تكمّل يومك النهارده'
  String get weMissYou => 'وحشتنا يا بطل، مستنيينك تكمّل يومك النهارده';

  /// ar-EG: 'ربنا يباركك ويقوّيك، شجعتنا بمواظبتك الجميلة'
  String get blessing => 'ربنا يباركك ويقوّيك، شجعتنا بمواظبتك الجميلة';

  /// ar-EG: 'صلواتك وحشتنا، ابدأ النهارده حتى لو بصلاة صغيرة'
  String get prayAgain => 'صلواتك وحشتنا، ابدأ النهارده حتى لو بصلاة صغيرة';
}

// Path: notebookRequests.studyYear.school
class Translations$notebookRequests$studyYear$school$ar_EG {
  Translations$notebookRequests$studyYear$school$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'أولى ابتدائي'
  String get firstPrimary => 'أولى ابتدائي';

  /// ar-EG: 'تانية ابتدائي'
  String get secondPrimary => 'تانية ابتدائي';

  /// ar-EG: 'تالتة ابتدائي'
  String get thirdPrimary => 'تالتة ابتدائي';

  /// ar-EG: 'رابعة ابتدائي'
  String get fourthPrimary => 'رابعة ابتدائي';

  /// ar-EG: 'خامسة ابتدائي'
  String get fifthPrimary => 'خامسة ابتدائي';

  /// ar-EG: 'سادسة ابتدائي'
  String get sixthPrimary => 'سادسة ابتدائي';

  /// ar-EG: 'أولى إعدادي'
  String get firstPreparatory => 'أولى إعدادي';

  /// ar-EG: 'تانية إعدادي'
  String get secondPreparatory => 'تانية إعدادي';

  /// ar-EG: 'تالتة إعدادي'
  String get thirdPreparatory => 'تالتة إعدادي';

  /// ar-EG: 'أولى ثانوي'
  String get firstSecondary => 'أولى ثانوي';

  /// ar-EG: 'تانية ثانوي'
  String get secondSecondary => 'تانية ثانوي';

  /// ar-EG: 'تالتة ثانوي'
  String get thirdSecondary => 'تالتة ثانوي';
}

// Path: notebookRules.groupRules.rulesOf
class Translations$notebookRules$groupRules$rulesOf$ar_EG {
  Translations$notebookRules$groupRules$rulesOf$ar_EG._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ar-EG: 'قانون الخدمة'
  String get service => 'قانون الخدمة';

  /// ar-EG: 'قانون الفصل'
  String get classCohort => 'قانون الفصل';

  /// ar-EG: 'قانون الخدام'
  String get servants => 'قانون الخدام';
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

  /// ar-EG: 'لا يمكن الجمع بين أمانة على جميع السنوات الدراسية وأمانة على سنة محددة في نفس الخدمة. احذف إحداهما من: ${services: String}'
  String mixedServiceScopes({required String services}) =>
      'لا يمكن الجمع بين أمانة على جميع السنوات الدراسية وأمانة على سنة محددة في نفس الخدمة. احذف إحداهما من: ${services}';

  /// ar-EG: '، '
  String get servicesSeparator => '، ';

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
