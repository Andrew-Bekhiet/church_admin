import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/core_write_runner.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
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
  Future<void> refused() async =>
      throw const CoreForbiddenException(message: '');
  late Completer<void> answer;

  setUp(() => answer = Completer<void>());

  group('CoreWriteRunner content', () {
    blocTest<_Writer, int>(
      'a retry of the same content keeps its op_id',
      build: _Writer.new,
      act: (writer) async {
        await writer.send('a', answer: lost());
        await writer.send('a');
      },
      verify: (writer) => expect(writer.opIds.toSet(), hasLength(1)),
    );

    blocTest<_Writer, int>(
      'going back to lost content after another was saved takes a new op_id',
      build: _Writer.new,
      act: (writer) async {
        await writer.send('a', answer: lost());
        await writer.send('b');
        await writer.send('a');
      },
      verify: (writer) => expect(writer.opIds.toSet(), hasLength(3)),
    );

    blocTest<_Writer, int>(
      'the answer to an earlier write leaves the later one its op_id',
      build: _Writer.new,
      act: (writer) async {
        final first = writer.send('a', answer: answer.future);
        await writer.send('b', answer: lost());
        answer.complete();
        await first;
        await writer.send('b');
      },
      verify: (writer) => expect(writer.opIds.last, writer.opIds[1]),
    );

    blocTest<_Writer, int>(
      'a refused write takes a new op_id when tried again',
      build: _Writer.new,
      act: (writer) async {
        await writer.send('a', answer: refused());
        await writer.send('a');
      },
      verify: (writer) => expect(writer.opIds.toSet(), hasLength(2)),
    );
  });
}
