import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/pending_actions_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Completer<void> answer;
  late int sent;

  setUp(() => sent = 0);

  Future<void> send() {
    sent++;

    return answer.future;
  }

  blocTest<PendingActionsCubit, Set<Object>>(
    'holds an action while it is on its way, and sends it once',
    build: PendingActionsCubit.new,
    act: (cubit) async {
      // In the test's zone, so that its error reaches the one who waits.
      answer = Completer();
      final first = cubit.run('book-1', send);
      await cubit.run('book-1', send);
      answer.complete();
      await first;
    },
    expect: () => [
      {'book-1'},
      <Object>{},
    ],
    verify: (_) => expect(sent, 1),
  );

  blocTest<PendingActionsCubit, Set<Object>>(
    'lets go of an action that throws',
    build: PendingActionsCubit.new,
    act: (cubit) async {
      // In the test's zone, so that its error reaches the one who waits.
      answer = Completer();
      final first = cubit.run('book-1', send);
      answer.completeError(StateError('down'));
      await expectLater(first, throwsStateError);
    },
    expect: () => [
      {'book-1'},
      <Object>{},
    ],
  );
}
