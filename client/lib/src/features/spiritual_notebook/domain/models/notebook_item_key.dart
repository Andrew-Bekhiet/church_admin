import 'package:collection/collection.dart';

/// The items of the program; a free item or a reading has a key of its own.
enum NotebookItemKey {
  prayerPrime('prayer_prime', 'صلاة باكر'),
  prayerTerce('prayer_terce', 'الساعة التالتة'),
  prayerSext('prayer_sext', 'الساعة السادسة'),
  prayerNone('prayer_none', 'الساعة التاسعة'),
  prayerVespers('prayer_vespers', 'صلاة الغروب'),
  prayerCompline('prayer_compline', 'صلاة النوم'),
  prayerMidnight('prayer_midnight', 'صلاة نصف الليل'),
  bible('bible', 'قراءة الكتاب المقدس'),
  jesusPrayer('jesus_prayer', 'صلاة يسوع'),
  metanoia('metanoia', 'الميطانيات'),
  fasting('fasting', 'الصوم');

  static NotebookItemKey? maybeFromWire(String? wireName) =>
      values.firstWhereOrNull((known) => known.wireName == wireName);

  final String wireName;
  final String label;

  /// The name on a water drop or a prayer button, where [label] is too long
  /// (`Notebook.dc.html`).
  String get shortLabel => switch (this) {
    prayerPrime => 'باكر',
    prayerCompline => 'النوم',
    bible => 'الكتاب',
    prayerVespers => 'الغروب',
    prayerMidnight => 'نصف الليل',
    prayerTerce ||
    prayerSext ||
    prayerNone ||
    jesusPrayer ||
    metanoia ||
    fasting => label,
  };

  const NotebookItemKey(this.wireName, this.label);
}
