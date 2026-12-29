import 'package:church_admin/src/features/bulk_actions/application/next_chat_countdown.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const delay = Duration(seconds: 3);
  const oneSecond = Duration(seconds: 1);

  late List<int> secondsLeftSeen;
  late int finishCount;

  NextChatCountdown countdown() => NextChatCountdown(
    delay: delay,
    onTick: secondsLeftSeen.add,
    onFinish: () => finishCount++,
  );

  setUp(() {
    secondsLeftSeen = [];
    finishCount = 0;
  });

  test('reports the whole delay at the start, then counts the seconds left '
      'down one at a time', () {
    fakeAsync((async) {
      countdown().start();

      async.elapse(delay - oneSecond);

      expect(secondsLeftSeen, [3, 2, 1]);
    });
  });

  test('finishes once when the delay has passed', () {
    fakeAsync((async) {
      countdown().start();

      async.elapse(delay * 2);

      expect(finishCount, 1);
    });
  });

  test('does not finish before the delay has passed', () {
    fakeAsync((async) {
      countdown().start();

      async.elapse(delay - oneSecond);

      expect(finishCount, 0);
    });
  });

  test('a cancelled countdown never finishes', () {
    fakeAsync((async) {
      countdown()
        ..start()
        ..cancel();

      async.elapse(delay);

      expect(finishCount, 0);
    });
  });

  test('starting again counts down from the whole delay', () {
    fakeAsync((async) {
      final unit = countdown()..start();
      async.elapse(oneSecond * 2);

      unit.start();
      async.elapse(delay - oneSecond);
      expect(finishCount, 0);

      async.elapse(oneSecond);
      expect(finishCount, 1);
    });
  });
}
