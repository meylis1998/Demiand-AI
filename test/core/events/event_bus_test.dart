import 'dart:async';

import 'package:demiand_ai/core/events/event_bus.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('EventBus', () {
    late EventBus eventBus;

    setUp(() {
      eventBus = EventBus();
    });

    tearDown(() {
      eventBus.dispose();
    });

    group('fire', () {
      test('should emit events to stream', () async {
        // arrange
        const event = UserLoggedIn('user123');
        final events = <AppEvent>[];
        eventBus.stream.listen(events.add);

        // act
        eventBus.fire(event);
        await Future<void>.delayed(Duration.zero);

        // assert
        expect(events, hasLength(1));
        expect(events.first, isA<UserLoggedIn>());
        expect((events.first as UserLoggedIn).userId, 'user123');
      });

      test('should emit multiple events', () async {
        // arrange
        final events = <AppEvent>[];
        eventBus.stream.listen(events.add);

        // act
        eventBus.fire(const UserLoggedIn('user1'));
        eventBus.fire(const RecipeSaved('recipe1'));
        eventBus.fire(const DeviceConnected('device1'));
        await Future<void>.delayed(Duration.zero);

        // assert
        expect(events, hasLength(3));
        expect(events[0], isA<UserLoggedIn>());
        expect(events[1], isA<RecipeSaved>());
        expect(events[2], isA<DeviceConnected>());
      });
    });

    group('on', () {
      test('should filter events by type', () async {
        // arrange
        final userEvents = <UserLoggedIn>[];
        eventBus.on<UserLoggedIn>().listen(userEvents.add);

        // act
        eventBus.fire(const UserLoggedIn('user1'));
        eventBus.fire(const RecipeSaved('recipe1'));
        eventBus.fire(const UserLoggedIn('user2'));
        await Future<void>.delayed(Duration.zero);

        // assert
        expect(userEvents, hasLength(2));
        expect(userEvents[0].userId, 'user1');
        expect(userEvents[1].userId, 'user2');
      });

      test('should not receive events of other types', () async {
        // arrange
        final deviceEvents = <DeviceConnected>[];
        eventBus.on<DeviceConnected>().listen(deviceEvents.add);

        // act
        eventBus.fire(const UserLoggedIn('user1'));
        eventBus.fire(const RecipeSaved('recipe1'));
        await Future<void>.delayed(Duration.zero);

        // assert
        expect(deviceEvents, isEmpty);
      });
    });

    group('multiple subscribers', () {
      test('should broadcast to all subscribers', () async {
        // arrange
        final subscriber1Events = <AppEvent>[];
        final subscriber2Events = <AppEvent>[];

        eventBus.stream.listen(subscriber1Events.add);
        eventBus.stream.listen(subscriber2Events.add);

        // act
        eventBus.fire(const UserLoggedIn('user1'));
        await Future<void>.delayed(Duration.zero);

        // assert
        expect(subscriber1Events, hasLength(1));
        expect(subscriber2Events, hasLength(1));
      });
    });
  });

  group('AppEvent', () {
    test('UserLoggedIn should store userId', () {
      // arrange & act
      const event = UserLoggedIn('user123');

      // assert
      expect(event.userId, 'user123');
    });

    test('UserLoggedOut should be creatable', () {
      // arrange & act
      const event = UserLoggedOut();

      // assert
      expect(event, isA<AppEvent>());
    });

    test('SessionExpired should be creatable', () {
      // arrange & act
      const event = SessionExpired();

      // assert
      expect(event, isA<AppEvent>());
    });

    test('RecipeStartedCooking should store recipeId and deviceId', () {
      // arrange & act
      const event = RecipeStartedCooking('recipe1', 'device1');

      // assert
      expect(event.recipeId, 'recipe1');
      expect(event.deviceId, 'device1');
    });

    test('RecipeStartedCooking should allow null deviceId', () {
      // arrange & act
      const event = RecipeStartedCooking('recipe1', null);

      // assert
      expect(event.recipeId, 'recipe1');
      expect(event.deviceId, isNull);
    });

    test('RecipeCompletedCooking should store recipeId', () {
      // arrange & act
      const event = RecipeCompletedCooking('recipe1');

      // assert
      expect(event.recipeId, 'recipe1');
    });

    test('RecipeSaved should store recipeId', () {
      // arrange & act
      const event = RecipeSaved('recipe1');

      // assert
      expect(event.recipeId, 'recipe1');
    });

    test('DeviceStatusChanged should store deviceId and status', () {
      // arrange & act
      const event = DeviceStatusChanged('device1', 'online');

      // assert
      expect(event.deviceId, 'device1');
      expect(event.status, 'online');
    });

    test('DeviceConnected should store deviceId', () {
      // arrange & act
      const event = DeviceConnected('device1');

      // assert
      expect(event.deviceId, 'device1');
    });

    test('DeviceDisconnected should store deviceId', () {
      // arrange & act
      const event = DeviceDisconnected('device1');

      // assert
      expect(event.deviceId, 'device1');
    });

    test('ConnectivityChanged should store isConnected', () {
      // arrange & act
      const connectedEvent = ConnectivityChanged(true);
      const disconnectedEvent = ConnectivityChanged(false);

      // assert
      expect(connectedEvent.isConnected, true);
      expect(disconnectedEvent.isConnected, false);
    });
  });

  group('EventBusListener', () {
    test('should subscribe and receive events', () async {
      // arrange
      final eventBus = EventBus();
      final listener = TestEventBusListener();
      listener.subscribe<UserLoggedIn>(eventBus, listener.onUserLoggedIn);

      // act
      eventBus.fire(const UserLoggedIn('user1'));
      await Future<void>.delayed(Duration.zero);

      // assert
      expect(listener.receivedUserIds, contains('user1'));

      // cleanup
      listener.cancelSubscriptions();
      eventBus.dispose();
    });

    test('should cancel all subscriptions', () async {
      // arrange
      final eventBus = EventBus();
      final listener = TestEventBusListener();
      listener.subscribe<UserLoggedIn>(eventBus, listener.onUserLoggedIn);
      listener.subscribe<RecipeSaved>(eventBus, listener.onRecipeSaved);

      // act - cancel and fire events
      listener.cancelSubscriptions();
      eventBus.fire(const UserLoggedIn('user1'));
      eventBus.fire(const RecipeSaved('recipe1'));
      await Future<void>.delayed(Duration.zero);

      // assert - should not receive any events after cancellation
      expect(listener.receivedUserIds, isEmpty);
      expect(listener.receivedRecipeIds, isEmpty);

      // cleanup
      eventBus.dispose();
    });
  });
}

// Test helper class
class TestEventBusListener with EventBusListener {
  final List<String> receivedUserIds = [];
  final List<String> receivedRecipeIds = [];

  void onUserLoggedIn(UserLoggedIn event) {
    receivedUserIds.add(event.userId);
  }

  void onRecipeSaved(RecipeSaved event) {
    receivedRecipeIds.add(event.recipeId);
  }
}
