import 'dart:async';

import 'package:async/async.dart';
import 'package:flutter/foundation.dart';
import 'package:graphql/client.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// TEMPORARY (debug/e2e-first-result-hang): logs every subscription frame
/// with the socket it travelled on, to find the hop that loses a first
/// result. Never merge.
class WebSocketFrameProbe extends GraphQLWebSocketChannel {
  static Iterable<String> get unansweredOperations =>
      _unanswered.entries.map((entry) => '${entry.key} ${entry.value}');

  static final RegExp _type = RegExp(r'"type":"(\w+)"');
  static final RegExp _id = RegExp('"id":"([^"]+)"');
  static final RegExp _operationName = RegExp('"operationName":"([^"]*)"');
  static final Map<String, String> _unanswered = {};
  static int _sockets = 0;

  final int _socket;

  static Future<WebSocketChannel> connect(
    Uri uri,
    Iterable<String>? protocols,
  ) async {
    final socket = ++_sockets;
    _log(socket, 'connecting', '-');
    final channel = WebSocketChannel.connect(uri, protocols: protocols);
    await channel.ready;
    _log(socket, 'connected', '-');

    return WebSocketFrameProbe(channel, socket);
  }

  @override
  WebSocketSink get sink => _FrameLoggingSink(super.sink, _logOutgoing);

  WebSocketFrameProbe(super.webSocket, this._socket) {
    stream = stream
        .map(_logIncoming)
        .transform(
          StreamTransformer.fromHandlers(
            handleDone: (sink) {
              _log(_socket, 'closed', '$closeCode $closeReason');
              sink.close();
            },
          ),
        )
        .asBroadcastStream();
  }

  Object? _logIncoming(Object? frame) {
    final (type, id) = _typeAndIdOf(frame);
    switch (type) {
      case 'data' || 'error' || 'complete':
        _unanswered.remove('$_socket/$id');
        _log(_socket, 'in $type', id);
      case 'connection_ack' || 'connection_error':
        _log(_socket, 'in $type', id);
    }

    return frame;
  }

  void _logOutgoing(Object? frame) {
    final (type, id) = _typeAndIdOf(frame);
    switch (type) {
      case 'start':
        final name = _operationName.firstMatch('$frame')?.group(1) ?? '';
        _unanswered['$_socket/$id'] =
            '$name started ${DateTime.now().toIso8601String()}';
        _log(_socket, 'out start', id, name);
      case 'stop':
        _unanswered.remove('$_socket/$id');
        _log(_socket, 'out stop', id);
      case 'connection_init':
        _log(_socket, 'out connection_init', id);
    }
  }

  (String?, String) _typeAndIdOf(Object? frame) {
    final head = '$frame'.substring(0, '$frame'.length.clamp(0, 120));

    return (
      _type.firstMatch(head)?.group(1),
      _id.firstMatch(head)?.group(1) ?? '-',
    );
  }

  static void _log(int socket, String event, String id, [String name = '']) =>
      debugPrintSynchronously(
        'WS PROBE ${DateTime.now().toIso8601String()} s$socket $event $id '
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
