import 'package:equatable/equatable.dart';

/// Represents a smart kitchen device
class Device extends Equatable {
  /// Creates a Device
  const Device({
    required this.id,
    required this.name,
    required this.type,
    required this.status,
    this.model,
    this.manufacturer,
    this.firmwareVersion,
    this.serialNumber,
    this.iconUrl,
    this.lastConnected,
    this.addedAt,
    this.settings = const {},
    this.currentState,
    this.capabilities = const [],
  });

  /// Unique identifier
  final String id;

  /// Device display name
  final String name;

  /// Type of device
  final DeviceType type;

  /// Connection status
  final DeviceStatus status;

  /// Device model name
  final String? model;

  /// Device manufacturer
  final String? manufacturer;

  /// Current firmware version
  final String? firmwareVersion;

  /// Device serial number
  final String? serialNumber;

  /// Icon URL for the device
  final String? iconUrl;

  /// Last time device was connected
  final DateTime? lastConnected;

  /// When the device was added
  final DateTime? addedAt;

  /// Device-specific settings
  final Map<String, dynamic> settings;

  /// Current state of the device (temperature, mode, etc.)
  final DeviceState? currentState;

  /// Device capabilities
  final List<DeviceCapability> capabilities;

  /// Whether the device is currently online
  bool get isOnline => status == DeviceStatus.online;

  /// Whether the device is currently active (running a task)
  bool get isActive => currentState?.isActive ?? false;

  /// Whether the device supports temperature control
  bool get supportsTemperature =>
      capabilities.contains(DeviceCapability.temperatureControl);

  /// Whether the device supports timer
  bool get supportsTimer => capabilities.contains(DeviceCapability.timer);

  /// Creates a copy with modified fields
  Device copyWith({
    String? id,
    String? name,
    DeviceType? type,
    DeviceStatus? status,
    String? model,
    String? manufacturer,
    String? firmwareVersion,
    String? serialNumber,
    String? iconUrl,
    DateTime? lastConnected,
    DateTime? addedAt,
    Map<String, dynamic>? settings,
    DeviceState? currentState,
    List<DeviceCapability>? capabilities,
  }) {
    return Device(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      status: status ?? this.status,
      model: model ?? this.model,
      manufacturer: manufacturer ?? this.manufacturer,
      firmwareVersion: firmwareVersion ?? this.firmwareVersion,
      serialNumber: serialNumber ?? this.serialNumber,
      iconUrl: iconUrl ?? this.iconUrl,
      lastConnected: lastConnected ?? this.lastConnected,
      addedAt: addedAt ?? this.addedAt,
      settings: settings ?? this.settings,
      currentState: currentState ?? this.currentState,
      capabilities: capabilities ?? this.capabilities,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        type,
        status,
        model,
        manufacturer,
        firmwareVersion,
        serialNumber,
        iconUrl,
        lastConnected,
        addedAt,
        settings,
        currentState,
        capabilities,
      ];
}

/// Types of smart kitchen devices
enum DeviceType {
  /// Smart oven
  oven,

  /// Smart cooktop/stove
  cooktop,

  /// Smart refrigerator
  refrigerator,

  /// Smart dishwasher
  dishwasher,

  /// Coffee maker
  coffeeMaker,

  /// Smart blender
  blender,

  /// Sous vide cooker
  sousVide,

  /// Instant pot / pressure cooker
  pressureCooker,

  /// Air fryer
  airFryer,

  /// Smart scale
  scale,

  /// Thermometer / temperature probe
  thermometer,

  /// Exhaust hood
  hood,

  /// Other device type
  other;

  /// Display name for the device type
  String get displayName {
    return switch (this) {
      DeviceType.oven => 'Oven',
      DeviceType.cooktop => 'Cooktop',
      DeviceType.refrigerator => 'Refrigerator',
      DeviceType.dishwasher => 'Dishwasher',
      DeviceType.coffeeMaker => 'Coffee Maker',
      DeviceType.blender => 'Blender',
      DeviceType.sousVide => 'Sous Vide',
      DeviceType.pressureCooker => 'Pressure Cooker',
      DeviceType.airFryer => 'Air Fryer',
      DeviceType.scale => 'Smart Scale',
      DeviceType.thermometer => 'Thermometer',
      DeviceType.hood => 'Exhaust Hood',
      DeviceType.other => 'Other',
    };
  }

  /// Icon name for the device type
  String get iconName {
    return switch (this) {
      DeviceType.oven => 'oven',
      DeviceType.cooktop => 'cooktop',
      DeviceType.refrigerator => 'refrigerator',
      DeviceType.dishwasher => 'dishwasher',
      DeviceType.coffeeMaker => 'coffee',
      DeviceType.blender => 'blender',
      DeviceType.sousVide => 'sous_vide',
      DeviceType.pressureCooker => 'pressure_cooker',
      DeviceType.airFryer => 'air_fryer',
      DeviceType.scale => 'scale',
      DeviceType.thermometer => 'thermometer',
      DeviceType.hood => 'hood',
      DeviceType.other => 'device',
    };
  }
}

/// Device connection status
enum DeviceStatus {
  /// Device is online and ready
  online,

  /// Device is offline
  offline,

  /// Device is connecting
  connecting,

  /// Device has an error
  error,

  /// Device is in pairing mode
  pairing,

  /// Device firmware is updating
  updating;

  /// Display name for the status
  String get displayName {
    return switch (this) {
      DeviceStatus.online => 'Online',
      DeviceStatus.offline => 'Offline',
      DeviceStatus.connecting => 'Connecting',
      DeviceStatus.error => 'Error',
      DeviceStatus.pairing => 'Pairing',
      DeviceStatus.updating => 'Updating',
    };
  }

  /// Whether the device is available for commands
  bool get isAvailable => this == online;
}

/// Device capabilities
enum DeviceCapability {
  /// Can control temperature
  temperatureControl,

  /// Has timer functionality
  timer,

  /// Can set cooking mode
  cookingMode,

  /// Has preset programs
  presets,

  /// Supports remote start
  remoteStart,

  /// Supports scheduling
  scheduling,

  /// Has weight measurement
  weight,

  /// Has notification support
  notifications,

  /// Supports voice control
  voiceControl,

  /// Has recipe integration
  recipeIntegration,

  /// Supports firmware updates
  firmwareUpdate,

  /// Has energy monitoring
  energyMonitoring,

  /// Supports multi-zone cooking
  multiZone,

  /// Has steam cooking
  steam,

  /// Has convection mode
  convection,
}

/// Current state of a device
class DeviceState extends Equatable {
  /// Creates a DeviceState
  const DeviceState({
    this.isActive = false,
    this.currentTemperature,
    this.targetTemperature,
    this.currentMode,
    this.timerRemaining,
    this.timerTotal,
    this.progress,
    this.errorMessage,
    this.customData = const {},
  });

  /// Whether the device is currently active/running
  final bool isActive;

  /// Current temperature (for applicable devices)
  final double? currentTemperature;

  /// Target temperature
  final double? targetTemperature;

  /// Current cooking/operating mode
  final String? currentMode;

  /// Remaining time on timer (seconds)
  final int? timerRemaining;

  /// Total timer duration (seconds)
  final int? timerTotal;

  /// Progress percentage (0-100)
  final double? progress;

  /// Error message if any
  final String? errorMessage;

  /// Custom device-specific data
  final Map<String, dynamic> customData;

  /// Whether there's an error
  bool get hasError => errorMessage != null;

  /// Formatted remaining time
  String get formattedRemainingTime {
    if (timerRemaining == null) return '';
    final minutes = timerRemaining! ~/ 60;
    final seconds = timerRemaining! % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  /// Timer progress (0-1)
  double? get timerProgress {
    if (timerRemaining == null || timerTotal == null || timerTotal == 0) {
      return null;
    }
    return 1 - (timerRemaining! / timerTotal!);
  }

  /// Creates a copy with modified fields
  DeviceState copyWith({
    bool? isActive,
    double? currentTemperature,
    double? targetTemperature,
    String? currentMode,
    int? timerRemaining,
    int? timerTotal,
    double? progress,
    String? errorMessage,
    Map<String, dynamic>? customData,
  }) {
    return DeviceState(
      isActive: isActive ?? this.isActive,
      currentTemperature: currentTemperature ?? this.currentTemperature,
      targetTemperature: targetTemperature ?? this.targetTemperature,
      currentMode: currentMode ?? this.currentMode,
      timerRemaining: timerRemaining ?? this.timerRemaining,
      timerTotal: timerTotal ?? this.timerTotal,
      progress: progress ?? this.progress,
      errorMessage: errorMessage ?? this.errorMessage,
      customData: customData ?? this.customData,
    );
  }

  @override
  List<Object?> get props => [
        isActive,
        currentTemperature,
        targetTemperature,
        currentMode,
        timerRemaining,
        timerTotal,
        progress,
        errorMessage,
        customData,
      ];
}
