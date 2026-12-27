import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:collection/collection.dart';

/// A medal the Core awards, found by its `key`: the name and how it is
/// earned, as the makhdoum app shows them (`kCoreMedals` in skin_kit's
/// `medal_catalog.dart`). The Core sends keys only.
enum CoreMedal {
  streak7('streak_7'),
  streak30('streak_30'),
  streak100('streak_100'),
  streak365('streak_365'),
  complete10('complete_10'),
  complete50('complete_50'),
  complete200('complete_200'),
  complete500('complete_500'),
  treeSeedling('tree_seedling'),
  treeBig('tree_big'),
  fruit1('fruit_1'),
  fruit10('fruit_10'),
  level2('level_2'),
  level8('level_8'),

  /// What a key this app does not know shows, never the key itself.
  unknown('');

  /// The medal of [key], or [unknown] for a key the Core added later.
  static CoreMedal of(String key) =>
      values.firstWhereOrNull((medal) => medal.key == key) ?? unknown;

  final String key;

  String get title => t.notebookMedals.name(medal: this);

  String get description => t.notebookMedals.description(medal: this);

  const CoreMedal(this.key);
}
