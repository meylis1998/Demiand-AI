import 'package:demiand_ai/features/devices/domain/entities/device.dart';
import 'package:demiand_ai/features/devices/domain/repositories/device_repository.dart';
import 'package:equatable/equatable.dart';

/// Status of the device list
enum DeviceListStatus {
  /// Initial state
  initial,

  /// Loading devices
  loading,

  /// Successfully loaded
  loaded,

  /// Error occurred
  error,

  /// Scanning for devices
  scanning,
}

/// State for DeviceListBloc
class DeviceListState extends Equatable {
  /// Creates a DeviceListState
  const DeviceListState({
    this.status = DeviceListStatus.initial,
    this.devices = const [],
    this.discoveredDevices = const [],
    this.errorMessage,
    this.isScanning = false,
    this.filterType,
    this.filterStatus,
  });

  /// Initial state
  const DeviceListState.initial() : this();

  /// Current status
  final DeviceListStatus status;

  /// List of registered devices
  final List<Device> devices;

  /// List of discovered devices for pairing
  final List<DiscoveredDevice> discoveredDevices;

  /// Error message if any
  final String? errorMessage;

  /// Whether currently scanning for devices
  final bool isScanning;

  /// Filter by device type
  final DeviceType? filterType;

  /// Filter by device status
  final DeviceStatus? filterStatus;

  /// Filtered devices
  List<Device> get filteredDevices {
    var result = List<Device>.from(devices);

    if (filterType != null) {
      result = result.where((d) => d.type == filterType).toList();
    }

    if (filterStatus != null) {
      result = result.where((d) => d.status == filterStatus).toList();
    }

    return result;
  }

  /// Online devices
  List<Device> get onlineDevices =>
      devices.where((d) => d.status == DeviceStatus.online).toList();

  /// Offline devices
  List<Device> get offlineDevices =>
      devices.where((d) => d.status == DeviceStatus.offline).toList();

  /// Active devices (currently running)
  List<Device> get activeDevices => devices.where((d) => d.isActive).toList();

  /// Creates a copy with modified fields
  DeviceListState copyWith({
    DeviceListStatus? status,
    List<Device>? devices,
    List<DiscoveredDevice>? discoveredDevices,
    String? errorMessage,
    bool? isScanning,
    DeviceType? filterType,
    DeviceStatus? filterStatus,
    bool clearFilters = false,
  }) {
    return DeviceListState(
      status: status ?? this.status,
      devices: devices ?? this.devices,
      discoveredDevices: discoveredDevices ?? this.discoveredDevices,
      errorMessage: errorMessage,
      isScanning: isScanning ?? this.isScanning,
      filterType: clearFilters ? null : filterType ?? this.filterType,
      filterStatus: clearFilters ? null : filterStatus ?? this.filterStatus,
    );
  }

  @override
  List<Object?> get props => [
        status,
        devices,
        discoveredDevices,
        errorMessage,
        isScanning,
        filterType,
        filterStatus,
      ];
}
