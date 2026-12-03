import 'package:async/async.dart';
import 'package:flutter/foundation.dart';
import 'package:graphql/client.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// TEMPORARY: logs subscription frames to the device log to find out whether
/// a subscription that never answers lost its start or its data. Revert after
/// one CI run.
class WebSocketFrameProbe extends GraphQLWebSocketChannel {
  static Iterable<String> get unansweredOperations =>
      _unanswered.entries.map((entry) => '${entry.key} ${entry.value}');

  static final RegExp _type = RegExp(r'"type":"(\w+)"');
  static final RegExp _id = RegExp('"id":"([^"]+)"');
  static final RegExp _operationName = RegExp('"operationName":"([^"]*)"');
  static final Map<String, String> _unanswered = {};

  static Future<WebSocketChannel> connect(
    Uri uri,
    Iterable<String>? protocols,
  ) async {
    final channel = WebSocketChannel.connect(uri, protocols: protocols);
    await channel.ready;

    return WebSocketFrameProbe(channel);
  }

  @override
  WebSocketSink get sink => _FrameLoggingSink(super.sink, _logOutgoing);

  WebSocketFrameProbe(super.webSocket) {
    stream = stream.map(_logIncoming).asBroadcastStream();
  }

  Object? _logIncoming(Object? frame) {
    final (type, id) = _typeAndIdOf(frame);
    if (type case 'data' || 'error' || 'complete') {
      _unanswered.remove(id);
      _log('in', type, id);
    }

    return frame;
  }

  void _logOutgoing(Object? frame) {
    final (type, id) = _typeAndIdOf(frame);
    switch (type) {
      case 'start':
        final name = _operationName.firstMatch('$frame')?.group(1) ?? '';
        _unanswered[id] = '$name started ${DateTime.now().toIso8601String()}';
        _log('out', type, id, name);

      case 'stop':
        _unanswered.remove(id);
        _log('out', type, id);
    }
  }

  (String?, String) _typeAndIdOf(Object? frame) {
    final head = '$frame'.substring(0, '$frame'.length.clamp(0, 120));

    return (
      _type.firstMatch(head)?.group(1),
      _id.firstMatch(head)?.group(1) ?? '?',
    );
  }

  void _log(String direction, String? type, String id, [String name = '']) =>
      debugPrint(
        'WS PROBE ${DateTime.now().toIso8601String()} $direction $type $id '
        '$name',
      );
}

class _FrameLoggingSink extends DelegatingStreamSink<dynamic>
    implements WebSocketSink {
  final WebSocketSink _sink;
  final void Function(Object? frame) _onFrame;

  _FrameLoggingSink(this._sink, this._onFrame) : super(_sink);

  @override
  void add(dynamic data) {
    _onFrame(data);
    _sink.add(data);
  }

  @override
  Future<void> close([int? closeCode, String? closeReason]) =>
      _sink.close(closeCode, closeReason);
}
