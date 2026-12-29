import 'dart:convert';
import 'dart:io';

import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../../tool/src/locator_accessors.dart';
import '../../tool/src/widget_ref_edits.dart';

void main() {
  late Directory root;

  setUp(() {
    root = Directory(
      Directory.systemTemp
          .createTempSync('widget_ref')
          .resolveSymbolicLinksSync(),
    );
    _write(root, 'framework/lib/framework.dart', _framework);
    _write(root, 'app/lib/geocoder.dart', _geocoder);
    _write(
      root,
      'app/.dart_tool/package_config.json',
      jsonEncode({
        'configVersion': 2,
        'packages': [
          for (final (name, folder) in [
            ('church_admin', 'app'),
            ('framework', 'framework'),
          ])
            {
              'name': name,
              'rootUri': p.toUri(p.join(root.path, folder)).toString(),
              'packageUri': 'lib/',
              'languageVersion': '3.10',
            },
        ],
      }),
    );
  });

  tearDown(() => root.deleteSync(recursive: true));

  Future<({String source, List<String> leftForHand})> rewrite(
    String widgetMembers,
  ) async {
    final path = _write(root, 'app/lib/area_field.dart', '''
import 'package:church_admin/geocoder.dart';
import 'package:framework/framework.dart';

class AreaField extends StatelessWidget {
$widgetMembers
}
''');
    final collection = AnalysisContextCollection(
      includedPaths: [p.join(root.path, 'app')],
      sdkPath: p.join(
        Platform.environment['FLUTTER_ROOT']!,
        'bin/cache/dart-sdk',
      ),
    );
    final session = collection.contextFor(path).currentSession;
    final units = <ResolvedUnitResult>[];
    for (final file in ['geocoder.dart', 'area_field.dart']) {
      final result = await session.getResolvedUnit(
        p.join(root.path, 'app/lib', file),
      );
      units.add(result as ResolvedUnitResult);
    }
    final edits = WidgetRefEdits(
      units.last,
      LocatorAccessors(units, except: const {}),
    )..build();

    return (
      source: edits.source.applied().replaceAll(RegExp(r'\s+'), ' '),
      leftForHand: edits.leftForHand,
    );
  }

  test('a read in build stays in its place', () async {
    final result = await rewrite(
      'Widget build(BuildContext context) => Text(Geocoder.I.name);',
    );

    expect(
      result.source,
      contains(
        'extends ConsumerWidget { Widget build(BuildContext context, '
        'WidgetRef ref) => Text(ref.read(geocoderProvider).name);',
      ),
    );
  });

  for (final (route, call) in [
    ('dialog', 'showDialog(builder: (c) => Text(Geocoder.I.name))'),
    ('sheet', 'showModalBottomSheet(builder: (c) => Text(Geocoder.I.name))'),
    ('page', 'push(MaterialPageRoute(builder: (c) => Text(Geocoder.I.name)))'),
    ('overlay', 'insert(OverlayEntry(builder: (c) => Text(Geocoder.I.name)))'),
  ]) {
    test('a $route gets the service read before it opens', () async {
      final result = await rewrite(
        'Widget build(BuildContext context) => '
        'Button(onPressed: () => _open(context));\n'
        'void _open(BuildContext context) { $call; }',
      );

      expect(
        result.source,
        allOf(
          contains(
            '_open(BuildContext context, WidgetRef ref) { '
            'final geocoder = ref.read(geocoderProvider);',
          ),
          contains('(c) => Text(geocoder.name)'),
        ),
      );
    });
  }

  test('a service used after an await is read before it', () async {
    final result = await rewrite(
      'Widget build(BuildContext context) => Button(onPressed: _noop);\n'
      'void _noop() {}\n'
      'Future<void> _save() async { await wait(); Geocoder.I.name; }',
    );

    expect(
      result.source,
      contains(
        'async { final geocoder = ref.read(geocoderProvider); '
        'await wait(); geocoder.name;',
      ),
    );
  });

  test('a callback handed to a widget of ours gets the service', () async {
    final result = await rewrite(
      'Widget build(BuildContext context) => '
      'AreaPicker(onCreate: () => Geocoder.I.name);',
    );

    expect(
      result.source,
      contains(
        '{ final geocoder = ref.read(geocoderProvider); return '
        'AreaPicker(onCreate: () => geocoder.name); }',
      ),
    );
  });

  test('a read in a closure that a list holds is left with a reason', () async {
    final result = await rewrite(
      'Widget build(BuildContext context) {\n'
      'final actions = [() => Geocoder.I.name];\n'
      'return Text(actions.first());\n'
      '}',
    );

    expect(result.source, contains('[() => Geocoder.I.name]'));
    expect(
      result.leftForHand.single,
      endsWith('in a closure that a variable, a list or a record holds'),
    );
  });

  test(
    'a read in a method that a dialog calls is left with a reason',
    () async {
      final result = await rewrite(
        'Widget build(BuildContext context) => '
        'Button(onPressed: () => showDialog(builder: (c) => Text(_name())));\n'
        'String _name() => Geocoder.I.name;',
      );

      expect(result.source, contains('_name() => Geocoder.I.name'));
      expect(
        result.leftForHand.single,
        endsWith(
          'area_field.dart:6: in a method that may run when ref is gone',
        ),
      );
    },
  );
}

String _write(Directory root, String path, String content) {
  final file = File(p.join(root.path, path))
    ..createSync(recursive: true)
    ..writeAsStringSync(content);

  return file.path;
}

const _framework = '''
class BuildContext {}
class WidgetRef { T read<T>(Object provider) => provider as T; }
abstract class Widget {}
abstract class StatelessWidget extends Widget {}
abstract class ConsumerWidget extends Widget {}
class Text extends Widget { Text(String text); }
class Button extends Widget { Button({required void Function() onPressed}); }
class MaterialPageRoute { MaterialPageRoute({required Widget Function(BuildContext) builder}); }
class OverlayEntry { OverlayEntry({required Widget Function(BuildContext) builder}); }
Future<void> showDialog({required Widget Function(BuildContext) builder}) async {}
Future<void> showModalBottomSheet({required Widget Function(BuildContext) builder}) async {}
Future<void> push(MaterialPageRoute route) async {}
void insert(OverlayEntry entry) {}
Future<void> wait() async {}
''';

const _geocoder = '''
import 'package:framework/framework.dart';
final globalProviderContainer = WidgetRef();
final geocoderProvider = Object();
class Geocoder {
  static Geocoder get I => globalProviderContainer.read(geocoderProvider);
  String get name => 'nominatim';
}
class AreaPicker extends Widget { AreaPicker({required String Function() onCreate}); }
''';
