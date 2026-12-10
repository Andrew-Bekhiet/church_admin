import 'package:collection/collection.dart';

/// A medal the Core awards, found by its `key`: the name and how it is
/// earned, as the makhdoum app shows them (`kCoreMedals` in skin_kit's
/// `medal_catalog.dart`). The Core sends keys only.
class CoreMedal {
  /// What a key this app does not know shows, never the key itself.
  static const unknown = CoreMedal(
    key: '',
    name: 'وسام',
    description: 'وسام من النوتة الروحية.',
  );

  static const all = [
    CoreMedal(
      key: 'streak_7',
      name: 'أسبوع ثبات',
      description: 'تكمّل نوتتك ٧ أيام ورا بعض.',
    ),
    CoreMedal(
      key: 'streak_30',
      name: '٣٠ يوم ثبات',
      description: 'تكمّل نوتتك ٣٠ يوم ورا بعض.',
    ),
    CoreMedal(
      key: 'streak_100',
      name: '١٠٠ يوم ثبات',
      description: 'تكمّل نوتتك ١٠٠ يوم ورا بعض.',
    ),
    CoreMedal(
      key: 'streak_365',
      name: 'سنة ثبات',
      description: 'تكمّل نوتتك ٣٦٥ يوم ورا بعض.',
    ),
    CoreMedal(
      key: 'complete_10',
      name: '١٠ أيام كاملة',
      description: 'تكمّل ١٠ أيام في نوتتك.',
    ),
    CoreMedal(
      key: 'complete_50',
      name: '٥٠ يوم كامل',
      description: 'تكمّل ٥٠ يوم في نوتتك.',
    ),
    CoreMedal(
      key: 'complete_200',
      name: '٢٠٠ يوم كامل',
      description: 'تكمّل ٢٠٠ يوم في نوتتك.',
    ),
    CoreMedal(
      key: 'complete_500',
      name: '٥٠٠ يوم كامل',
      description: 'تكمّل ٥٠٠ يوم في نوتتك.',
    ),
    CoreMedal(
      key: 'tree_seedling',
      name: 'شتلة',
      description: 'شجرتك تبقى شتلة.',
    ),
    CoreMedal(
      key: 'tree_big',
      name: 'شجرة كبيرة',
      description: 'شجرتك تبقى شجرة كبيرة.',
    ),
    CoreMedal(
      key: 'fruit_1',
      name: 'أول ثمرة',
      description: 'شجرتك تطرح أول ثمرها.',
    ),
    CoreMedal(
      key: 'fruit_10',
      name: 'شجرة معمّرة',
      description: 'شجرتك توصل لآخر مرحلة.',
    ),
    CoreMedal(
      key: 'level_2',
      name: 'المستوى التاني',
      description: 'توصل للمستوى التاني.',
    ),
    CoreMedal(
      key: 'level_8',
      name: 'الأجبية كاملة',
      description: 'توصل للمستوى التامن.',
    ),
  ];

  /// The medal of [key], or [unknown] for a key the Core added later.
  static CoreMedal of(String key) =>
      all.firstWhereOrNull((medal) => medal.key == key) ?? unknown;

  final String key;
  final String name;
  final String description;

  const CoreMedal({
    required this.key,
    required this.name,
    required this.description,
  });
}
