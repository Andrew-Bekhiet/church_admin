import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uuid/uuid.dart';

class _Writer extends Cubit<int> with CoreWriteRunner<int> {
  final List<String> opIds = [];

  @override
  final Uuid uuid = const Uuid();

  _Writer() : super(0);

  /// [answer] stands for the Core's answer: none is a success.
  Future<void> send(Object content, {Future<void>? answer}) =>
      runCoreWrite<void>(
        action: #save,
        content: content,
        write: (opId) async {
          opIds.add(opId);
          await answer;
        },
        onSuccess: (_) => null,
        onFailure: (_) => null,
      );
}

void main() {
  Future<void> lost() async =>
      throw const CoreNetworkException(message: 'offline');

  group('CoreWriteRunner content', () {
    test('a retry of the same content keeps its op_id', () async {
      final writer = _Writer();

      await writer.send('a', answer: lost());
      await writer.send('a');

      expect(writer.opIds.toSet(), hasLength(1));
    });

    test('going back to lost content after another was saved takes a new '
        'op_id', () async {
      final writer = _Writer();

      await writer.send('a', answer: lost());
      await writer.send('b');
      await writer.send('a');

      expect(writer.opIds.toSet(), hasLength(3));
    });

    test(
      'the answer to an earlier write leaves the later one its op_id',
      () async {
        final writer = _Writer();
        final answer = Completer<void>();

        final first = writer.send('a', answer: answer.future);
        await writer.send('b', answer: lost());
        answer.complete();
        await first;
        await writer.send('b');

        expect(writer.opIds.last, writer.opIds[1]);
      },
    );

    test('a refused write takes a new op_id when tried again', () async {
      final writer = _Writer();
      Future<void> refused() async =>
          throw const CoreForbiddenException(message: '');

      await writer.send('a', answer: refused());
      await writer.send('a');

      expect(writer.opIds.toSet(), hasLength(2));
    });
  });
}
