sealed class Label {
  const Label();
}

/// A label written in the annotation, or a field's name.
final class LiteralLabel extends Label {
  final String value;

  const LiteralLabel(this.value);
}

/// A label kept in the app's l10n files, under [path].
final class TextLabel extends Label {
  static const String _titleKey = 'title';

  static String _lowerFirst(String name) =>
      name[0].toLowerCase() + name.substring(1);

  static String _upperFirst(String name) =>
      name[0].toUpperCase() + name.substring(1);

  static String _namespaceOf(Uri library) {
    final folders = library.pathSegments;
    final features = folders.indexOf('features');
    if (features < 0) return 'core';

    return _lowerFirst(
      folders[features + 1].split('_').map(_upperFirst).join(),
    );
  }

  /// slang puts a `k` before a key that is a keyword, which a Dart member marks
  /// with a `$` behind it: `class$` reads the text `kClass`.
  static String _keyOf(String memberName) => memberName.endsWith(r'$')
      ? 'k${_upperFirst(memberName.substring(0, memberName.length - 1))}'
      : memberName;

  final String path;

  TextLabel.ofClass({required Uri library, required String className})
    : this.ofField(
        library: library,
        className: className,
        memberName: _titleKey,
      );

  TextLabel.ofField({
    required Uri library,
    required String className,
    required String memberName,
  }) : path = [
         _namespaceOf(library),
         '${_lowerFirst(className)}Fields',
         _keyOf(memberName),
       ].join('.');
}
