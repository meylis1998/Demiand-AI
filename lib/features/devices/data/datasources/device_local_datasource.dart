import 'dart:convert';

import 'package:demiand_ai/features/devices/data/models/device_model.dart';
import 'package:hive/hive.dart';

/// Local data source interface for devices
abstract class DeviceLocalDataSource {
  /// Gets all cached devices
  Future<List<DeviceModel>> getCachedDevices();

  /// Gets a cached device by ID
  Future<DeviceModel?> getCachedDevice(String deviceId);

  /// Caches a list of devices
  Future<void> cacheDevices(List<DeviceModel> devices);

  /// Caches a single device
  Future<void> cacheDevice(DeviceModel device);

  /// Removes a device from cache
  Future<void> removeDevice(String deviceId);

  /// Clears all cached devices
  Future<void> clearCache();

  /// Updates device state in cache
  Future<void> updateDeviceState(String deviceId, Map<String, dynamic> state);
}

/// Implementation of DeviceLocalDataSource using Hive
class DeviceLocalDataSourceImpl implements DeviceLocalDataSource {
  static const _boxName = 'devices_cache';
  static const _devicesKey = 'devices';

  Future<Box<String>> _openBox() async {
    return Hive.openBox<String>(_boxName);
  }

  @override
  Future<List<DeviceModel>> getCachedDevices() async {
    final box = await _openBox();
    final devicesJson = box.get(_devicesKey);

    if (devicesJson == null) return [];

    final List<dynamic> devicesList = jsonDecode(devicesJson) as List<dynamic>;
    return devicesList
        .map((e) => DeviceModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<DeviceModel?> getCachedDevice(String deviceId) async {
    final devices = await getCachedDevices();
    try {
      return devices.firstWhere((d) => d.id == deviceId);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> cacheDevices(List<DeviceModel> devices) async {
    final box = await _openBox();
    final devicesJson = jsonEncode(devices.map((d) => d.toJson()).toList());
    await box.put(_devicesKey, devicesJson);
  }

  @override
  Future<void> cacheDevice(DeviceModel device) async {
    final devices = await getCachedDevices();
    final index = devices.indexWhere((d) => d.id == device.id);

    if (index >= 0) {
      devices[index] = device;
    } else {
      devices.add(device);
    }

    await cacheDevices(devices);
  }

  @override
  Future<void> removeDevice(String deviceId) async {
    final devices = await getCachedDevices();
    devices.removeWhere((d) => d.id == deviceId);
    await cacheDevices(devices);
  }

  @override
  Future<void> clearCache() async {
    final box = await _openBox();
    await box.clear();
  }

  @override
  Future<void> updateDeviceState(
    String deviceId,
    Map<String, dynamic> state,
  ) async {
    final device = await getCachedDevice(deviceId);
    if (device == null) return;

    final currentJson = device.toJson();
    currentJson['currentState'] = state;

    final updatedDevice = DeviceModel.fromJson(currentJson);
    await cacheDevice(updatedDevice);
  }
}
