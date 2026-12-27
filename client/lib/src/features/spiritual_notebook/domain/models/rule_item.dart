import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/notebook_item_catalog.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/reading_spec.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_section.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_verses.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_json.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:collection/collection.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

part 'rule_item.freezed.dart';
part 'rule_item.g.dart';

@freezed
@coreFromAndToJson
class RuleItem with _$RuleItem {
  /// What a free item's key starts with; the rest is 8 lowercase hex.
  static const String customKeyPrefix = 'c_';

  /// What a reading's key starts with; the rest is 8 lowercase hex.
  static const String readingKeyPrefix = 'r_';

  /// What a question's key starts with; the rest is 8 lowercase hex.
  static const String questionKeyPrefix = 'q_';

  static const String verseKeyPrefix = 'v_';

  static const String prayerKeyPrefix = 'prayer_';

  /// Keys below `q_00000100` are the Core's own questions.
  static const String standingQuestionPrefix = 'q_000000';

  static const String messageToMeQuestionKey = 'q_00000002';

  static const String _locale = 'ar_EG';

  static const int maxDailyTarget = 1000;

  @JsonKey(defaultValue: '')
  final String key;

  /// An absent type is a check; a type this version does not know counts,
  /// as the Core may add types. A written rule leaves it to the program.
  @JsonKey(
    defaultValue: CoreItemType.check,
    unknownEnumValue: CoreItemType.count,
    includeToJson: false,
  )
  final CoreItemType type;

  @JsonKey(defaultValue: 1)
  final int target;

  /// A written rule leaves it to the program.
  @JsonKey(defaultValue: false, includeToJson: false)
  final bool core;

  /// A free item's title, which the program does not name.
  @JsonKey(includeToJson: false)
  final String? title;

  @JsonKey(readValue: CoreJson.objectOrNull, includeToJson: false)
  final ReadingSpec? reading;

  @JsonKey(readValue: CoreJson.objectOrNull, includeToJson: false)
  final RuleQuestion? question;

  @JsonKey(readValue: CoreJson.objectOrNull, includeToJson: false)
  final RuleVerses? verses;

  /// Who put the item in the rule; none from a Core that does not say.
  @JsonKey(readValue: CoreJson.objectOrNull, includeToJson: false)
  final ItemSource? source;

  /// The target his own or the default rule gives it, when a class's or
  /// service's `add` rule raised it to [target]; none when not raised.
  @JsonKey(includeToJson: false)
  final int? ownTarget;

  /// The class's or service's rule that raised [target]; none when not
  /// raised.
  @JsonKey(readValue: CoreJson.objectOrNull, includeToJson: false)
  final ItemSource? raisedBy;

  /// Done or not done; any other type counts up to [target].
  bool get isCheck => type == CoreItemType.check;

  bool get isOwn => source?.kind == RuleSource.own;

  /// Whether a class's or service's rule puts it there.
  bool get isFromGroupRule => source?.kind == RuleSource.cohort;

  bool get isQuestion => key.startsWith(questionKeyPrefix);

  bool get isPrayer => key.startsWith(prayerKeyPrefix);

  RuleItemSection get section {
    if (isQuestion) return RuleItemSection.questions;
    if (!isCheck ||
        key.startsWith(readingKeyPrefix) ||
        key.startsWith(verseKeyPrefix)) {
      return RuleItemSection.numbers;
    }

    return isPrayer ? RuleItemSection.prayers : RuleItemSection.others;
  }

  bool get isStandingQuestion => key.startsWith(standingQuestionPrefix);

  /// The most of it the Core takes for a day.
  int get maxTarget =>
      reading == null ? maxDailyTarget : ReadingSpec.maxChaptersPerDay;

  /// What it is called: a free item's title, a reading's book, else the
  /// program's name for it.
  String get name => _nameOfItsOwn ?? NotebookItemCatalog.labelFor(key);

  /// The Core's title of verses in a rule says their pace, or no verses at all.
  String get nameInRule => verses?.name ?? name;

  /// [nameInRule] as short as a tile takes it.
  String get tileName =>
      verses?.name ?? _nameOfItsOwn ?? NotebookItemCatalog.tileLabelFor(key);

  IconData get icon => reading == null && verses == null
      ? NotebookItemCatalog.iconFor(key)
      : Symbols.menu_book;

  String? get _nameOfItsOwn => [
    title,
    reading?.bookName,
    reading?.book,
    verses?.name,
  ].nonNulls.firstWhereOrNull((name) => name.isNotEmpty);

  /// Its name, and a reading's chapters per day in brackets («أعمال الرسل
  /// (إصحاح في اليوم)»), so a list of items parted by commas reads it as one
  /// item. No «·»: next to «٣ إصحاحات» it reads as «٠».
  String get summary => switch (reading) {
    null => name,
    _ => '$name ($_chaptersPerDay)',
  };

  /// What its name leaves out: a reading's chapters and how many a day
  /// («من إصحاح ١ لحد ٢٨، إصحاح في اليوم»), or «بند حر» for a free item.
  String? get detailInWords => switch ((reading, title)) {
    (final reading?, _) => '${reading.chaptersInWords}، $_chaptersPerDay',
    _ when verses != null => null,
    (null, final String _) => 'بند حر',
    _ => null,
  };

  String get _chaptersPerDay => Intl.plural(
    target,
    one: 'إصحاح في اليوم',
    two: 'إصحاحين في اليوم',
    few: '${target.inArabicDigits} إصحاحات في اليوم',
    other: '${target.inArabicDigits} إصحاح في اليوم',
    locale: _locale,
  );

  /// The item as his own or the default rule holds it: at its own target,
  /// so a change to his rule never writes a class's raise into it.
  RuleItem get own => copyWith(
    target: ownTarget ?? target,
    ownTarget: null,
    raisedBy: null,
  );

  const RuleItem({
    required this.key,
    required this.type,
    required this.target,
    required this.core,
    this.title,
    this.reading,
    this.source,
    this.ownTarget,
    this.raisedBy,
    this.question,
    this.verses,
  });

  factory RuleItem.fromJson(Json json) => _$RuleItemFromJson(json);

  /// What a class's or service's rule did to its target («زوّده قانون فصل
  /// رابعة لـ ٩»); none when no rule raised it. [known] are the cohorts the
  /// app holds.
  String? raisedInWords({Iterable<CoreCohort> known = const []}) =>
      raisedBy?.raisedToInWords(target, known: known);

  /// The entry of a weekday the Core takes: a free item carries its title
  /// and type, a reading its range, as the Core keeps them only in the rule.
  Json toWriteJson() => {
    ..._$RuleItemToJson(this),
    if (title case final title? when key.startsWith(customKeyPrefix))
      'custom': {'title': title, 'type': type.wireName},
    if (reading case final reading? when key.startsWith(readingKeyPrefix))
      'reading': reading.toWriteJson(),
    if (question case final question? when key.startsWith(questionKeyPrefix))
      'question': question.toWriteJson(isStanding: isStandingQuestion),
    if (verses case final verses? when key.startsWith(verseKeyPrefix))
      'verses': verses.toWriteJson(),
  };

  /// The item with a reading that starts on [day] (`YYYY-MM-DD`) unless it
  /// already has a first day, so a new reading counts its chapters from the
  /// day the rule or its new version starts.
  RuleItem withReadingStart(String day) => switch (reading) {
    final reading? when reading.startDate == null => copyWith(
      reading: reading.copyWith(startDate: day),
    ),
    _ => this,
  };

  RuleItem asHeldBy(RuleItem held) => switch (held) {
    RuleItem(:final question?, :final title) => copyWith(
      question: question,
      title: title,
    ),
    RuleItem(:final verses?, :final title) => copyWith(
      verses: verses,
      title: title,
    ),
    _ => this,
  };

  /// This entry once [edited] is what its day holds: verses that write the
  /// same stay as they were read.
  RuleItem takingVersesOf(RuleItem edited) {
    final chosen = edited.verses;
    final isSame = chosen != null && (verses?.writesSameAs(chosen) ?? false);

    return copyWith(verses: isSame ? verses : chosen, title: edited.title);
  }

  RuleItem onWeekday(CoreWeekday weekday) =>
      copyWith(verses: verses?.onWeekday(weekday));

  RuleItem withSplitStart(String day) =>
      copyWith(verses: verses?.startingOn(day));

  /// The Core's title says what the verses were, so new ones drop it.
  RuleItem withVerses(RuleVerses chosen) =>
      verses?.writesSameAs(chosen) ?? false
      ? this
      : copyWith(verses: chosen, title: null);

  RuleItem withTargetWithinLimits(int target) =>
      copyWith(target: target.clamp(1, maxTarget));
}
