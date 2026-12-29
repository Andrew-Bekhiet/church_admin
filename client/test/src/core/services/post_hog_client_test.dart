import 'dart:async';

import 'package:church_admin/src/core/services/post_hog_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:posthog_flutter/posthog_flutter.dart';

import '../../fakes/recording_posthog.dart';

void main() {
  group('PostHogClient', () {
    const firstUserId = 'user-1';
    const secondUserId = 'user-2';

    late RecordingPosthog sdk;
    late PostHogClient client;

    setUp(() {
      sdk = RecordingPosthog();
      client = PostHogClient(sdk);
    });

    test('only the first setup configures the SDK', () async {
      final loggingConfig = PostHogConfig('token');

      await client.setupUnlessAlreadySetUp(loggingConfig);
      await client.setupUnlessAlreadySetUp(PostHogConfig('token'));

      expect(sdk.setups, [same(loggingConfig)]);
    });

    test('a failed setup is retried by the next caller', () async {
      final config = PostHogConfig('token');
      sdk.setupFailure = StateError('setup failed');

      await expectLater(
        client.setupUnlessAlreadySetUp(config),
        throwsA(sdk.setupFailure),
      );
      sdk.setupFailure = null;
      await client.setupUnlessAlreadySetUp(config);
      await client.setupUnlessAlreadySetUp(config);

      expect(sdk.setups, [same(config), same(config)]);
    });

    test(
      'identifying the same user again only updates their properties',
      () async {
        await client.identifyOrUpdateProperties(
          userId: firstUserId,
          properties: {'permissions': 'a'},
        );
        await client.identifyOrUpdateProperties(
          userId: firstUserId,
          properties: {'adminOn': 'b'},
        );

        expect(sdk.identifiedUserIds, [firstUserId]);
        expect(sdk.personPropertyUpdates, [
          {'adminOn': 'b'},
        ]);
      },
    );

    test('a different user is identified anew', () async {
      await client.identifyOrUpdateProperties(
        userId: firstUserId,
        properties: {},
      );
      await client.identifyOrUpdateProperties(
        userId: secondUserId,
        properties: {},
      );

      expect(sdk.identifiedUserIds, [firstUserId, secondUserId]);
    });

    test('signing out twice resets the SDK once', () async {
      await client.identifyOrUpdateProperties(
        userId: firstUserId,
        properties: {},
      );

      await client.resetUnlessAnonymous();
      await client.resetUnlessAnonymous();

      expect(sdk.resetCount, 1);
    });

    test('the same user is identified again after a reset', () async {
      await client.identifyOrUpdateProperties(
        userId: firstUserId,
        properties: {},
      );
      await client.resetUnlessAnonymous();
      await client.identifyOrUpdateProperties(
        userId: firstUserId,
        properties: {},
      );

      expect(sdk.identifiedUserIds, [firstUserId, firstUserId]);
    });

    test('a failed identify is retried as a full identify', () async {
      sdk.identifyFailure = StateError('identify failed');

      await expectLater(
        client.identifyOrUpdateProperties(userId: firstUserId, properties: {}),
        throwsA(sdk.identifyFailure),
      );
      sdk.identifyFailure = null;
      await client.identifyOrUpdateProperties(
        userId: firstUserId,
        properties: {},
      );

      expect(sdk.identifiedUserIds, [firstUserId]);
      expect(sdk.personPropertyUpdates, isEmpty);
      expect(sdk.currentUserId, firstUserId);
    });

    test('a failed reset is retried by the next sign-out', () async {
      await client.identifyOrUpdateProperties(
        userId: firstUserId,
        properties: {},
      );
      sdk.resetFailure = StateError('reset failed');

      await expectLater(
        client.resetUnlessAnonymous(),
        throwsA(sdk.resetFailure),
      );
      sdk.resetFailure = null;
      await client.resetUnlessAnonymous();

      expect(sdk.resetCount, 1);
      expect(sdk.currentUserId, isNull);
    });

    test(
      'an identify that fails after a later identify started does not undo the later one',
      () async {
        final failure = StateError('identify failed');
        final hold = Completer<void>();
        sdk.nextIdentifyHold = hold;

        final failingIdentify = expectLater(
          client.identifyOrUpdateProperties(
            userId: firstUserId,
            properties: {},
          ),
          throwsA(failure),
        );
        final laterIdentify = client.identifyOrUpdateProperties(
          userId: secondUserId,
          properties: {},
        );
        await pumpEventQueue();
        hold.completeError(failure);
        await failingIdentify;
        await laterIdentify;
        await client.identifyOrUpdateProperties(
          userId: secondUserId,
          properties: {'adminOn': 'b'},
        );

        expect(sdk.identifiedUserIds, [secondUserId]);
        expect(sdk.personPropertyUpdates, [
          {'adminOn': 'b'},
        ]);
        expect(sdk.currentUserId, secondUserId);
      },
    );
  });
}
