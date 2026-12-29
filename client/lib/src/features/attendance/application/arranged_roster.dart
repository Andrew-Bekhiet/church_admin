import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';

/// The entries of a roster that pass the filter and the search, in the order
/// the screen lists them.
class ArrangedRoster {
  static const _alphabet = AttendanceNameAlphabet();
  static const empty = ArrangedRoster._([], {});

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
    required AttendanceSorting sort,
    required String searchQuery,
  }) {
    final entries = eligibleEntries
        .where(presenceFilter.matches)
        .where((entry) => _matchesSearch(entry, searchQuery))
        .sorted(sort.compare);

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
