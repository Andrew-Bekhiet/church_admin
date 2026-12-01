import 'dart:async';

import 'package:flutter/foundation.dart';

class NextChatCountdown {
  static const Duration _tick = Duration(seconds: 1);

  final Duration delay;
  final ValueChanged<int> onTick;
  final VoidCallback onFinish;

  Timer? _timer;
  int _secondsLeft = 0;

  NextChatCountdown({
    required this.delay,
    required this.onTick,
    required this.onFinish,
  });

  void start() {
    cancel();
    _secondsLeft = delay.inSeconds;
    onTick(_secondsLeft);
    _timer = Timer.periodic(_tick, (_) => _countDownOrFinish());
  }

  void cancel() {
    _timer?.cancel();
    _timer = null;
  }

  void _countDownOrFinish() {
    _secondsLeft--;
    if (_secondsLeft > 0) {
      onTick(_secondsLeft);

      return;
    }

    cancel();
    onFinish();
  }
}
