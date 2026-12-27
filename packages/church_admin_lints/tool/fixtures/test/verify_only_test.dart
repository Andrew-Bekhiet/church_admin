import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

abstract interface class Shelf {
  void add(String book);
}

abstract interface class Launcher {
  void open(Uri uri);
}

class _MockShelf extends Mock implements Shelf {}

class _MockLauncher extends Mock implements Launcher {}

void main() {
  // expect_lint: avoid_verify_only_tests(_MockShelf)
  test('a call on a mock of our own class proves nothing', () {
    final shelf = _MockShelf()..add('Psalms');

    verify(() => shelf.add('Psalms')).called(1);
  });

  test('the page that opened is what the user gets', () {
    final page = Uri.parse('https://example.com');
    final launcher = _MockLauncher()..open(page);

    verify(() => launcher.open(page));
  });

  test('an expectation beside the call is enough', () {
    final shelf = _MockShelf()..add('Psalms');

    verify(() => shelf.add('Psalms'));
    expect(shelf, isA<Shelf>());
  });
}
