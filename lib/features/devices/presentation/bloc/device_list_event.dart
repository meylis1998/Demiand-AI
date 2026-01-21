import 'package:demiand_ai/features/devices/domain/entities/device.dart';
import 'package:demiand_ai/features/devices/domain/entities/device_event.dart';
import 'package:equatable/equatable.dart';

/// Base class for device list events
abstract class DeviceListEvent extends Equatable {
  /// Creates a DeviceListEvent
  const DeviceListEvent();

  @override
  List<Object?> get props => [];
}

/// Request to load devices
class DeviceListLoadRequested extends DeviceListEvent {
  /// Creates a DeviceListLoadRequested
  const DeviceListLoadRequested();
}

/// Request to refresh devices
class DeviceListRefreshRequested extends DeviceListEvent {
  /// Creates a DeviceListRefreshRequested
  const DeviceListRefreshRequested();
}

/// Request to scan for devices to pair
class DeviceListScanRequested extends DeviceListEvent {
  /// Creates a DeviceListScanRequested
  const DeviceListScanRequested();
}

/// Stop scanning for devices
class DeviceListScanStopped extends DeviceListEvent {
  /// Creates a DeviceListScanStopped
  const DeviceListScanStopped();
}

/// Request to register a device
class DeviceListRegisterRequested extends DeviceListEvent {
  /// Creates a DeviceListRegisterRequested
  const DeviceListRegisterRequested({
    required this.pairingCode,
    required this.name,
  });

  /// Pairing code
  final String pairingCode;

  /// Device name
  final String name;

  @override
  List<Object?> get props => [pairingCode, name];
}

/// Request to remove a device
class DeviceListRemoveRequested extends DeviceListEvent {
  /// Creates a DeviceListRemoveRequested
  const DeviceListRemoveRequested(this.deviceId);

  /// Device ID to remove
  final String deviceId;

  @override
  List<Object?> get props => [deviceId];
}

/// Filter changed
class DeviceListFilterChanged extends DeviceListEvent {
  /// Creates a DeviceListFilterChanged
  const DeviceListFilterChanged({
    this.type,
    this.status,
    this.clearFilters = false,
  });

  /// Device type filter
  final DeviceType? type;

  /// Device status filter
  final DeviceStatus? status;

  /// Whether to clear all filters
  final bool clearFilters;

  @override
  List<Object?> get props => [type, status, clearFilters];
}

/// Device event received from WebSocket
class DeviceListEventReceived extends DeviceListEvent {
  /// Creates a DeviceListEventReceived
  const DeviceListEventReceived(this.event);

  /// The device event
  final DeviceEvent event;

  @override
  List<Object?> get props => [event];
}

/// Subscribe to device events
class DeviceListSubscribeRequested extends DeviceListEvent {
  /// Creates a DeviceListSubscribeRequested
  const DeviceListSubscribeRequested();
}

/// Unsubscribe from device events
class DeviceListUnsubscribeRequested extends DeviceListEvent {
  /// Creates a DeviceListUnsubscribeRequested
  const DeviceListUnsubscribeRequested();
}
