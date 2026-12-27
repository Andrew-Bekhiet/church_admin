import 'package:collection/collection.dart';

/// A medal the Core awards, found by its `key`: the name and how it is
/// earned, as the makhdoum app shows them (`kCoreMedals` in skin_kit's
/// `medal_catalog.dart`). The Core sends keys only.
enum CoreMedal {
  streak7(
    'streak_7',
    title: 'أسبوع ثبات',
    description: 'تكمّل نوتتك ٧ أيام ورا بعض.',
  ),
  streak30(
    'streak_30',
    title: '٣٠ يوم ثبات',
    description: 'تكمّل نوتتك ٣٠ يوم ورا بعض.',
  ),
  streak100(
    'streak_100',
    title: '١٠٠ يوم ثبات',
    description: 'تكمّل نوتتك ١٠٠ يوم ورا بعض.',
  ),
  streak365(
    'streak_365',
    title: 'سنة ثبات',
    description: 'تكمّل نوتتك ٣٦٥ يوم ورا بعض.',
  ),
  complete10(
    'complete_10',
    title: '١٠ أيام كاملة',
    description: 'تكمّل ١٠ أيام في نوتتك.',
  ),
  complete50(
    'complete_50',
    title: '٥٠ يوم كامل',
    description: 'تكمّل ٥٠ يوم في نوتتك.',
  ),
  complete200(
    'complete_200',
    title: '٢٠٠ يوم كامل',
    description: 'تكمّل ٢٠٠ يوم في نوتتك.',
  ),
  complete500(
    'complete_500',
    title: '٥٠٠ يوم كامل',
    description: 'تكمّل ٥٠٠ يوم في نوتتك.',
  ),
  treeSeedling('tree_seedling', title: 'شتلة', description: 'شجرتك تبقى شتلة.'),
  treeBig(
    'tree_big',
    title: 'شجرة كبيرة',
    description: 'شجرتك تبقى شجرة كبيرة.',
  ),
  fruit1('fruit_1', title: 'أول ثمرة', description: 'شجرتك تطرح أول ثمرها.'),
  fruit10(
    'fruit_10',
    title: 'شجرة معمّرة',
    description: 'شجرتك توصل لآخر مرحلة.',
  ),
  level2(
    'level_2',
    title: 'المستوى التاني',
    description: 'توصل للمستوى التاني.',
  ),
  level8(
    'level_8',
    title: 'الأجبية كاملة',
    description: 'توصل للمستوى التامن.',
  ),

  /// What a key this app does not know shows, never the key itself.
  unknown('', title: 'وسام', description: 'وسام من النوتة الروحية.');

  /// The medal of [key], or [unknown] for a key the Core added later.
  static CoreMedal of(String key) =>
      values.firstWhereOrNull((medal) => medal.key == key) ?? unknown;

  final String key;
  final String title;
  final String description;

  const CoreMedal(this.key, {required this.title, required this.description});
}
