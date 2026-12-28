/// The Core's own reading of a written text, so what is counted and compared
/// here is what it keeps.
extension CoreText on String {
  String get asCoreKeeps => replaceAll(RegExp(r'\r\n?'), '\n').trim();

  /// The Core counts code points: an emoji is one.
  bool fitsCoreLength(int max) {
    final length = asCoreKeeps.runes.length;

    return length > 0 && length <= max;
  }
}
