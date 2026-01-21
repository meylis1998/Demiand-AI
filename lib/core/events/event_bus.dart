import 'dart:async';

/// Base class for all application events
abstract class AppEvent {
  /// Creates an AppEvent
  const AppEvent();

  /// Timestamp when the event was created
  DateTime get timestamp => DateTime.now();
}

// ============================================================================
// Auth Events
// ============================================================================

/// Event fired when user logs in
class UserLoggedIn extends AppEvent {
  /// Creates a UserLoggedIn event
  const UserLoggedIn(this.userId);

  /// The ID of the logged in user
  final String userId;
}

/// Event fired when user logs out
class UserLoggedOut extends AppEvent {
  /// Creates a UserLoggedOut event
  const UserLoggedOut();
}

/// Event fired when session expires
class SessionExpired extends AppEvent {
  /// Creates a SessionExpired event
  const SessionExpired();
}

// ============================================================================
// Recipe Events
// ============================================================================

/// Event fired when cooking starts
class RecipeStartedCooking extends AppEvent {
  /// Creates a RecipeStartedCooking event
  const RecipeStartedCooking(this.recipeId, this.deviceId);

  /// The ID of the recipe being cooked
  final String recipeId;

  /// The ID of the device being used
  final String? deviceId;
}

/// Event fired when cooking completes
class RecipeCompletedCooking extends AppEvent {
  /// Creates a RecipeCompletedCooking event
  const RecipeCompletedCooking(this.recipeId);

  /// The ID of the completed recipe
  final String recipeId;
}

/// Event fired when a recipe is saved/favorited
class RecipeSaved extends AppEvent {
  /// Creates a RecipeSaved event
  const RecipeSaved(this.recipeId);

  /// The ID of the saved recipe
  final String recipeId;
}

// ============================================================================
// Device Events
// ============================================================================

/// Event fired when device status changes
class DeviceStatusChanged extends AppEvent {
  /// Creates a DeviceStatusChanged event
  const DeviceStatusChanged(this.deviceId, this.status);

  /// The ID of the device
  final String deviceId;

  /// The new status
  final String status;
}

/// Event fired when device connects
class DeviceConnected extends AppEvent {
  /// Creates a DeviceConnected event
  const DeviceConnected(this.deviceId);

  /// The ID of the connected device
  final String deviceId;
}

/// Event fired when device disconnects
class DeviceDisconnected extends AppEvent {
  /// Creates a DeviceDisconnected event
  const DeviceDisconnected(this.deviceId);

  /// The ID of the disconnected device
  final String deviceId;
}

// ============================================================================
// Network Events
// ============================================================================

/// Event fired when network connectivity changes
class ConnectivityChanged extends AppEvent {
  /// Creates a ConnectivityChanged event
  const ConnectivityChanged(this.isConnected);

  /// Whether the device is connected
  final bool isConnected;
}

// ============================================================================
// Event Bus
// ============================================================================

/// Event bus for cross-module communication
class EventBus {
  final _controller = StreamController<AppEvent>.broadcast();

  /// Stream of all events
  Stream<AppEvent> get stream => _controller.stream;

  /// Listens for events of a specific type
  Stream<T> on<T extends AppEvent>() {
    return _controller.stream.where((event) => event is T).cast<T>();
  }

  /// Fires an event
  void fire(AppEvent event) {
    _controller.add(event);
  }

  /// Disposes the event bus
  void dispose() {
    _controller.close();
  }
}

/// Mixin for classes that need to listen to events
mixin EventBusListener {
  final List<StreamSubscription<dynamic>> _subscriptions = [];

  /// Subscribes to events of a specific type
  void subscribe<T extends AppEvent>(
    EventBus eventBus,
    void Function(T event) handler,
  ) {
    _subscriptions.add(eventBus.on<T>().listen(handler));
  }

  /// Cancels all subscriptions
  void cancelSubscriptions() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    _subscriptions.clear();
  }
}
