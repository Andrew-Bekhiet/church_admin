import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/reading_spec.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_verses.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/weekday_set.dart';
import 'package:equatable/equatable.dart';

sealed class NewRuleItem extends Equatable {
  /// The days it is added on.
  Set<CoreWeekday> get days => WeekdaySet.everyDay.days;

  const NewRuleItem();

  /// The item as the rule holds it. A free item or a reading takes its key
  /// once, here: its prefix and [newKeyHex] (8 lowercase hex).
  RuleItem toRuleItem({required String Function() newKeyHex});

  /// The item as a rule that already lists [held] takes it: one whose new
  /// key one of [held] has, or the Core keeps for its standing questions,
  /// draws another, so it is never dropped.
  RuleItem toRuleItemAmong(
    Iterable<RuleItem> held, {
    required String Function() newKeyHex,
  }) {
    final heldKeys = {for (final item in held) item.key};
    RuleItem item = toRuleItem(newKeyHex: newKeyHex);
    while (heldKeys.contains(item.key) || item.isStandingQuestion) {
      item = toRuleItem(newKeyHex: newKeyHex);
    }

    return item;
  }
}

class NewProgramItem extends NewRuleItem {
  final RuleItem item;

  @override
  List<Object?> get props => [item];

  const NewProgramItem(this.item);

  @override
  RuleItem toRuleItem({required String Function() newKeyHex}) => item;

  /// The program item itself: its key is the program's, held or not.
  @override
  RuleItem toRuleItemAmong(
    Iterable<RuleItem> held, {
    required String Function() newKeyHex,
  }) => item;
}

class NewCustomItem extends NewRuleItem {
  /// The longest title the Core takes.
  static const int maxTitleLength = 60;

  final String title;
  final CoreItemType type;

  /// The daily target of a count; a check's is always 1.
  final int target;

  @override
  List<Object?> get props => [title, type, target];

  const NewCustomItem({
    required this.title,
    required this.type,
    required this.target,
  });

  @override
  RuleItem toRuleItem({required String Function() newKeyHex}) => RuleItem(
    key: '${RuleItem.customKeyPrefix}${newKeyHex()}',
    type: type,
    target: switch (type) {
      CoreItemType.check => 1,
      CoreItemType.count => target,
    },
    core: false,
    title: title.trim(),
  );
}

class NewReadingItem extends NewRuleItem {
  final BibleBook book;
  final int fromChapter;
  final int toChapter;
  final int chaptersPerDay;

  @override
  List<Object?> get props => [book, fromChapter, toChapter, chaptersPerDay];

  const NewReadingItem({
    required this.book,
    required this.fromChapter,
    required this.toChapter,
    required this.chaptersPerDay,
  });

  @override
  RuleItem toRuleItem({required String Function() newKeyHex}) => RuleItem(
    key: '${RuleItem.readingKeyPrefix}${newKeyHex()}',
    type: CoreItemType.count,
    target: chaptersPerDay,
    core: false,
    reading: ReadingSpec(
      book: book.code,
      bookName: book.name,
      fromChapter: fromChapter,
      toChapter: toChapter,
    ),
  );
}

class NewQuestionItem extends NewRuleItem {
  final RuleQuestion question;

  @override
  final Set<CoreWeekday> days;

  @override
  List<Object?> get props => [question, days];

  const NewQuestionItem(this.question, {required this.days});

  @override
  RuleItem toRuleItem({required String Function() newKeyHex}) => RuleItem(
    key: '${RuleItem.questionKeyPrefix}${newKeyHex()}',
    type: CoreItemType.check,
    target: 1,
    core: false,
    title: question.text,
    question: question,
  );
}

class NewVersesItem extends NewRuleItem {
  final RuleVerses verses;

  /// Verses by day are on the weekdays of their dates whatever is chosen.
  final Set<CoreWeekday> chosenDays;

  @override
  Set<CoreWeekday> get days => verses.weekdaysAmong(chosenDays, held: const {});

  @override
  List<Object?> get props => [verses, chosenDays];

  const NewVersesItem(this.verses, {this.chosenDays = const {}});

  @override
  RuleItem toRuleItem({required String Function() newKeyHex}) => RuleItem(
    key: '${RuleItem.verseKeyPrefix}${newKeyHex()}',
    type: CoreItemType.check,
    target: 1,
    core: false,
    verses: verses,
  );
}
