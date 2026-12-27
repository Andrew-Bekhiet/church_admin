import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin_lints_fixtures/src/features/alpha/application/alpha_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAlphaCubit extends Mock implements AlphaCubit {}

void main() {
  test('a plain test builds the cubit by hand', () async {
    // expect_lint: prefer_bloc_test
    final cubit = AlphaCubit();
    expect(cubit.state, isNull);
    await cubit.close();
  });

  test('a mock cubit is a collaborator, not the cubit under test', () {
    final cubit = _MockAlphaCubit();
    expect(cubit, isA<AlphaCubit>());
  });

  blocTest<AlphaCubit, Object?>(
    'blocTest owns the lifecycle',
    build: AlphaCubit.new,
    expect: () => const <Object?>[],
  );

  blocTest<AlphaCubit, Object?>(
    'a closure build is fine too',
    build: () => AlphaCubit(),
    expect: () => const <Object?>[],
  );
}
