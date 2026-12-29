import 'package:church_admin/src/features/attendance/application/attendance_grouping.dart';
import 'package:church_admin/src/features/attendance/application/attendance_name_alphabet.dart';
import 'package:church_admin/src/features/attendance/application/attendance_presence_filter.dart';
import 'package:church_admin/src/features/attendance/application/attendance_sorting.dart';
import 'package:church_admin/src/features/attendance/domain/models/meeting_roster_entry.dart';
import 'package:church_admin/src/features/contacts/utils/phone_number_format.dart';
import 'package:collection/collection.dart';

/// The entries of a roster that pass the filter and the search, in the order
/// the screen lists them.
class ArrangedRoster {
  static const _alphabet = AttendanceNameAlphabet();
  static const empty = ArrangedRoster._([], {});

  static AttendanceSorting _effectiveSort(
    AttendanceGrouping grouping,
    AttendanceSorting sort,
  ) => switch (grouping) {
    AttendanceGrouping.none => sort,
    AttendanceGrouping.studyYear => AttendanceSortingByStudyYear(then: sort),
  };

  static bool _matchesSearch(MeetingRosterEntry entry, String query) {
    if (query.isEmpty) return true;

    final personName = entry.person.name.toLowerCase().trim();
    final phoneFragment = PhoneNumberFormat.normalizeForSearch(query);

    return personName.contains(query) ||
        phoneFragment.isNotEmpty &&
            entry.phones.any((phone) => phone.contains(phoneFragment));
  }

  final List<MeetingRosterEntry> entries;
  final Map<String, int> _gutterIndex;

  List<String> get gutterLetters =>
      _alphabet.sortGutterLettersFirst(_gutterIndex.keys.toList());

  const ArrangedRoster._(this.entries, this._gutterIndex);

  factory ArrangedRoster.of(
    List<MeetingRosterEntry> eligibleEntries, {
    required AttendancePresenceFilter presenceFilter,
    required AttendanceGrouping grouping,
    required AttendanceSorting sort,
    required String searchQuery,
  }) {
    final entries = eligibleEntries
        .where(presenceFilter.matches)
        .where((entry) => _matchesSearch(entry, searchQuery))
        .sorted(_effectiveSort(grouping, sort).compare);

    return ArrangedRoster._(
      entries,
      _alphabet.buildGutterLettersIndex(
        entries,
        nameOf: (entry) => entry.person.name,
        navigable: (entry) =>
            !(presenceFilter == AttendancePresenceFilter.all &&
                sort is AttendanceSortingByTime) ||
            !entry.attended,
      ),
    );
  }

  int indexForLetter(String letter) => _gutterIndex[letter] ?? -1;
}
