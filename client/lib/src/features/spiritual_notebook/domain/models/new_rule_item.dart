import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

/// What «+ بند» adds to a rule, a class's, a service's or a person's own,
/// before it has a key.
sealed class NewRuleItem extends Equatable {
  const NewRuleItem();

  /// The item as the rule holds it. A free item or a reading takes its key
  /// once, here: its prefix and [newKeyHex] (8 lowercase hex).
  RuleItem toRuleItem({required String Function() newKeyHex});

  /// The item as a rule that already lists [held] takes it: a free item or
  /// a reading whose key one of [held] has draws another, so it is never
  /// dropped.
  RuleItem toRuleItemAmong(
    Iterable<RuleItem> held, {
    required String Function() newKeyHex,
  }) {
    final heldKeys = {for (final item in held) item.key};
    RuleItem item = toRuleItem(newKeyHex: newKeyHex);
    while (heldKeys.contains(item.key)) {
      item = toRuleItem(newKeyHex: newKeyHex);
    }

    return item;
  }
}

/// «بند من القانون»: an item of the stage's program.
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

/// «بند حر»: a title the servant writes, done or counted up to a daily
/// target.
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

/// «قراية من الكتاب»: a book from one chapter to another, some chapters a
/// day.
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
