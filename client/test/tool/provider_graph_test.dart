import 'package:flutter_test/flutter_test.dart';

import '../../tool/src/provider_graph.dart';

void main() {
  ProviderGraph graphOf(String source) => ProviderGraph.ofSources([source]);

  test('no provider of the app reaches back to itself', () {
    final graph = ProviderGraph.ofDirectory('lib');

    expect(graph.providerCount, greaterThan(50));
    expect(graph.unreadable, isEmpty);
    expect(graph.refusedLoops, isEmpty);
  });

  test('a closure may not read a provider that depends on its own', () {
    final graph = graphOf('''
class Fields {
  static final provider = Provider((ref) => Fields(() => ref.read(database)));
}
final client = Provider((ref) => Client(ref.watch(Fields.provider)));
final database = Provider((ref) => Database(ref.watch(client)));
''');

    expect(graph.refusedLoops, [
      'Fields.provider -> database -> client -> Fields.provider',
    ]);
  });

  test('a closure may read one that only read its own while being built', () {
    final graph = graphOf('''
final session = Provider((ref) => Session(() => ref.read(marks)));
final marks = Provider((ref) => Marks(ref.read(session)));
''');

    expect(graph.refusedLoops, isEmpty);
  });

  test('two providers may not read each other while being built', () {
    final graph = graphOf('''
final session = Provider((ref) => Session(ref.read(marks)));
final marks = Provider((ref) => Marks(ref.read(session)));
''');

    expect(graph.refusedLoops, hasLength(2));
  });

  test('a service that keeps the ref counts for the provider that lent it', () {
    final graph = graphOf('''
final startUp = Provider(StartUp.new);
final screen = Provider((ref) => Screen(ref.watch(startUp)));
class StartUp {
  final Ref _ref;
  StartUp(this._ref);
  void run() => _ref.read(screen).open();
}
''');

    expect(graph.refusedLoops, contains('startUp -> screen -> startUp'));
  });

  test('a family counts as one provider, whatever its argument', () {
    final graph = graphOf('''
final store = Provider.family((ref, name) => Store(ref.read(wiper)));
final wiper = Provider((ref) => Wiper(ref.watch(store('notes').future)));
''');

    expect(graph.refusedLoops, contains('store -> wiper -> store'));
  });

  test('a use of something that is no known provider is reported', () {
    expect(
      graphOf('final a = Provider((ref) => ref.read(missing));').unreadable,
      ['a uses missing'],
    );
  });
}
