# Module 4: IoT Device Control

## Overview

The IoT Device Control module enables users to remotely manage their DEMIAND WiFi-enabled air fryers through the mobile application. This module communicates with devices over the local network (2.4GHz WiFi) and provides real-time monitoring, program selection, temperature/time control, and cooking notifications.

> "Управляйте готовкой из любой комнаты, не отрываясь от дел"

---

## 1. Feature Requirements

### 1.1 Functional Requirements

| ID | Feature | Description | Priority |
|----|---------|-------------|----------|
| IOT-001 | Device discovery | Scan for DEMIAND devices on network | Must Have |
| IOT-002 | Device pairing | Connect device to WiFi network | Must Have |
| IOT-003 | Program selection | Choose cooking program | Must Have |
| IOT-004 | Temperature control | Set target temperature | Must Have |
| IOT-005 | Time control | Set cooking duration | Must Have |
| IOT-006 | Start/pause/stop | Control cooking process | Must Have |
| IOT-007 | Real-time monitoring | Show current status | Must Have |
| IOT-008 | Completion notifications | Alert when cooking done | Must Have |
| IOT-009 | Multiple device support | Manage multiple air fryers | Should Have |
| IOT-010 | Cooking history sync | Log cooking sessions | Should Have |
| IOT-011 | Scheduled cooking | Delayed start | Nice to Have |
| IOT-012 | Voice control integration | Siri/Google Assistant | Future |

### 1.2 Supported Devices

| Model | Article | WiFi | Programs | Temp Range | Time Range |
|-------|---------|------|----------|------------|------------|
| TISON | DK-141 | ✅ | 16 | 30-200°C | 1min-12h |
| WAISON | DK-1800/WiFi | ✅ | 12 | 30-200°C | 1min-12h |

### 1.3 Non-Functional Requirements

| ID | Requirement | Metric |
|----|-------------|--------|
| IOT-NFR-001 | Device discovery time | < 10 seconds |
| IOT-NFR-002 | Command response time | < 500ms |
| IOT-NFR-003 | Status update frequency | Every 1 second during cooking |
| IOT-NFR-004 | Connection stability | Auto-reconnect within 5s |
| IOT-NFR-005 | Offline resilience | Queue commands when offline |
| IOT-NFR-006 | Network requirement | 2.4GHz WiFi only |

---

## 2. System Architecture

### 2.1 Communication Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                        Flutter Application                       │
├─────────────────────────────────────────────────────────────────┤
│  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐  │
│  │  Device Control │  │  Device List    │  │  Notifications  │  │
│  │     Screen      │  │    Screen       │  │    Service      │  │
│  └────────┬────────┘  └────────┬────────┘  └────────┬────────┘  │
│           │                    │                     │           │
│  ┌────────┴────────────────────┴─────────────────────┴────────┐  │
│  │                    Device Control BLoC                      │  │
│  └────────────────────────────┬────────────────────────────────┘  │
│                               │                                  │
│  ┌────────────────────────────┴────────────────────────────────┐  │
│  │                    Device Repository                         │  │
│  │  ┌─────────────┐  ┌─────────────┐  ┌─────────────────────┐  │  │
│  │  │   Local     │  │   Cloud     │  │   Mock (Testing)    │  │  │
│  │  │   Client    │  │   Client    │  │   Client            │  │  │
│  │  └──────┬──────┘  └──────┬──────┘  └─────────────────────┘  │  │
│  └─────────┼────────────────┼───────────────────────────────────┘  │
└────────────┼────────────────┼────────────────────────────────────┘
             │                │
             ▼                ▼
    ┌────────────────┐  ┌────────────────┐
    │   Local WiFi   │  │  DEMIAND Cloud │
    │   (UDP/TCP)    │  │    (HTTPS)     │
    └───────┬────────┘  └───────┬────────┘
            │                   │
            ▼                   ▼
    ┌────────────────────────────────────┐
    │         DEMIAND Air Fryer          │
    │         (ESP WiFi Module)          │
    └────────────────────────────────────┘
```

### 2.2 Protocol Layer (Based on Tuya-like Protocol)

```dart
/// Device communication protocol
/// DEMIAND likely uses Tuya-based WiFi modules
class DeviceProtocol {
  // Message structure:
  // [Header(4)] [Version(1)] [Command(1)] [Length(2)] [Data(N)] [CRC(2)]

  static const int headerMagic = 0x000055AA;
  static const int protocolVersion = 0x03;

  // Command codes
  static const int cmdHeartbeat = 0x00;
  static const int cmdGetStatus = 0x01;
  static const int cmdSetProperty = 0x02;
  static const int cmdGetProperty = 0x03;
  static const int cmdControl = 0x04;
  static const int cmdNotify = 0x05;
}

/// Data Point IDs (DPIDs) for air fryer properties
enum DeviceDataPoint {
  power(1, 'bool'),              // On/Off
  temperature(2, 'int'),         // Target temp
  currentTemp(3, 'int'),         // Current temp
  time(4, 'int'),                // Target time (seconds)
  remainingTime(5, 'int'),       // Remaining time (seconds)
  program(6, 'enum'),            // Cooking program
  status(7, 'enum'),             // Device status
  heatingMode(8, 'enum'),        // Top/bottom/both
  keepWarm(9, 'bool'),           // Keep warm after cooking
  delayStart(10, 'int'),         // Delayed start (minutes)
  errorCode(11, 'int'),          // Error code if any
  firmwareVersion(12, 'string'); // FW version

  final int id;
  final String type;
  const DeviceDataPoint(this.id, this.type);
}
```

---

## 3. Data Models

### 3.1 Device Entity

```dart
/// Represents a paired DEMIAND smart device
class SmartDevice {
  final String id;                    // Unique device ID
  final String localKey;              // Encryption key (for local control)
  final String name;                  // User-assigned name
  final DeviceModel model;            // Device model info
  final DeviceConnectionInfo connection;
  final DateTime pairedAt;
  final DateTime? lastSeenAt;

  const SmartDevice({
    required this.id,
    required this.localKey,
    required this.name,
    required this.model,
    required this.connection,
    required this.pairedAt,
    this.lastSeenAt,
  });
}

/// Device model specifications
class DeviceModel {
  final String modelId;               // e.g., "DK-141"
  final String modelName;             // e.g., "TISON"
  final String series;                // e.g., "Premium"
  final String imageUrl;
  final DeviceCapabilities capabilities;

  const DeviceModel({
    required this.modelId,
    required this.modelName,
    required this.series,
    required this.imageUrl,
    required this.capabilities,
  });
}

/// Device capability specifications
class DeviceCapabilities {
  final int minTemperature;           // Celsius
  final int maxTemperature;
  final int temperatureStep;          // Usually 1 or 5
  final int minTime;                  // Seconds
  final int maxTime;
  final int timeStep;                 // Usually 60
  final List<CookingProgram> programs;
  final List<HeatingMode> heatingModes;
  final bool hasDelayStart;
  final bool hasKeepWarm;
  final bool hasDualHeating;          // Top + bottom

  const DeviceCapabilities({
    this.minTemperature = 30,
    this.maxTemperature = 200,
    this.temperatureStep = 1,
    this.minTime = 60,
    this.maxTime = 43200,             // 12 hours
    this.timeStep = 60,
    required this.programs,
    required this.heatingModes,
    this.hasDelayStart = false,
    this.hasKeepWarm = true,
    this.hasDualHeating = true,
  });
}

/// Device connection information
class DeviceConnectionInfo {
  final String? localIp;              // IP on local network
  final int localPort;                // Usually 6668
  final String? cloudId;              // Cloud registration ID
  final bool isOnline;
  final ConnectionType connectionType;
  final int signalStrength;           // WiFi RSSI

  const DeviceConnectionInfo({
    this.localIp,
    this.localPort = 6668,
    this.cloudId,
    required this.isOnline,
    required this.connectionType,
    this.signalStrength = 0,
  });
}

enum ConnectionType {
  local,        // Direct local network
  cloud,        // Through DEMIAND cloud
  offline,      // Not reachable
}
```

### 3.2 Device State Models

```dart
/// Current state of a device
class DeviceState {
  final String deviceId;
  final DeviceStatus status;
  final CookingSession? activeSession;
  final DeviceSettings currentSettings;
  final DeviceHealth health;
  final DateTime lastUpdated;

  const DeviceState({
    required this.deviceId,
    required this.status,
    this.activeSession,
    required this.currentSettings,
    required this.health,
    required this.lastUpdated,
  });

  bool get isCooking => status == DeviceStatus.cooking ||
                        status == DeviceStatus.preheating;
  bool get isIdle => status == DeviceStatus.standby ||
                     status == DeviceStatus.off;
}

/// Device operational status
enum DeviceStatus {
  off('Выключен'),
  standby('Ожидание'),
  preheating('Разогрев'),
  cooking('Готовит'),
  paused('Пауза'),
  keepWarm('Поддержание тепла'),
  finished('Готово'),
  delayWaiting('Отложенный старт'),
  error('Ошибка');

  final String displayName;
  const DeviceStatus(this.displayName);
}

/// Active cooking session
class CookingSession {
  final String sessionId;
  final CookingProgram program;
  final int targetTemperature;        // Celsius
  final int currentTemperature;       // Celsius
  final int totalTimeSeconds;
  final int remainingTimeSeconds;
  final HeatingMode heatingMode;
  final bool keepWarmEnabled;
  final DateTime startedAt;
  final String? linkedRecipeId;

  const CookingSession({
    required this.sessionId,
    required this.program,
    required this.targetTemperature,
    required this.currentTemperature,
    required this.totalTimeSeconds,
    required this.remainingTimeSeconds,
    required this.heatingMode,
    this.keepWarmEnabled = false,
    required this.startedAt,
    this.linkedRecipeId,
  });

  double get progress => 1 - (remainingTimeSeconds / totalTimeSeconds);

  String get remainingTimeFormatted {
    final hours = remainingTimeSeconds ~/ 3600;
    final minutes = (remainingTimeSeconds % 3600) ~/ 60;
    final seconds = remainingTimeSeconds % 60;

    if (hours > 0) {
      return '${hours}ч ${minutes}м';
    } else if (minutes > 0) {
      return '${minutes}м ${seconds}с';
    } else {
      return '${seconds}с';
    }
  }

  bool get isPreheating => currentTemperature < targetTemperature - 5;
}

/// Device settings (persistent configuration)
class DeviceSettings {
  final int defaultTemperature;
  final int defaultTime;
  final CookingProgram defaultProgram;
  final HeatingMode defaultHeatingMode;
  final bool soundEnabled;
  final int screenBrightness;         // 0-100
  final TemperatureUnit temperatureUnit;
  final bool autoKeepWarm;
  final int keepWarmDuration;         // Seconds

  const DeviceSettings({
    this.defaultTemperature = 180,
    this.defaultTime = 900,           // 15 minutes
    this.defaultProgram = CookingProgram.custom,
    this.defaultHeatingMode = HeatingMode.both,
    this.soundEnabled = true,
    this.screenBrightness = 80,
    this.temperatureUnit = TemperatureUnit.celsius,
    this.autoKeepWarm = true,
    this.keepWarmDuration = 1800,     // 30 minutes
  });
}

enum TemperatureUnit { celsius, fahrenheit }

/// Device health information
class DeviceHealth {
  final int wifiSignalStrength;       // RSSI in dBm
  final String firmwareVersion;
  final bool updateAvailable;
  final String? latestFirmware;
  final int totalCookingCycles;
  final int operatingHours;
  final DeviceError? activeError;

  const DeviceHealth({
    required this.wifiSignalStrength,
    required this.firmwareVersion,
    this.updateAvailable = false,
    this.latestFirmware,
    this.totalCookingCycles = 0,
    this.operatingHours = 0,
    this.activeError,
  });

  WifiSignalLevel get signalLevel {
    if (wifiSignalStrength > -50) return WifiSignalLevel.excellent;
    if (wifiSignalStrength > -60) return WifiSignalLevel.good;
    if (wifiSignalStrength > -70) return WifiSignalLevel.fair;
    return WifiSignalLevel.weak;
  }
}

enum WifiSignalLevel {
  excellent('Отличный'),
  good('Хороший'),
  fair('Средний'),
  weak('Слабый');

  final String displayName;
  const WifiSignalLevel(this.displayName);
}

/// Device error information
class DeviceError {
  final int code;
  final String message;
  final ErrorSeverity severity;
  final DateTime occurredAt;
  final String? resolution;

  const DeviceError({
    required this.code,
    required this.message,
    required this.severity,
    required this.occurredAt,
    this.resolution,
  });

  static const Map<int, DeviceError> knownErrors = {
    1: DeviceError(
      code: 1,
      message: 'Перегрев',
      severity: ErrorSeverity.critical,
      resolution: 'Дайте устройству остыть и проверьте вентиляцию',
      occurredAt: DateTime(0), // Placeholder
    ),
    2: DeviceError(
      code: 2,
      message: 'Датчик температуры',
      severity: ErrorSeverity.critical,
      resolution: 'Обратитесь в сервисный центр',
      occurredAt: DateTime(0),
    ),
    3: DeviceError(
      code: 3,
      message: 'Нет корзины',
      severity: ErrorSeverity.warning,
      resolution: 'Установите корзину на место',
      occurredAt: DateTime(0),
    ),
    // ... more error codes
  };
}

enum ErrorSeverity {
  info,       // Informational
  warning,    // Can continue cooking
  critical,   // Must stop cooking
}
```

### 3.3 Command Models

```dart
/// Command to control device
sealed class DeviceCommand {
  const DeviceCommand();
}

class StartCookingCommand extends DeviceCommand {
  final CookingProgram program;
  final int temperature;
  final int timeSeconds;
  final HeatingMode heatingMode;
  final bool keepWarm;
  final String? recipeId;             // Link to recipe

  const StartCookingCommand({
    this.program = CookingProgram.custom,
    required this.temperature,
    required this.timeSeconds,
    this.heatingMode = HeatingMode.both,
    this.keepWarm = false,
    this.recipeId,
  });
}

class StopCookingCommand extends DeviceCommand {
  const StopCookingCommand();
}

class PauseCookingCommand extends DeviceCommand {
  const PauseCookingCommand();
}

class ResumeCookingCommand extends DeviceCommand {
  const ResumeCookingCommand();
}

class UpdateSettingsCommand extends DeviceCommand {
  final int? temperature;
  final int? timeSeconds;
  final HeatingMode? heatingMode;
  final bool? keepWarm;

  const UpdateSettingsCommand({
    this.temperature,
    this.timeSeconds,
    this.heatingMode,
    this.keepWarm,
  });
}

class SetDelayStartCommand extends DeviceCommand {
  final int delayMinutes;
  final StartCookingCommand cookingCommand;

  const SetDelayStartCommand({
    required this.delayMinutes,
    required this.cookingCommand,
  });
}

class CancelDelayCommand extends DeviceCommand {
  const CancelDelayCommand();
}

/// Command result
class CommandResult {
  final bool success;
  final String? errorMessage;
  final int? errorCode;
  final Duration latency;

  const CommandResult({
    required this.success,
    this.errorMessage,
    this.errorCode,
    required this.latency,
  });
}
```

### 3.4 Pairing Models

```dart
/// Device pairing state
enum PairingState {
  idle,
  scanning,               // Searching for devices
  deviceFound,            // Device in pairing mode found
  connecting,             // Connecting to device
  configuringWifi,        // Sending WiFi credentials
  waitingForConnection,   // Device connecting to WiFi
  registering,            // Registering with cloud
  completed,              // Pairing successful
  failed,                 // Pairing failed
}

/// Discovered device during pairing
class DiscoveredDevice {
  final String id;
  final String name;                  // Default name
  final String modelId;
  final String? macAddress;
  final bool isInPairingMode;
  final int signalStrength;

  const DiscoveredDevice({
    required this.id,
    required this.name,
    required this.modelId,
    this.macAddress,
    this.isInPairingMode = true,
    this.signalStrength = 0,
  });
}

/// WiFi network for device pairing
class WifiNetwork {
  final String ssid;
  final int signalStrength;
  final WifiSecurityType security;
  final bool is5GHz;                  // Devices only support 2.4GHz

  const WifiNetwork({
    required this.ssid,
    required this.signalStrength,
    required this.security,
    required this.is5GHz,
  });

  bool get isCompatible => !is5GHz;
}

enum WifiSecurityType {
  open,
  wep,
  wpa,
  wpa2,
  wpa3,
}

/// Pairing request
class PairingRequest {
  final DiscoveredDevice device;
  final String wifiSsid;
  final String wifiPassword;
  final String? customName;

  const PairingRequest({
    required this.device,
    required this.wifiSsid,
    required this.wifiPassword,
    this.customName,
  });
}

/// Pairing result
class PairingResult {
  final bool success;
  final SmartDevice? device;
  final PairingError? error;

  const PairingResult({
    required this.success,
    this.device,
    this.error,
  });
}

enum PairingError {
  deviceNotFound('Устройство не найдено'),
  wifiConnectionFailed('Не удалось подключиться к WiFi'),
  invalidPassword('Неверный пароль WiFi'),
  timeout('Превышено время ожидания'),
  cloudRegistrationFailed('Ошибка регистрации'),
  alreadyPaired('Устройство уже добавлено'),
  unsupportedModel('Модель не поддерживается');

  final String message;
  const PairingError(this.message);
}
```

---

## 4. Repository & Service Layer

### 4.1 Device Repository Interface

```dart
/// Abstract interface for device operations
abstract class DeviceRepository {
  // Device Management
  Future<List<SmartDevice>> getPairedDevices();
  Future<SmartDevice?> getDevice(String deviceId);
  Future<void> removeDevice(String deviceId);
  Future<void> renameDevice(String deviceId, String newName);

  // Pairing
  Stream<List<DiscoveredDevice>> scanForDevices();
  Future<List<WifiNetwork>> getAvailableNetworks();
  Future<PairingResult> pairDevice(PairingRequest request);
  Future<void> unpairDevice(String deviceId);

  // State & Control
  Stream<DeviceState> watchDeviceState(String deviceId);
  Future<DeviceState> getDeviceState(String deviceId);
  Future<CommandResult> sendCommand(String deviceId, DeviceCommand command);

  // Settings
  Future<DeviceSettings> getDeviceSettings(String deviceId);
  Future<void> updateDeviceSettings(String deviceId, DeviceSettings settings);

  // History
  Future<List<CookingHistoryEntry>> getCookingHistory(String deviceId);
}
```

### 4.2 Local Device Client

```dart
/// Client for local network device communication
class LocalDeviceClient {
  final Map<String, Socket> _connections = {};
  final Map<String, StreamController<DeviceState>> _stateControllers = {};

  /// Discover devices on local network
  Stream<DiscoveredDevice> discoverDevices() async* {
    // Send UDP broadcast to find devices
    final socket = await RawDatagramSocket.bind(
      InternetAddress.anyIPv4,
      0,
      reuseAddress: true,
    );

    socket.broadcastEnabled = true;

    // Send discovery packet
    final discoveryPacket = _buildDiscoveryPacket();
    socket.send(
      discoveryPacket,
      InternetAddress('255.255.255.255'),
      6667,
    );

    // Listen for responses
    await for (final event in socket.timeout(Duration(seconds: 10))) {
      if (event == RawSocketEvent.read) {
        final datagram = socket.receive();
        if (datagram != null) {
          final device = _parseDiscoveryResponse(datagram.data);
          if (device != null) yield device;
        }
      }
    }

    socket.close();
  }

  /// Connect to device for real-time communication
  Future<void> connect(String deviceId, String ip, String localKey) async {
    if (_connections.containsKey(deviceId)) return;

    final socket = await Socket.connect(ip, 6668);
    _connections[deviceId] = socket;
    _stateControllers[deviceId] = StreamController<DeviceState>.broadcast();

    // Listen for state updates
    socket.listen(
      (data) => _handleDeviceData(deviceId, data, localKey),
      onError: (e) => _handleConnectionError(deviceId, e),
      onDone: () => _handleDisconnection(deviceId),
    );

    // Start heartbeat
    _startHeartbeat(deviceId);

    // Request initial state
    await _sendPacket(deviceId, DeviceProtocol.cmdGetStatus, []);
  }

  /// Send command to device
  Future<CommandResult> sendCommand(
    String deviceId,
    DeviceCommand command,
    String localKey,
  ) async {
    final stopwatch = Stopwatch()..start();

    try {
      final payload = _encodeCommand(command);
      final encrypted = _encrypt(payload, localKey);

      await _sendPacket(deviceId, DeviceProtocol.cmdControl, encrypted);

      // Wait for acknowledgment
      final ack = await _waitForAck(deviceId)
          .timeout(Duration(seconds: 5));

      stopwatch.stop();

      return CommandResult(
        success: ack.success,
        errorCode: ack.errorCode,
        latency: stopwatch.elapsed,
      );
    } catch (e) {
      stopwatch.stop();
      return CommandResult(
        success: false,
        errorMessage: e.toString(),
        latency: stopwatch.elapsed,
      );
    }
  }

  /// Get device state stream
  Stream<DeviceState> watchState(String deviceId) {
    return _stateControllers[deviceId]?.stream ?? Stream.empty();
  }

  /// Disconnect from device
  Future<void> disconnect(String deviceId) async {
    _connections[deviceId]?.close();
    _connections.remove(deviceId);
    await _stateControllers[deviceId]?.close();
    _stateControllers.remove(deviceId);
  }

  void _handleDeviceData(String deviceId, Uint8List data, String localKey) {
    // Decrypt and parse device data
    final decrypted = _decrypt(data, localKey);
    final state = _parseDeviceState(deviceId, decrypted);
    _stateControllers[deviceId]?.add(state);
  }

  Uint8List _encrypt(Uint8List data, String key) {
    // AES-128-ECB encryption (Tuya protocol)
    final keyBytes = utf8.encode(key.substring(0, 16));
    final cipher = AESEngine()
      ..init(true, KeyParameter(Uint8List.fromList(keyBytes)));
    // ... encryption implementation
    return data; // Placeholder
  }

  Uint8List _decrypt(Uint8List data, String key) {
    // AES-128-ECB decryption
    // ... decryption implementation
    return data; // Placeholder
  }
}
```

### 4.3 Mock Device Client (For Testing/Demo)

```dart
/// Mock client that simulates device behavior
class MockDeviceClient implements LocalDeviceClient {
  final Map<String, MockDeviceState> _mockDevices = {};
  final Map<String, StreamController<DeviceState>> _stateControllers = {};
  Timer? _simulationTimer;

  MockDeviceClient() {
    // Create a mock device
    _mockDevices['mock-device-001'] = MockDeviceState(
      deviceId: 'mock-device-001',
      status: DeviceStatus.standby,
      temperature: 25,
      targetTemperature: 180,
      remainingTime: 0,
    );
  }

  @override
  Stream<DiscoveredDevice> discoverDevices() async* {
    await Future.delayed(Duration(seconds: 2));
    yield DiscoveredDevice(
      id: 'mock-device-001',
      name: 'DEMIAND TISON (Demo)',
      modelId: 'DK-141',
      isInPairingMode: true,
      signalStrength: -45,
    );
  }

  @override
  Future<CommandResult> sendCommand(
    String deviceId,
    DeviceCommand command,
    String localKey,
  ) async {
    await Future.delayed(Duration(milliseconds: 200)); // Simulate latency

    final device = _mockDevices[deviceId];
    if (device == null) {
      return CommandResult(
        success: false,
        errorMessage: 'Device not found',
        latency: Duration(milliseconds: 200),
      );
    }

    switch (command) {
      case StartCookingCommand cmd:
        device.status = DeviceStatus.preheating;
        device.targetTemperature = cmd.temperature;
        device.totalTime = cmd.timeSeconds;
        device.remainingTime = cmd.timeSeconds;
        _startCookingSimulation(deviceId);
        break;

      case StopCookingCommand():
        device.status = DeviceStatus.standby;
        device.remainingTime = 0;
        _stopCookingSimulation();
        break;

      case PauseCookingCommand():
        device.status = DeviceStatus.paused;
        _stopCookingSimulation();
        break;

      case ResumeCookingCommand():
        device.status = DeviceStatus.cooking;
        _startCookingSimulation(deviceId);
        break;

      case UpdateSettingsCommand cmd:
        if (cmd.temperature != null) {
          device.targetTemperature = cmd.temperature!;
        }
        if (cmd.timeSeconds != null) {
          device.remainingTime = cmd.timeSeconds!;
          device.totalTime = cmd.timeSeconds!;
        }
        break;
    }

    _emitState(deviceId);

    return CommandResult(
      success: true,
      latency: Duration(milliseconds: 200),
    );
  }

  void _startCookingSimulation(String deviceId) {
    _simulationTimer?.cancel();
    _simulationTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      final device = _mockDevices[deviceId];
      if (device == null || device.status == DeviceStatus.paused) return;

      // Simulate temperature rise during preheating
      if (device.status == DeviceStatus.preheating) {
        device.temperature = min(
          device.temperature + 5,
          device.targetTemperature,
        );
        if (device.temperature >= device.targetTemperature - 5) {
          device.status = DeviceStatus.cooking;
        }
      }

      // Countdown remaining time
      if (device.status == DeviceStatus.cooking) {
        device.remainingTime--;
        if (device.remainingTime <= 0) {
          device.status = DeviceStatus.finished;
          _stopCookingSimulation();
        }
      }

      _emitState(deviceId);
    });
  }

  void _stopCookingSimulation() {
    _simulationTimer?.cancel();
    _simulationTimer = null;
  }

  void _emitState(String deviceId) {
    final device = _mockDevices[deviceId];
    if (device == null) return;

    _stateControllers[deviceId]?.add(DeviceState(
      deviceId: deviceId,
      status: device.status,
      activeSession: device.status.isCooking ? CookingSession(
        sessionId: 'mock-session',
        program: CookingProgram.custom,
        targetTemperature: device.targetTemperature,
        currentTemperature: device.temperature,
        totalTimeSeconds: device.totalTime,
        remainingTimeSeconds: device.remainingTime,
        heatingMode: HeatingMode.both,
        startedAt: DateTime.now(),
      ) : null,
      currentSettings: DeviceSettings(),
      health: DeviceHealth(
        wifiSignalStrength: -45,
        firmwareVersion: '1.0.0-mock',
      ),
      lastUpdated: DateTime.now(),
    ));
  }

  @override
  Stream<DeviceState> watchState(String deviceId) {
    _stateControllers[deviceId] ??= StreamController<DeviceState>.broadcast();
    _emitState(deviceId); // Emit initial state
    return _stateControllers[deviceId]!.stream;
  }
}

class MockDeviceState {
  String deviceId;
  DeviceStatus status;
  int temperature;
  int targetTemperature;
  int totalTime;
  int remainingTime;

  MockDeviceState({
    required this.deviceId,
    required this.status,
    required this.temperature,
    required this.targetTemperature,
    this.totalTime = 0,
    this.remainingTime = 0,
  });
}
```

---

## 5. State Management (BLoC)

### 5.1 Device List BLoC

```dart
// Events
abstract class DeviceListEvent {}

class LoadDevices extends DeviceListEvent {}

class RefreshDevices extends DeviceListEvent {}

class RemoveDevice extends DeviceListEvent {
  final String deviceId;
  RemoveDevice(this.deviceId);
}

class RenameDevice extends DeviceListEvent {
  final String deviceId;
  final String newName;
  RenameDevice(this.deviceId, this.newName);
}

// States
abstract class DeviceListState {}

class DeviceListInitial extends DeviceListState {}

class DeviceListLoading extends DeviceListState {}

class DeviceListLoaded extends DeviceListState {
  final List<SmartDevice> devices;
  final Map<String, DeviceState> deviceStates;

  DeviceListLoaded({
    required this.devices,
    this.deviceStates = const {},
  });

  DeviceListLoaded copyWith({
    List<SmartDevice>? devices,
    Map<String, DeviceState>? deviceStates,
  }) {
    return DeviceListLoaded(
      devices: devices ?? this.devices,
      deviceStates: deviceStates ?? this.deviceStates,
    );
  }
}

class DeviceListError extends DeviceListState {
  final String message;
  DeviceListError(this.message);
}

// BLoC
class DeviceListBloc extends Bloc<DeviceListEvent, DeviceListState> {
  final DeviceRepository _repository;
  final Map<String, StreamSubscription<DeviceState>> _stateSubscriptions = {};

  DeviceListBloc(this._repository) : super(DeviceListInitial()) {
    on<LoadDevices>(_onLoadDevices);
    on<RefreshDevices>(_onRefreshDevices);
    on<RemoveDevice>(_onRemoveDevice);
    on<RenameDevice>(_onRenameDevice);
  }

  Future<void> _onLoadDevices(
    LoadDevices event,
    Emitter<DeviceListState> emit,
  ) async {
    emit(DeviceListLoading());

    try {
      final devices = await _repository.getPairedDevices();
      emit(DeviceListLoaded(devices: devices));

      // Subscribe to state updates for each device
      for (final device in devices) {
        _subscribeToDeviceState(device.id);
      }
    } catch (e) {
      emit(DeviceListError(e.toString()));
    }
  }

  void _subscribeToDeviceState(String deviceId) {
    _stateSubscriptions[deviceId]?.cancel();
    _stateSubscriptions[deviceId] = _repository
        .watchDeviceState(deviceId)
        .listen((deviceState) {
      final currentState = state;
      if (currentState is DeviceListLoaded) {
        emit(currentState.copyWith(
          deviceStates: {
            ...currentState.deviceStates,
            deviceId: deviceState,
          },
        ));
      }
    });
  }

  @override
  Future<void> close() {
    for (final subscription in _stateSubscriptions.values) {
      subscription.cancel();
    }
    return super.close();
  }
}
```

### 5.2 Device Control BLoC

```dart
// Events
abstract class DeviceControlEvent {}

class ConnectToDevice extends DeviceControlEvent {
  final String deviceId;
  ConnectToDevice(this.deviceId);
}

class DisconnectFromDevice extends DeviceControlEvent {}

class StartCooking extends DeviceControlEvent {
  final StartCookingCommand command;
  StartCooking(this.command);
}

class StopCooking extends DeviceControlEvent {}

class PauseCooking extends DeviceControlEvent {}

class ResumeCooking extends DeviceControlEvent {}

class UpdateCookingSettings extends DeviceControlEvent {
  final UpdateSettingsCommand command;
  UpdateCookingSettings(this.command);
}

class SetProgram extends DeviceControlEvent {
  final CookingProgram program;
  SetProgram(this.program);
}

class SetTemperature extends DeviceControlEvent {
  final int temperature;
  SetTemperature(this.temperature);
}

class SetTime extends DeviceControlEvent {
  final int seconds;
  SetTime(this.seconds);
}

class _DeviceStateUpdated extends DeviceControlEvent {
  final DeviceState state;
  _DeviceStateUpdated(this.state);
}

// States
abstract class DeviceControlState {}

class DeviceControlInitial extends DeviceControlState {}

class DeviceControlConnecting extends DeviceControlState {}

class DeviceControlConnected extends DeviceControlState {
  final SmartDevice device;
  final DeviceState deviceState;
  final bool isCommandPending;

  DeviceControlConnected({
    required this.device,
    required this.deviceState,
    this.isCommandPending = false,
  });

  DeviceControlConnected copyWith({
    SmartDevice? device,
    DeviceState? deviceState,
    bool? isCommandPending,
  }) {
    return DeviceControlConnected(
      device: device ?? this.device,
      deviceState: deviceState ?? this.deviceState,
      isCommandPending: isCommandPending ?? this.isCommandPending,
    );
  }
}

class DeviceControlDisconnected extends DeviceControlState {
  final String? reason;
  DeviceControlDisconnected({this.reason});
}

class DeviceControlError extends DeviceControlState {
  final String message;
  final bool canRetry;
  DeviceControlError(this.message, {this.canRetry = true});
}

// BLoC
class DeviceControlBloc extends Bloc<DeviceControlEvent, DeviceControlState> {
  final DeviceRepository _repository;
  final NotificationService _notificationService;
  StreamSubscription<DeviceState>? _stateSubscription;

  DeviceControlBloc({
    required DeviceRepository repository,
    required NotificationService notificationService,
  }) : _repository = repository,
       _notificationService = notificationService,
       super(DeviceControlInitial()) {
    on<ConnectToDevice>(_onConnect);
    on<DisconnectFromDevice>(_onDisconnect);
    on<StartCooking>(_onStartCooking);
    on<StopCooking>(_onStopCooking);
    on<PauseCooking>(_onPauseCooking);
    on<ResumeCooking>(_onResumeCooking);
    on<UpdateCookingSettings>(_onUpdateSettings);
    on<SetProgram>(_onSetProgram);
    on<SetTemperature>(_onSetTemperature);
    on<SetTime>(_onSetTime);
    on<_DeviceStateUpdated>(_onStateUpdated);
  }

  Future<void> _onConnect(
    ConnectToDevice event,
    Emitter<DeviceControlState> emit,
  ) async {
    emit(DeviceControlConnecting());

    try {
      final device = await _repository.getDevice(event.deviceId);
      if (device == null) {
        emit(DeviceControlError('Устройство не найдено', canRetry: false));
        return;
      }

      final initialState = await _repository.getDeviceState(event.deviceId);

      emit(DeviceControlConnected(
        device: device,
        deviceState: initialState,
      ));

      // Subscribe to state updates
      _stateSubscription?.cancel();
      _stateSubscription = _repository
          .watchDeviceState(event.deviceId)
          .listen((state) => add(_DeviceStateUpdated(state)));
    } catch (e) {
      emit(DeviceControlError(e.toString()));
    }
  }

  Future<void> _onStartCooking(
    StartCooking event,
    Emitter<DeviceControlState> emit,
  ) async {
    final currentState = state;
    if (currentState is! DeviceControlConnected) return;

    emit(currentState.copyWith(isCommandPending: true));

    final result = await _repository.sendCommand(
      currentState.device.id,
      event.command,
    );

    if (!result.success) {
      emit(DeviceControlError(
        result.errorMessage ?? 'Не удалось запустить готовку',
      ));
      return;
    }

    // Schedule notification for when cooking completes
    if (event.command.timeSeconds > 0) {
      _notificationService.scheduleCookingComplete(
        deviceName: currentState.device.name,
        delay: Duration(seconds: event.command.timeSeconds),
      );
    }
  }

  void _onStateUpdated(
    _DeviceStateUpdated event,
    Emitter<DeviceControlState> emit,
  ) {
    final currentState = state;
    if (currentState is! DeviceControlConnected) return;

    // Check for cooking completion
    if (event.state.status == DeviceStatus.finished &&
        currentState.deviceState.status == DeviceStatus.cooking) {
      _notificationService.showCookingComplete(
        deviceName: currentState.device.name,
      );
    }

    emit(currentState.copyWith(
      deviceState: event.state,
      isCommandPending: false,
    ));
  }

  @override
  Future<void> close() {
    _stateSubscription?.cancel();
    return super.close();
  }
}
```

### 5.3 Device Pairing BLoC

```dart
// Events
abstract class DevicePairingEvent {}

class StartScanning extends DevicePairingEvent {}

class StopScanning extends DevicePairingEvent {}

class SelectDevice extends DevicePairingEvent {
  final DiscoveredDevice device;
  SelectDevice(this.device);
}

class ScanWifiNetworks extends DevicePairingEvent {}

class SelectWifiNetwork extends DevicePairingEvent {
  final WifiNetwork network;
  final String password;
  SelectWifiNetwork(this.network, this.password);
}

class SetDeviceName extends DevicePairingEvent {
  final String name;
  SetDeviceName(this.name);
}

class StartPairing extends DevicePairingEvent {}

class CancelPairing extends DevicePairingEvent {}

// States
class DevicePairingState {
  final PairingState state;
  final List<DiscoveredDevice> discoveredDevices;
  final DiscoveredDevice? selectedDevice;
  final List<WifiNetwork> availableNetworks;
  final WifiNetwork? selectedNetwork;
  final String wifiPassword;
  final String deviceName;
  final String? errorMessage;
  final SmartDevice? pairedDevice;

  const DevicePairingState({
    this.state = PairingState.idle,
    this.discoveredDevices = const [],
    this.selectedDevice,
    this.availableNetworks = const [],
    this.selectedNetwork,
    this.wifiPassword = '',
    this.deviceName = '',
    this.errorMessage,
    this.pairedDevice,
  });

  DevicePairingState copyWith({...});

  bool get canStartPairing =>
      selectedDevice != null &&
      selectedNetwork != null &&
      wifiPassword.isNotEmpty &&
      deviceName.isNotEmpty;
}

// BLoC
class DevicePairingBloc extends Bloc<DevicePairingEvent, DevicePairingState> {
  final DeviceRepository _repository;
  StreamSubscription<List<DiscoveredDevice>>? _scanSubscription;

  DevicePairingBloc(this._repository) : super(const DevicePairingState()) {
    on<StartScanning>(_onStartScanning);
    on<StopScanning>(_onStopScanning);
    on<SelectDevice>(_onSelectDevice);
    on<ScanWifiNetworks>(_onScanWifiNetworks);
    on<SelectWifiNetwork>(_onSelectWifiNetwork);
    on<SetDeviceName>(_onSetDeviceName);
    on<StartPairing>(_onStartPairing);
    on<CancelPairing>(_onCancelPairing);
  }

  Future<void> _onStartScanning(
    StartScanning event,
    Emitter<DevicePairingState> emit,
  ) async {
    emit(state.copyWith(
      state: PairingState.scanning,
      discoveredDevices: [],
    ));

    _scanSubscription?.cancel();
    _scanSubscription = _repository.scanForDevices().listen(
      (devices) {
        emit(state.copyWith(discoveredDevices: devices));
      },
      onError: (e) {
        emit(state.copyWith(
          state: PairingState.failed,
          errorMessage: 'Ошибка сканирования: $e',
        ));
      },
    );
  }

  Future<void> _onStartPairing(
    StartPairing event,
    Emitter<DevicePairingState> emit,
  ) async {
    if (!state.canStartPairing) return;

    emit(state.copyWith(state: PairingState.connecting));

    try {
      emit(state.copyWith(state: PairingState.configuringWifi));

      final result = await _repository.pairDevice(PairingRequest(
        device: state.selectedDevice!,
        wifiSsid: state.selectedNetwork!.ssid,
        wifiPassword: state.wifiPassword,
        customName: state.deviceName,
      ));

      if (result.success) {
        emit(state.copyWith(
          state: PairingState.completed,
          pairedDevice: result.device,
        ));
      } else {
        emit(state.copyWith(
          state: PairingState.failed,
          errorMessage: result.error?.message ?? 'Ошибка сопряжения',
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        state: PairingState.failed,
        errorMessage: e.toString(),
      ));
    }
  }

  @override
  Future<void> close() {
    _scanSubscription?.cancel();
    return super.close();
  }
}
```

---

## 6. UI Components

### 6.1 Screen Structure

```
device_control/
├── pages/
│   ├── device_list_page.dart         # List of paired devices
│   ├── device_control_page.dart      # Main control screen
│   ├── device_pairing_page.dart      # Add new device wizard
│   ├── wifi_setup_page.dart          # WiFi configuration
│   ├── device_settings_page.dart     # Device settings
│   ├── cooking_history_page.dart     # Cooking history
│   └── device_info_page.dart         # Device details
├── widgets/
│   ├── device_card.dart              # Device in list
│   ├── device_status_indicator.dart  # Online/offline/cooking
│   ├── temperature_dial.dart         # Circular temp control
│   ├── time_picker.dart              # Duration selector
│   ├── program_selector.dart         # Program grid
│   ├── cooking_progress.dart         # Progress ring
│   ├── quick_start_button.dart       # Start with defaults
│   ├── control_buttons.dart          # Start/pause/stop
│   ├── heating_mode_toggle.dart      # Top/bottom/both
│   ├── wifi_signal_indicator.dart    # Signal strength
│   └── pairing/
│       ├── scanning_animation.dart   # Searching devices
│       ├── device_found_card.dart    # Found device
│       ├── wifi_network_tile.dart    # WiFi network item
│       └── pairing_progress.dart     # Pairing steps
└── bloc/
    ├── device_list_bloc.dart
    ├── device_control_bloc.dart
    └── device_pairing_bloc.dart
```

### 6.2 Key Widget Specifications

#### Temperature Dial Widget
```dart
/// Circular temperature control dial
class TemperatureDial extends StatefulWidget {
  final int value;
  final int minValue;
  final int maxValue;
  final int step;
  final bool enabled;
  final ValueChanged<int> onChanged;

  // Visual structure:
  //
  //           ╭───────────╮
  //         ╱               ╲
  //        │    ┌─────┐      │
  //        │    │ 180 │      │    <- Current value
  //        │    │  °C │      │
  //        │    └─────┘      │
  //         ╲               ╱
  //           ╰─────────────╯
  //              ▼ Drag arc
  //
  // Features:
  // - Drag around arc to change value
  // - Haptic feedback on step changes
  // - Gradient color based on temperature
  // - Animated value changes

  @override
  State<TemperatureDial> createState() => _TemperatureDialState();
}

class _TemperatureDialState extends State<TemperatureDial>
    with SingleTickerProviderStateMixin {

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanStart: _onPanStart,
      onPanUpdate: _onPanUpdate,
      onPanEnd: _onPanEnd,
      child: CustomPaint(
        size: Size(200, 200),
        painter: TemperatureDialPainter(
          value: widget.value,
          minValue: widget.minValue,
          maxValue: widget.maxValue,
          color: _getTemperatureColor(),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${widget.value}',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text('°C', style: TextStyle(fontSize: 20)),
            ],
          ),
        ),
      ),
    );
  }

  Color _getTemperatureColor() {
    final ratio = (widget.value - widget.minValue) /
                  (widget.maxValue - widget.minValue);
    return Color.lerp(Colors.blue, Colors.red, ratio)!;
  }
}
```

#### Cooking Progress Widget
```dart
/// Circular progress with time and temperature
class CookingProgress extends StatelessWidget {
  final CookingSession session;
  final VoidCallback onPause;
  final VoidCallback onStop;

  // Visual structure:
  //
  //        ╭──────────────────╮
  //      ╱    ┌──────────┐      ╲
  //     │     │  12:45   │       │   <- Remaining time
  //     │     │ осталось │       │
  //     │     │──────────│       │
  //     │     │  178°C   │       │   <- Current temp
  //     │     │ / 180°C  │       │   <- Target temp
  //     │     └──────────┘       │
  //      ╲                      ╱
  //        ╰──────────────────╯
  //            Progress ring
  //
  //     [ ⏸ Пауза ]  [ ⏹ Стоп ]

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 240,
          height: 240,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Progress ring
              CircularProgressIndicator(
                value: session.progress,
                strokeWidth: 12,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation(
                  session.isPreheating ? Colors.orange : Colors.green,
                ),
              ),
              // Center content
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (session.isPreheating)
                    Text('Разогрев', style: TextStyle(color: Colors.orange)),
                  Text(
                    session.remainingTimeFormatted,
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text('осталось'),
                  SizedBox(height: 8),
                  Text(
                    '${session.currentTemperature}°C',
                    style: TextStyle(fontSize: 24),
                  ),
                  Text(
                    '/ ${session.targetTemperature}°C',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton.icon(
              onPressed: onPause,
              icon: Icon(Icons.pause),
              label: Text('Пауза'),
            ),
            SizedBox(width: 16),
            OutlinedButton.icon(
              onPressed: onStop,
              icon: Icon(Icons.stop),
              label: Text('Стоп'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
```

#### Program Selector Widget
```dart
/// Grid of cooking program buttons
class ProgramSelector extends StatelessWidget {
  final CookingProgram? selected;
  final List<CookingProgram> programs;
  final ValueChanged<CookingProgram> onSelected;

  // Visual structure:
  //
  // ┌─────────┬─────────┬─────────┐
  // │   🍗   │   🍟   │   🍕   │
  // │ Курица │Картошка│  Пицца │
  // ├─────────┼─────────┼─────────┤
  // │   🥩   │   🐟   │   🥓   │
  // │  Мясо  │  Рыба  │  Бекон │
  // ├─────────┼─────────┼─────────┤
  // │   🥬   │   🍞   │   🎚️   │
  // │ Овощи  │ Тосты  │ Ручной │
  // └─────────┴─────────┴─────────┘

  static const Map<CookingProgram, String> programIcons = {
    CookingProgram.chicken: '🍗',
    CookingProgram.frenchFries: '🍟',
    CookingProgram.pizza: '🍕',
    CookingProgram.meat: '🥩',
    CookingProgram.fish: '🐟',
    CookingProgram.bacon: '🥓',
    CookingProgram.vegetables: '🥬',
    CookingProgram.toast: '🍞',
    CookingProgram.custom: '🎚️',
    // ... more programs
  };

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 1.2,
      ),
      itemCount: programs.length,
      itemBuilder: (context, index) {
        final program = programs[index];
        final isSelected = program == selected;

        return InkWell(
          onTap: () => onSelected(program),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            decoration: BoxDecoration(
              color: isSelected ? Theme.of(context).primaryColor : Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
              border: isSelected ? null : Border.all(color: Colors.grey[300]!),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  programIcons[program] ?? '🍳',
                  style: TextStyle(fontSize: 28),
                ),
                SizedBox(height: 4),
                Text(
                  program.displayName,
                  style: TextStyle(
                    fontSize: 12,
                    color: isSelected ? Colors.white : Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
```

---

## 7. Notification Service

```dart
/// Service for cooking notifications
class CookingNotificationService {
  final FlutterLocalNotificationsPlugin _notifications;
  final AudioService _audioService;

  CookingNotificationService({
    required FlutterLocalNotificationsPlugin notifications,
    required AudioService audioService,
  }) : _notifications = notifications,
       _audioService = audioService;

  Future<void> init() async {
    await _notifications.initialize(
      InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        ),
      ),
    );
  }

  /// Schedule notification for cooking completion
  Future<void> scheduleCookingComplete({
    required String deviceName,
    required Duration delay,
    String? recipeName,
  }) async {
    final scheduledTime = DateTime.now().add(delay);

    await _notifications.zonedSchedule(
      _generateNotificationId(),
      'Готовка завершена! 🍳',
      recipeName != null
          ? '$recipeName готов на $deviceName'
          : '$deviceName завершил приготовление',
      tz.TZDateTime.from(scheduledTime, tz.local),
      NotificationDetails(
        android: AndroidNotificationDetails(
          'cooking_complete',
          'Готовка завершена',
          channelDescription: 'Уведомления о завершении готовки',
          importance: Importance.high,
          priority: Priority.high,
          sound: RawResourceAndroidNotificationSound('cooking_complete'),
          enableVibration: true,
          vibrationPattern: Int64List.fromList([0, 500, 200, 500]),
        ),
        iOS: DarwinNotificationDetails(
          sound: 'cooking_complete.aiff',
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// Show immediate notification
  Future<void> showCookingComplete({required String deviceName}) async {
    // Play sound
    await _audioService.play('cooking_complete.mp3');

    // Show notification
    await _notifications.show(
      _generateNotificationId(),
      'Готово! 🎉',
      '$deviceName завершил приготовление',
      NotificationDetails(
        android: AndroidNotificationDetails(
          'cooking_complete',
          'Готовка завершена',
          importance: Importance.max,
          priority: Priority.max,
          fullScreenIntent: true,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentSound: true,
        ),
      ),
    );
  }

  /// Show error notification
  Future<void> showDeviceError({
    required String deviceName,
    required DeviceError error,
  }) async {
    await _notifications.show(
      _generateNotificationId(),
      'Ошибка устройства ⚠️',
      '$deviceName: ${error.message}',
      NotificationDetails(
        android: AndroidNotificationDetails(
          'device_error',
          'Ошибки устройства',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }

  /// Cancel scheduled notification
  Future<void> cancelCookingNotification(int id) async {
    await _notifications.cancel(id);
  }

  int _generateNotificationId() {
    return DateTime.now().millisecondsSinceEpoch.remainder(100000);
  }
}
```

---

## 8. Error Handling

### 8.1 Device Errors

```dart
/// Device-specific exceptions
sealed class DeviceException implements Exception {
  String get message;
  String get userMessage;
  bool get canRetry;
}

class DeviceNotFoundError extends DeviceException {
  @override String get message => 'Device not found';
  @override String get userMessage => 'Устройство не найдено';
  @override bool get canRetry => true;
}

class DeviceOfflineError extends DeviceException {
  @override String get message => 'Device offline';
  @override String get userMessage => 'Устройство не в сети';
  @override bool get canRetry => true;
}

class DeviceConnectionError extends DeviceException {
  final String details;
  DeviceConnectionError(this.details);

  @override String get message => 'Connection error: $details';
  @override String get userMessage => 'Ошибка подключения. Проверьте WiFi';
  @override bool get canRetry => true;
}

class CommandTimeoutError extends DeviceException {
  @override String get message => 'Command timeout';
  @override String get userMessage => 'Устройство не отвечает';
  @override bool get canRetry => true;
}

class InvalidCommandError extends DeviceException {
  final String reason;
  InvalidCommandError(this.reason);

  @override String get message => 'Invalid command: $reason';
  @override String get userMessage => 'Недопустимая операция: $reason';
  @override bool get canRetry => false;
}

class DeviceBusyError extends DeviceException {
  @override String get message => 'Device busy';
  @override String get userMessage => 'Устройство занято';
  @override bool get canRetry => true;
}
```

### 8.2 Reconnection Strategy

```dart
/// Automatic reconnection manager
class DeviceReconnectionManager {
  final DeviceRepository _repository;
  final Map<String, int> _retryCount = {};
  final Map<String, Timer> _retryTimers = {};

  static const int maxRetries = 5;
  static const List<Duration> backoffDelays = [
    Duration(seconds: 1),
    Duration(seconds: 2),
    Duration(seconds: 5),
    Duration(seconds: 10),
    Duration(seconds: 30),
  ];

  Future<void> handleDisconnection(String deviceId) async {
    final retries = _retryCount[deviceId] ?? 0;

    if (retries >= maxRetries) {
      _retryCount.remove(deviceId);
      // Emit permanent disconnection event
      return;
    }

    final delay = backoffDelays[min(retries, backoffDelays.length - 1)];

    _retryTimers[deviceId]?.cancel();
    _retryTimers[deviceId] = Timer(delay, () async {
      try {
        await _repository.reconnect(deviceId);
        _retryCount.remove(deviceId);
        _retryTimers.remove(deviceId);
      } catch (e) {
        _retryCount[deviceId] = retries + 1;
        await handleDisconnection(deviceId);
      }
    });
  }

  void cancelReconnection(String deviceId) {
    _retryTimers[deviceId]?.cancel();
    _retryTimers.remove(deviceId);
    _retryCount.remove(deviceId);
  }
}
```

---

## 9. Testing Strategy

### 9.1 Unit Tests

```dart
void main() {
  group('DeviceControlBloc', () {
    late DeviceControlBloc bloc;
    late MockDeviceRepository mockRepository;

    setUp(() {
      mockRepository = MockDeviceRepository();
      bloc = DeviceControlBloc(
        repository: mockRepository,
        notificationService: MockNotificationService(),
      );
    });

    blocTest<DeviceControlBloc, DeviceControlState>(
      'emits [Connecting, Connected] when ConnectToDevice succeeds',
      build: () {
        when(() => mockRepository.getDevice(any()))
            .thenAnswer((_) async => mockDevice);
        when(() => mockRepository.getDeviceState(any()))
            .thenAnswer((_) async => mockDeviceState);
        when(() => mockRepository.watchDeviceState(any()))
            .thenAnswer((_) => Stream.value(mockDeviceState));
        return bloc;
      },
      act: (bloc) => bloc.add(ConnectToDevice('device-123')),
      expect: () => [
        DeviceControlConnecting(),
        isA<DeviceControlConnected>(),
      ],
    );

    blocTest<DeviceControlBloc, DeviceControlState>(
      'sends start command and updates state',
      seed: () => DeviceControlConnected(
        device: mockDevice,
        deviceState: mockDeviceState,
      ),
      build: () {
        when(() => mockRepository.sendCommand(any(), any()))
            .thenAnswer((_) async => CommandResult(
              success: true,
              latency: Duration(milliseconds: 100),
            ));
        return bloc;
      },
      act: (bloc) => bloc.add(StartCooking(StartCookingCommand(
        temperature: 180,
        timeSeconds: 900,
      ))),
      expect: () => [
        isA<DeviceControlConnected>()
            .having((s) => s.isCommandPending, 'pending', true),
      ],
    );
  });

  group('MockDeviceClient', () {
    late MockDeviceClient client;

    setUp(() {
      client = MockDeviceClient();
    });

    test('simulates cooking progression', () async {
      final states = <DeviceState>[];
      client.watchState('mock-device-001').listen(states.add);

      await client.sendCommand(
        'mock-device-001',
        StartCookingCommand(temperature: 180, timeSeconds: 5),
        'key',
      );

      // Wait for simulation to run
      await Future.delayed(Duration(seconds: 7));

      expect(
        states.map((s) => s.status),
        containsAllInOrder([
          DeviceStatus.preheating,
          DeviceStatus.cooking,
          DeviceStatus.finished,
        ]),
      );
    });
  });
}
```

---

## 10. Localization

```dart
abstract class DeviceStrings {
  // Device list
  static const String myDevices = 'Мои устройства';
  static const String addDevice = 'Добавить устройство';
  static const String noDevices = 'Нет подключенных устройств';

  // Device status
  static const String online = 'В сети';
  static const String offline = 'Не в сети';
  static const String cooking = 'Готовит';
  static const String standby = 'Ожидание';
  static const String preheating = 'Разогрев';
  static const String paused = 'Пауза';
  static const String finished = 'Готово';
  static const String error = 'Ошибка';

  // Control
  static const String start = 'Старт';
  static const String pause = 'Пауза';
  static const String resume = 'Продолжить';
  static const String stop = 'Стоп';
  static const String temperature = 'Температура';
  static const String time = 'Время';
  static const String program = 'Программа';
  static const String heatingMode = 'Режим нагрева';
  static const String keepWarm = 'Поддержание тепла';

  // Pairing
  static const String searchingDevices = 'Поиск устройств...';
  static const String deviceFound = 'Устройство найдено';
  static const String selectWifi = 'Выберите сеть WiFi';
  static const String enterPassword = 'Введите пароль';
  static const String deviceName = 'Название устройства';
  static const String connecting = 'Подключение...';
  static const String pairingSuccess = 'Устройство добавлено!';
  static const String pairingFailed = 'Не удалось добавить устройство';
  static const String only24GHz = 'Поддерживается только 2.4 ГГц';

  // Errors
  static const String connectionError = 'Ошибка подключения';
  static const String deviceNotResponding = 'Устройство не отвечает';
  static const String checkWifi = 'Проверьте подключение к WiFi';
  static const String tryAgain = 'Попробовать снова';
}
```

---

**Previous Module:** [03_demigram_social.md](./03_demigram_social.md)
**Next Module:** [05_ecommerce_catalog.md](./05_ecommerce_catalog.md)
