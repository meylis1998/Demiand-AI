import 'package:demiand_ai/features/devices/domain/entities/device.dart';

/// Data model for Device
class DeviceModel extends Device {
  /// Creates a DeviceModel
  const DeviceModel({
    required super.id,
    required super.name,
    required super.type,
    required super.status,
    super.model,
    super.manufacturer,
    super.firmwareVersion,
    super.serialNumber,
    super.iconUrl,
    super.lastConnected,
    super.addedAt,
    super.settings,
    super.currentState,
    super.capabilities,
  });

  /// Creates from JSON
  factory DeviceModel.fromJson(Map<String, dynamic> json) {
    return DeviceModel(
      id: json['id'] as String,
      name: json['name'] as String,
      type: _parseDeviceType(json['type'] as String?),
      status: _parseDeviceStatus(json['status'] as String?),
      model: json['model'] as String?,
      manufacturer: json['manufacturer'] as String?,
      firmwareVersion: json['firmwareVersion'] as String?,
      serialNumber: json['serialNumber'] as String?,
      iconUrl: json['iconUrl'] as String?,
      lastConnected: json['lastConnected'] != null
          ? DateTime.parse(json['lastConnected'] as String)
          : null,
      addedAt: json['addedAt'] != null
          ? DateTime.parse(json['addedAt'] as String)
          : null,
      settings: Map<String, dynamic>.from(json['settings'] as Map? ?? {}),
      currentState: json['currentState'] != null
          ? DeviceStateModel.fromJson(
              json['currentState'] as Map<String, dynamic>,
            )
          : null,
      capabilities: (json['capabilities'] as List<dynamic>?)
              ?.map((e) => _parseDeviceCapability(e as String))
              .whereType<DeviceCapability>()
              .toList() ??
          [],
    );
  }

  /// Creates from entity
  factory DeviceModel.fromEntity(Device entity) {
    return DeviceModel(
      id: entity.id,
      name: entity.name,
      type: entity.type,
      status: entity.status,
      model: entity.model,
      manufacturer: entity.manufacturer,
      firmwareVersion: entity.firmwareVersion,
      serialNumber: entity.serialNumber,
      iconUrl: entity.iconUrl,
      lastConnected: entity.lastConnected,
      addedAt: entity.addedAt,
      settings: entity.settings,
      currentState: entity.currentState,
      capabilities: entity.capabilities,
    );
  }

  /// Converts to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'status': status.name,
      'model': model,
      'manufacturer': manufacturer,
      'firmwareVersion': firmwareVersion,
      'serialNumber': serialNumber,
      'iconUrl': iconUrl,
      'lastConnected': lastConnected?.toIso8601String(),
      'addedAt': addedAt?.toIso8601String(),
      'settings': settings,
      'currentState': currentState != null
          ? DeviceStateModel.fromEntity(currentState!).toJson()
          : null,
      'capabilities': capabilities.map((e) => e.name).toList(),
    };
  }

  static DeviceType _parseDeviceType(String? type) {
    return DeviceType.values.firstWhere(
      (e) => e.name == type,
      orElse: () => DeviceType.other,
    );
  }

  static DeviceStatus _parseDeviceStatus(String? status) {
    return DeviceStatus.values.firstWhere(
      (e) => e.name == status,
      orElse: () => DeviceStatus.offline,
    );
  }

  static DeviceCapability? _parseDeviceCapability(String capability) {
    try {
      return DeviceCapability.values.firstWhere(
        (e) => e.name == capability,
      );
    } catch (_) {
      return null;
    }
  }
}

/// Data model for DeviceState
class DeviceStateModel extends DeviceState {
  /// Creates a DeviceStateModel
  const DeviceStateModel({
    super.isActive,
    super.currentTemperature,
    super.targetTemperature,
    super.currentMode,
    super.timerRemaining,
    super.timerTotal,
    super.progress,
    super.errorMessage,
    super.customData,
  });

  /// Creates from JSON
  factory DeviceStateModel.fromJson(Map<String, dynamic> json) {
    return DeviceStateModel(
      isActive: json['isActive'] as bool? ?? false,
      currentTemperature: (json['currentTemperature'] as num?)?.toDouble(),
      targetTemperature: (json['targetTemperature'] as num?)?.toDouble(),
      currentMode: json['currentMode'] as String?,
      timerRemaining: json['timerRemaining'] as int?,
      timerTotal: json['timerTotal'] as int?,
      progress: (json['progress'] as num?)?.toDouble(),
      errorMessage: json['errorMessage'] as String?,
      customData: Map<String, dynamic>.from(json['customData'] as Map? ?? {}),
    );
  }

  /// Creates from entity
  factory DeviceStateModel.fromEntity(DeviceState entity) {
    return DeviceStateModel(
      isActive: entity.isActive,
      currentTemperature: entity.currentTemperature,
      targetTemperature: entity.targetTemperature,
      currentMode: entity.currentMode,
      timerRemaining: entity.timerRemaining,
      timerTotal: entity.timerTotal,
      progress: entity.progress,
      errorMessage: entity.errorMessage,
      customData: entity.customData,
    );
  }

  /// Converts to JSON
  Map<String, dynamic> toJson() {
    return {
      'isActive': isActive,
      'currentTemperature': currentTemperature,
      'targetTemperature': targetTemperature,
      'currentMode': currentMode,
      'timerRemaining': timerRemaining,
      'timerTotal': timerTotal,
      'progress': progress,
      'errorMessage': errorMessage,
      'customData': customData,
    };
  }
}
