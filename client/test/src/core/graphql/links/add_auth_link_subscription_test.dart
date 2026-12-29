import 'dart:async';

import 'package:church_admin/src/core/graphql/links/add_auth_link.dart';
import 'package:church_admin/src/core/graphql/links/auth_link_credentials.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:mockito/mockito.dart';
import 'package:rxdart/rxdart.dart';

import 'add_auth_link_test.mocks.dart';
import 'support/add_auth_link_fixture.dart';

void main() {
  Stream<Response> forward(Request r) => const Stream.empty();
  test(
    'Add Auth Link => request => subscription',
    () async {
      final mockRequest = AddAuthLinkFixture.createMockRequest();
      final mockResponse = MockResponse();
      final mockHttpLink = AddAuthLinkFixture.createMockHttpLink(mockResponse);
      final mockWebSocketLink = AddAuthLinkFixture.createMockWSLink(
        mockResponse,
      );

      final unit = AddAuthLink(
        credentialsStream: Stream.value(
          AddAuthLinkFixture.createCredentials(idToken: 'idToken'),
        ),
        url: 'url',
        createHttpLink: (url) => mockHttpLink,
        createWSLink: (url, config) {
          expect(
            config.initialPayload(),
            completion(
              containsPair(
                'headers',
                containsPair(
                  'Authorization',
                  'Bearer idToken',
                ),
              ),
            ),
          );

          return mockWebSocketLink;
        },
      );
      addTearDown(unit.dispose);

      await expectLater(
        unit.request(mockRequest, forward),
        emits(mockResponse),
      );

      verify(mockWebSocketLink.request(mockRequest, forward));
      verifyNever(mockHttpLink.request(mockRequest, forward));
    },
  );

  test(
    'Add Auth Link => request => subscription => reconnects with the new token when another user signs in',
    () => fakeAsync((async) {
      final credentialsController =
          BehaviorSubject<AuthLinkCredentials?>.seeded(
            AddAuthLinkFixture.createCredentials(
              uid: 'firstUser',
              idToken: 'firstUserToken',
            ),
          );

      final connectionInitAuthorizations = <String>[];

      final unit = AddAuthLink(
        credentialsStream: credentialsController.stream,
        url: 'https://example.com',
        createWSLink: (url, config) =>
            AddAuthLinkFixture.createFakeServerWSLink(
              url,
              config,
              onClientMessage: (message) {
                if (message case {
                  'type': 'connection_init',
                  'payload': {
                    'headers': {'Authorization': final String authorization},
                  },
                }) {
                  connectionInitAuthorizations.add(authorization);
                }
              },
            ),
      );

      final subscription = unit
          .request(
            Request(
              operation: Operation(
                document: gql('subscription WatchUsers { users { id } }'),
              ),
            ),
          )
          .listen(null);
      async.flushMicrotasks();

      credentialsController
        ..add(null)
        ..add(
          AddAuthLinkFixture.createCredentials(
            uid: 'secondUser',
            idToken: 'secondUserToken',
          ),
        );
      async.elapse(const Duration(seconds: 2));

      expect(
        connectionInitAuthorizations,
        ['Bearer firstUserToken', 'Bearer secondUserToken'],
      );

      unawaited(subscription.cancel());
      unawaited(unit.dispose());
      unawaited(credentialsController.close());
    }),
  );

  test(
    'Add Auth Link => request => subscription => reconnects with the new token when the same account gains its hasura user id',
    () => fakeAsync((async) {
      final credentialsController =
          BehaviorSubject<AuthLinkCredentials?>.seeded(
            AddAuthLinkFixture.createCredentials(idToken: 'claimlessToken'),
          );

      final connectionInitAuthorizations = <String>[];

      final unit = AddAuthLink(
        credentialsStream: credentialsController.stream,
        url: 'https://example.com',
        createWSLink: (url, config) =>
            AddAuthLinkFixture.createFakeServerWSLink(
              url,
              config,
              onClientMessage: (message) {
                if (message case {
                  'type': 'connection_init',
                  'payload': {
                    'headers': {'Authorization': final String authorization},
                  },
                }) {
                  connectionInitAuthorizations.add(authorization);
                }
              },
            ),
      );

      final subscription = unit
          .request(
            Request(
              operation: Operation(
                document: gql('subscription WatchUsers { users { id } }'),
              ),
            ),
          )
          .listen(null);
      async.flushMicrotasks();

      credentialsController.add(
        AddAuthLinkFixture.createCredentials(
          idToken: 'claimedToken',
          hasuraUserId: 'hasuraUser',
        ),
      );
      async.elapse(const Duration(seconds: 2));

      expect(
        connectionInitAuthorizations,
        ['Bearer claimlessToken', 'Bearer claimedToken'],
      );

      unawaited(subscription.cancel());
      unawaited(unit.dispose());
      unawaited(credentialsController.close());
    }),
  );

  test(
    'Add Auth Link => request => subscription => keeps the connection when the id token refreshes for the same account',
    () => fakeAsync((async) {
      final credentials = BehaviorSubject<AuthLinkCredentials?>.seeded(
        AddAuthLinkFixture.createCredentials(idToken: 'firstIdToken'),
      );

      final clientMessages = <String>[];

      final unit = AddAuthLink(
        credentialsStream: credentials,
        url: 'https://example.com',
        createWSLink: (url, config) =>
            AddAuthLinkFixture.createFakeServerWSLink(
              url,
              config,
              onClientMessage: (message) => clientMessages.add(
                switch (message) {
                  {
                    'type': 'connection_init',
                    'payload': {
                      'headers': {'Authorization': final String authorization},
                    },
                  } =>
                    'connection_init $authorization',
                  {'type': final String type} => type,
                  _ => '$message',
                },
              ),
            ),
      );

      final subscription = unit
          .request(
            Request(
              operation: Operation(
                document: gql('subscription WatchUsers { users { id } }'),
              ),
            ),
          )
          .listen(null);
      async.flushMicrotasks();

      credentials
        ..add(AddAuthLinkFixture.createCredentials(idToken: 'secondIdToken'))
        ..add(AddAuthLinkFixture.createCredentials(idToken: 'thirdIdToken'))
        ..add(AddAuthLinkFixture.createCredentials(idToken: 'fourthIdToken'));
      async.elapse(const Duration(seconds: 2));

      expect(clientMessages, ['connection_init Bearer firstIdToken', 'start']);

      unawaited(subscription.cancel());
      unawaited(unit.dispose());
      unawaited(credentials.close());
    }),
  );

  test(
    'Add Auth Link => request => subscription => connects the websocket link over wss for an https url',
    () async {
      final mockResponse = MockResponse();
      String? connectedUrl;

      final unit = AddAuthLink(
        credentialsStream: Stream.value(
          AddAuthLinkFixture.createCredentials(idToken: 'idToken'),
        ),
        url: 'https://example.com',
        createWSLink: (url, config) {
          connectedUrl = url;

          return AddAuthLinkFixture.createMockWSLink(mockResponse);
        },
      );
      addTearDown(unit.dispose);

      await expectLater(
        unit.request(AddAuthLinkFixture.createMockRequest(), forward),
        emits(mockResponse),
      );

      expect(connectedUrl, 'wss://example.com');
    },
  );
}
