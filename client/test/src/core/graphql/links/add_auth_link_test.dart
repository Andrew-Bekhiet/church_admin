import 'dart:async';

import 'package:church_admin/src/core/graphql/links/add_auth_link.dart';
import 'package:church_admin/src/core/graphql/links/auth_link_credentials.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:rxdart/rxdart.dart';

import 'add_auth_link_test.mocks.dart';
import 'support/add_auth_link_fixture.dart';

@GenerateNiceMocks([
  MockSpec<Request>(),
  MockSpec<Response>(),
  MockSpec<Operation>(),
  MockSpec<HttpLink>(),
  MockSpec<WebSocketLink>(),
])
void main() {
  Stream<Response> forward(Request r) => const Stream.empty();
  test(
    'Add Auth Link => request => query => sends the refreshed id token after the id token refreshes',
    () => fakeAsync((async) {
      final credentials = BehaviorSubject<AuthLinkCredentials?>.seeded(
        AddAuthLinkFixture.createCredentials(idToken: 'firstIdToken'),
      );
      addTearDown(credentials.close);

      final sentAuthorizations = <String?>[];
      final mockHttpLink = MockHttpLink();
      when(mockHttpLink.request(any, any)).thenAnswer((invocation) {
        final request = invocation.positionalArguments.first as Request;
        sentAuthorizations.add(
          request.context.entry<HttpLinkHeaders>()?.headers['Authorization'],
        );

        return Stream.value(MockResponse());
      });

      final unit = AddAuthLink(
        credentialsStream: credentials,
        url: 'url',
        createHttpLink: (url) => mockHttpLink,
      );
      addTearDown(unit.dispose);

      Request createQueryRequest() => Request(
        operation: Operation(document: gql('query GetUsers { users { id } }')),
      );

      unit.request(createQueryRequest()).listen(null);
      async.flushMicrotasks();
      credentials.add(
        AddAuthLinkFixture.createCredentials(idToken: 'refreshedIdToken'),
      );
      async.flushMicrotasks();
      unit.request(createQueryRequest()).listen(null);
      async.flushMicrotasks();

      expect(
        sentAuthorizations,
        ['Bearer firstIdToken', 'Bearer refreshedIdToken'],
      );
    }),
  );

  test(
    'Add Auth Link => request => query',
    () async {
      final mockRequest = AddAuthLinkFixture.createMockRequest(
        isSubscription: false,
      );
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
        createWSLink: (url, config) => mockWebSocketLink,
      );
      addTearDown(unit.dispose);

      await expectLater(
        unit.request(mockRequest, forward),
        emits(mockResponse),
      );

      verify(mockHttpLink.request(mockRequest, forward));
      verifyNever(mockWebSocketLink.request(mockRequest, forward));
    },
  );

  test(
    'Add Auth Link => request => query => keeps the headers already on the request next to Authorization',
    () async {
      const existingHeaders = {'foo': 'bar'};
      Map<String, String>? sentHeaders;
      final mockHttpLink = MockHttpLink();
      when(mockHttpLink.request(any, any)).thenAnswer((invocation) {
        final request = invocation.positionalArguments.first as Request;
        sentHeaders = request.context.entry<HttpLinkHeaders>()?.headers;

        return Stream.value(MockResponse());
      });

      final unit = AddAuthLink(
        credentialsStream: Stream.value(
          AddAuthLinkFixture.createCredentials(idToken: 'idToken'),
        ),
        url: 'url',
        createHttpLink: (url) => mockHttpLink,
      );
      addTearDown(unit.dispose);

      await unit
          .request(
            Request(
              operation: Operation(
                document: gql('query GetUsers { users { id } }'),
              ),
              context: const Context().withEntry(
                const HttpLinkHeaders(headers: existingHeaders),
              ),
            ),
          )
          .drain<void>();

      expect(sentHeaders, {
        ...existingHeaders,
        'Authorization': 'Bearer idToken',
      });
    },
  );

  test(
    'Add Auth Link => request => query completes after one response when the id token changes',
    () async {
      final credentials = BehaviorSubject<AuthLinkCredentials?>.seeded(
        AddAuthLinkFixture.createCredentials(idToken: 'firstIdToken'),
      );
      addTearDown(credentials.close);
      final mockResponse = MockResponse();

      final unit = AddAuthLink(
        credentialsStream: credentials,
        url: 'url',
        createHttpLink: (url) =>
            AddAuthLinkFixture.createMockHttpLink(mockResponse),
        createWSLink: (url, config) =>
            AddAuthLinkFixture.createMockWSLink(mockResponse),
      );
      addTearDown(unit.dispose);

      final responses = unit.request(
        AddAuthLinkFixture.createMockRequest(isSubscription: false),
        forward,
      );
      credentials.add(
        AddAuthLinkFixture.createCredentials(idToken: 'refreshedIdToken'),
      );

      await expectLater(responses, emitsInOrder([mockResponse, emitsDone]));
    },
  );
}
