import 'package:demiand_ai/features/devices/domain/entities/device_event.dart';
import 'package:demiand_ai/features/devices/domain/repositories/device_repository.dart';

/// Use case to subscribe to device events via WebSocket
class SubscribeToDeviceEventsUseCase {
  /// Creates a SubscribeToDeviceEventsUseCase
  SubscribeToDeviceEventsUseCase(this._repository);

  final DeviceRepository _repository;

  /// Subscribes to events for a specific device
  Stream<DeviceEvent> call(String deviceId) {
    return _repository.subscribeToDeviceEvents(deviceId);
  }

  /// Subscribes to all device events
  Stream<DeviceEvent> callAll() {
    return _repository.subscribeToAllEvents();
  }

  /// Unsubscribes from a device
  Future<void> unsubscribe(String deviceId) {
    return _repository.unsubscribeFromDevice(deviceId);
  }
}
