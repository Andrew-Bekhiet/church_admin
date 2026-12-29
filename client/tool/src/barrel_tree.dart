import 'package:analyzer/dart/element/element.dart';

import 'reference_collector.dart';

typedef NameFilter = ({bool show, Set<String> names});

typedef TreeEntry = ({
  String leaf,
  String name,
  String key,
  List<NameFilter> filters,
});

class BarrelTree {
  static const appPackage = 'package:church_admin/';

  static List<NameFilter> filtersOf(List<NamespaceCombinator> combinators) => [
    for (final combinator in combinators)
      switch (combinator) {
        ShowElementCombinator(:final shownNames) => (
          show: true,
          names: shownNames.toSet(),
        ),
        HideElementCombinator(:final hiddenNames) => (
          show: false,
          names: hiddenNames.toSet(),
        ),
      },
  ];

  static bool passes(String name, Iterable<NameFilter> filters) =>
      filters.every((filter) => filter.names.contains(name) == filter.show);

  static Map<String, String> namespaceWithoutAppExportsOf(
    LibraryElement library,
  ) => {
    for (final MapEntry(key: name, value: element)
        in library.exportNamespace.definedNames2.entries)
      if (ReferenceCollector.keyOf(element) case final key?
          when key.startsWith('${library.uri}#') || !key.startsWith(appPackage))
        name.replaceAll('=', ''): key,
  };

  final Set<String> _barrels;
  final Map<String, List<TreeEntry>> _expanded = {};
  final Map<String, Set<String>> _ownNames = {};
  final Map<String, Map<String, String>> _namespaces = {};

  BarrelTree(this._barrels);

  bool isBarrel(LibraryElement? library) =>
      library != null && _barrels.contains('${library.uri}');

  Set<String> ownNamesOf(String leaf) => _ownNames[leaf] ?? const {};

  Map<String, String> namespaceOfLeaf(String leaf) =>
      _namespaces[leaf] ?? const {};

  List<TreeEntry> entriesOf(LibraryElement library) {
    final uri = '${library.uri}';
    if (_expanded[uri] case final cached?) return cached;
    _expanded[uri] = const [];
    final entries = [
      ..._leafEntries(uri, library, own: true),
      for (final export in library.fragments.expand(
        (fragment) => fragment.libraryExports,
      ))
        ..._exportedEntries(export),
    ];

    return _expanded[uri] = entries;
  }

  Iterable<TreeEntry> _exportedEntries(LibraryExport export) {
    final target = export.exportedLibrary;
    if (target == null) return const [];

    final filters = filtersOf(export.combinators);
    if (target.uri case Uri(
      scheme: 'package',
      pathSegments: ['church_admin', ...],
    )) {
      return [
        for (final entry in entriesOf(target))
          (
            leaf: entry.leaf,
            name: entry.name,
            key: entry.key,
            filters: [...filters, ...entry.filters],
          ),
      ];
    }
    final written = switch (export.uri) {
      DirectiveUriWithRelativeUriString(:final relativeUriString) =>
        relativeUriString,
      _ => '${target.uri}',
    };

    return [
      for (final entry in _leafEntries(written, target, own: false))
        (
          leaf: entry.leaf,
          name: entry.name,
          key: entry.key,
          filters: filters,
        ),
    ];
  }

  List<TreeEntry> _leafEntries(
    String leaf,
    LibraryElement library, {
    required bool own,
  }) {
    final namespace = _namespaces[leaf] ??= namespaceWithoutAppExportsOf(
      library,
    );
    final libraryUri = '${library.uri}';
    final entries = [
      for (final MapEntry(key: name, value: key) in namespace.entries)
        if (!own || key.startsWith('$libraryUri#'))
          (leaf: leaf, name: name, key: key, filters: const <NameFilter>[]),
    ];
    _ownNames[leaf] = {for (final entry in entries) entry.name};

    return entries;
  }
}
