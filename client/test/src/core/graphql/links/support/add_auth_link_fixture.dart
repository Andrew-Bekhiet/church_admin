import 'dart:async';
import 'dart:convert';

import 'package:church_admin/src/core/graphql/links/auth_link_credentials.dart';
import 'package:gql/ast.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:mockito/mockito.dart';
import 'package:web_socket/testing.dart';
import 'package:web_socket/web_socket.dart';
import 'package:web_socket_channel/adapter_web_socket_channel.dart';

import '../add_auth_link_test.mocks.dart';

abstract final class AddAuthLinkFixture {
  static WebSocketLink createFakeServerWSLink(
    String url,
    SocketClientConfig config, {
    required void Function(Object? message) onClientMessage,
  }) {
    return WebSocketLink(
      url,
      config: SocketClientConfig(
        delayBetweenReconnectionAttempts:
            config.delayBetweenReconnectionAttempts,
        initialPayload: config.initialPayload,
        connectFn: (uri, protocols) {
          final (client, server) = fakes();
          server.events.listen((event) {
            if (event case TextDataReceived(:final text)) {
              onClientMessage(jsonDecode(text));
            }
          });

          return AdapterWebSocketChannel(client);
        },
      ),
    );
  }

  static AuthLinkCredentials createCredentials({
    required String idToken,
    String uid = 'uid',
    String? hasuraUserId,
  }) => AuthLinkCredentials(
    uid: uid,
    hasuraUserId: hasuraUserId,
    idToken: idToken,
  );

  static MockWebSocketLink createMockWSLink(Response response) {
    final mock = MockWebSocketLink();
    when(mock.request(any, any)).thenAnswer((_) => Stream.value(response));

    return mock;
  }

  static MockHttpLink createMockHttpLink(Response response) {
    final mock = MockHttpLink();
    when(mock.request(any, any)).thenAnswer((_) => Stream.value(response));

    return mock;
  }

  static MockRequest createMockRequest({bool isSubscription = true}) {
    final mockOperation = createMockOperation(isSubscription);

    final mockRequest = MockRequest();
    when(mockRequest.operation).thenReturn(mockOperation);
    when(mockRequest.updateContextEntry(any)).thenReturn(mockRequest);

    return mockRequest;
  }

  static MockOperation createMockOperation(bool isSubscription) {
    final mockOperation = MockOperation();
    when(mockOperation.document).thenReturn(
      DocumentNode(
        definitions: [
          OperationDefinitionNode(
            name: const NameNode(value: 's'),
            selectionSet: const SelectionSetNode(),
            type: isSubscription
                ? OperationType.subscription
                : OperationType.query,
          ),
        ],
      ),
    );

    return mockOperation;
  }
}
