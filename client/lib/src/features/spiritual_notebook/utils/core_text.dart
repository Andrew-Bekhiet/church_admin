/// The Core's own reading of a written text, so what is counted and compared
/// here is what it keeps.
extension CoreText on String {
  static final RegExp _unstorable = RegExp(
    r'\p{Cs}|(?![\n\t])\p{Cc}',
    unicode: true,
  );

  String get asCoreKeeps => replaceAll(RegExp(r'\r\n?'), '\n').trim();

  /// The Core counts code points: an emoji is one.
  int get coreLength => asCoreKeeps.runes.length;

  bool fitsCoreLength(int max) => coreLength > 0 && coreLength <= max;

  bool get isPlainText => !_unstorable.hasMatch(asCoreKeeps);
}
