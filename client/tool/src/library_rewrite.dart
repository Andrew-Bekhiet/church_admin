import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:collection/collection.dart';
import 'package:path/path.dart' as p;

import 'barrel_tree.dart';
import 'directive_block.dart';
import 'reference_collector.dart';

typedef _Reference = ({String? prefix, String key, bool implicit});

typedef _Slot = ({
  ImportDirective origin,
  Set<String> used,
  Set<String> keys,
  Set<String> visible,
});

class LibraryRewrite {
  static const int _declaringLeafWeight = 1000000;
  static const int _externalLeafWeight = 100000;

  static List<NameFilter> _filtersOf(List<Combinator> combinators) => [
    for (final combinator in combinators)
      switch (combinator) {
        ShowCombinator(:final shownNames) => (
          show: true,
          names: {for (final name in shownNames) name.name},
        ),
        HideCombinator(:final hiddenNames) => (
          show: false,
          names: {for (final name in hiddenNames) name.name},
        ),
      },
  ];

  static bool _exportsAppLibrary(NamespaceDirective directive) =>
      directive is ExportDirective &&
      '${directive.libraryExport?.exportedLibrary?.uri}'.startsWith(
        BarrelTree.appPackage,
      );

  static String _nameOf(String key) => key.substring(key.indexOf('#') + 1);

  final ResolvedLibraryResult _library;
  final BarrelTree _tree;

  LibraryRewrite(this._library, this._tree);

  ({String source, int removed, int added})? rewrite() {
    final unit = _library.units.firstWhere((unit) => unit.isLibrary);
    final directives = unit.unit.directives
        .whereType<NamespaceDirective>()
        .toList();
    final barrelImports = [
      for (final import in directives.whereType<ImportDirective>())
        if (_tree.isBarrel(import.libraryImport?.importedLibrary)) import,
    ];
    final retired = {
      ...barrelImports,
      ...directives.where(_exportsAppLibrary),
    };
    if (retired.isEmpty) return null;

    final collector = ReferenceCollector('${_library.element.uri}');
    for (final resolved in _library.units) {
      resolved.unit.accept(collector);
    }
    final kept = [
      for (final directive in directives)
        if (!retired.contains(directive)) directive,
    ];
    final added = _importsReplacing(
      barrelImports,
      kept.whereType<ImportDirective>(),
      collector.references,
    );

    return (
      source: DirectiveBlock(unit.content, directives).rebuilt(kept, added),
      removed: retired.length,
      added: added.length,
    );
  }

  List<TreeEntry> _visibleEntries(ImportDirective directive) => [
    for (final entry in _tree.entriesOf(
      directive.libraryImport?.importedLibrary ??
          (throw StateError('Only a resolved barrel has visible entries')),
    ))
      if (BarrelTree.passes(entry.name, [
        ..._filtersOf(directive.combinators),
        ...entry.filters,
      ]))
        entry,
  ];

  Set<DirectiveLine> _importsReplacing(
    List<ImportDirective> barrels,
    Iterable<ImportDirective> kept,
    Set<_Reference> references,
  ) {
    final provided = _keysProvidedBy(kept);
    final visible = [for (final barrel in barrels) _visibleEntries(barrel)];
    final needed = _neededEntriesByBarrel(
      barrels,
      visible,
      provided,
      references,
    );
    final namedKeys = _namedKeysOf(references);
    final slots = _slotsFor(needed, barrels, visible);

    _mergeCoveredSlots(slots);

    return {
      for (final MapEntry(key: (prefix, leaf), value: slot) in slots.entries)
        if (_spell(leaf, slot.origin) case final uri)
          (
            uri: uri,
            isExport: false,
            text:
                "import '$uri'${prefix == null ? '' : ' as $prefix'}"
                '${_importCombinator(leaf, slot, namedKeys[prefix] ?? const {})};',
          ),
    };
  }

  Map<String?, Set<String>> _keysProvidedBy(Iterable<ImportDirective> kept) {
    final provided = <String?, Set<String>>{};
    for (final import in kept) {
      final library = import.libraryImport?.importedLibrary;
      if (library == null) continue;

      final filters = _filtersOf(import.combinators);
      (provided[import.prefix?.name] ??= {}).addAll([
        for (final MapEntry(key: name, value: key)
            in BarrelTree.namespaceWithoutAppExportsOf(
              library,
            ).entries)
          if (BarrelTree.passes(name, filters)) key,
      ]);
    }

    return provided;
  }

  Map<int, Map<String, List<TreeEntry>>> _neededEntriesByBarrel(
    List<ImportDirective> barrels,
    List<List<TreeEntry>> visible,
    Map<String?, Set<String>> provided,
    Set<_Reference> references,
  ) {
    final everywhere = {for (final keys in provided.values) ...keys};
    final byKey = [
      for (final entries in visible) entries.groupListsBy((entry) => entry.key),
    ];
    final needed = <int, Map<String, List<TreeEntry>>>{};
    for (final reference in references) {
      final available = reference.implicit
          ? everywhere
          : provided[reference.prefix] ?? const {};
      if (available.contains(reference.key)) continue;

      final chosen = _preferredBarrelIndexFor(reference, barrels, byKey);
      if (chosen == null) continue;

      (needed[chosen] ??= {})[reference.key] =
          byKey[chosen][reference.key] ??
          (throw StateError('A chosen barrel provides the reference'));
    }

    return needed;
  }

  int? _preferredBarrelIndexFor(
    _Reference reference,
    List<ImportDirective> barrels,
    List<Map<String, List<TreeEntry>>> byKey,
  ) {
    final candidates = [
      for (final (index, barrel) in barrels.indexed)
        if ((reference.implicit || barrel.prefix?.name == reference.prefix) &&
            byKey[index].containsKey(reference.key))
          index,
    ];

    return candidates.firstWhereOrNull(
          (index) => barrels[index].prefix == null,
        ) ??
        candidates.firstOrNull;
  }

  Map<String?, Map<String, Set<String>>> _namedKeysOf(
    Set<_Reference> references,
  ) {
    final namedKeys = <String?, Map<String, Set<String>>>{};
    for (final reference in references.where((ref) => !ref.implicit)) {
      ((namedKeys[reference.prefix] ??= {})[_nameOf(reference.key)] ??= {}).add(
        reference.key,
      );
    }

    return namedKeys;
  }

  Map<(String?, String), _Slot> _slotsFor(
    Map<int, Map<String, List<TreeEntry>>> needed,
    List<ImportDirective> barrels,
    List<List<TreeEntry>> visible,
  ) {
    final slots = <(String?, String), _Slot>{};
    for (final MapEntry(key: index, value: keys) in needed.entries) {
      final prefix = barrels[index].prefix?.name;
      final coverage = keys.values
          .expand((entries) => {for (final entry in entries) entry.leaf})
          .groupFoldBy<String, int>(
            (leaf) => leaf,
            (count, _) => (count ?? 0) + 1,
          );
      for (final MapEntry(:key, value: entries) in keys.entries) {
        final best = entries
            .sorted(
              (a, b) => _rankOf(
                b,
                key,
                coverage,
              ).compareTo(_rankOf(a, key, coverage)),
            )
            .first;
        final slot = slots[(prefix, best.leaf)] ??= (
          origin: barrels[index],
          used: {},
          keys: {},
          visible: {},
        );
        slot.used.add(best.name);
        slot.keys.add(key);
        slot.visible.addAll([
          for (final entry in visible[index])
            if (entry.leaf == best.leaf) entry.name,
        ]);
      }
    }

    return slots;
  }

  void _mergeCoveredSlots(Map<(String?, String), _Slot> slots) {
    for (final MapEntry(key: covered, value: slot) in slots.entries.toList()) {
      final cover = slots.entries.firstWhereOrNull(
        (other) =>
            other.key != covered &&
            other.key.$1 == covered.$1 &&
            _tree
                .namespaceOfLeaf(other.key.$2)
                .values
                .toSet()
                .containsAll(slot.keys),
      );
      if (cover == null) continue;

      slots.remove(covered);
      cover.value
        ..used.addAll(slot.used)
        ..keys.addAll(slot.keys)
        ..visible.addAll(slot.used);
    }
  }

  String _spell(String leaf, NamespaceDirective origin) {
    final libraryUri = _library.element.uri;
    final isRelative = !(origin.uri.stringValue ?? ':').contains(':');
    if (!isRelative ||
        libraryUri.scheme != 'package' ||
        !leaf.startsWith(BarrelTree.appPackage)) {
      return leaf;
    }

    return p.url.relative(
      Uri.parse(leaf).path,
      from: p.url.dirname(libraryUri.path),
    );
  }

  int _rankOf(TreeEntry entry, String key, Map<String, int> coverage) {
    final declares = key.startsWith('${entry.leaf}#') ? 1 : 0;
    final external = entry.leaf.startsWith(BarrelTree.appPackage) ? 0 : 1;

    return declares * _declaringLeafWeight +
        external * _externalLeafWeight +
        (coverage[entry.leaf] ?? 0);
  }

  String _importCombinator(
    String leaf,
    _Slot slot,
    Map<String, Set<String>> namedKeys,
  ) {
    final conflicts = [
      for (final MapEntry(key: name, value: key)
          in _tree.namespaceOfLeaf(leaf).entries)
        if (namedKeys[name] case final keys? when !keys.contains(key)) name,
    ];
    final hidden = {
      ..._tree.ownNamesOf(leaf).difference(slot.visible),
      ...conflicts,
    }.difference(slot.used);
    if (hidden.isEmpty) return '';
    if (hidden.length < slot.used.length || slot.used.contains('null')) {
      return ' hide ${hidden.sorted().join(', ')}';
    }

    return ' show ${slot.used.sorted().join(', ')}';
  }
}
