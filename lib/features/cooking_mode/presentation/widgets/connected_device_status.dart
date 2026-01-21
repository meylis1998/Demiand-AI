import 'package:demiand_ai/features/cooking_mode/domain/entities/cooking_session.dart';
import 'package:demiand_ai/features/devices/domain/entities/device.dart';
import 'package:flutter/material.dart';

/// Widget showing connected device status during cooking
class ConnectedDeviceStatus extends StatelessWidget {
  /// Creates a ConnectedDeviceStatus
  const ConnectedDeviceStatus({
    required this.connectedDevices,
    required this.availableDevices,
    this.onConnect,
    this.onDisconnect,
    super.key,
  });

  /// Currently connected devices
  final List<ConnectedCookingDevice> connectedDevices;

  /// Available devices that can be connected
  final List<Device> availableDevices;

  /// Callback when device should be connected
  final void Function(Device device)? onConnect;

  /// Callback when device should be disconnected
  final void Function(String deviceId)? onDisconnect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.devices,
                  color: colorScheme.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Connected Devices',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                if (availableDevices.isNotEmpty)
                  TextButton.icon(
                    onPressed: () => _showAddDeviceSheet(context),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add'),
                  ),
              ],
            ),
            if (connectedDevices.isEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'No devices connected',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ] else ...[
              const SizedBox(height: 12),
              ...connectedDevices.map((cd) => _ConnectedDeviceItem(
                    connectedDevice: cd,
                    onDisconnect: onDisconnect != null
                        ? () => onDisconnect!(cd.device.id)
                        : null,
                  )),
            ],
          ],
        ),
      ),
    );
  }

  void _showAddDeviceSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => _AddDeviceSheet(
        devices: availableDevices,
        connectedIds: connectedDevices.map((d) => d.device.id).toSet(),
        onSelect: (device) {
          Navigator.pop(context);
          onConnect?.call(device);
        },
      ),
    );
  }
}

class _ConnectedDeviceItem extends StatelessWidget {
  const _ConnectedDeviceItem({
    required this.connectedDevice,
    this.onDisconnect,
  });

  final ConnectedCookingDevice connectedDevice;
  final VoidCallback? onDisconnect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final device = connectedDevice.device;
    final status = connectedDevice.connectionStatus;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          // Status indicator
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _getStatusColor(status),
            ),
          ),
          const SizedBox(width: 12),

          // Device icon
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              _getDeviceIcon(device.type),
              size: 20,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 12),

          // Device info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  device.name,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  _getStatusText(status),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: _getStatusColor(status),
                  ),
                ),
              ],
            ),
          ),

          // Disconnect button
          if (onDisconnect != null)
            IconButton(
              icon: const Icon(Icons.link_off, size: 20),
              onPressed: onDisconnect,
              tooltip: 'Disconnect',
            ),
        ],
      ),
    );
  }

  Color _getStatusColor(DeviceConnectionStatus status) {
    return switch (status) {
      DeviceConnectionStatus.connected => Colors.green,
      DeviceConnectionStatus.connecting => Colors.orange,
      DeviceConnectionStatus.disconnected => Colors.grey,
      DeviceConnectionStatus.error => Colors.red,
    };
  }

  String _getStatusText(DeviceConnectionStatus status) {
    return switch (status) {
      DeviceConnectionStatus.connected => 'Connected',
      DeviceConnectionStatus.connecting => 'Connecting...',
      DeviceConnectionStatus.disconnected => 'Disconnected',
      DeviceConnectionStatus.error => 'Connection Error',
    };
  }

  IconData _getDeviceIcon(DeviceType type) {
    return switch (type) {
      DeviceType.oven => Icons.microwave_outlined,
      DeviceType.cooktop => Icons.countertops_outlined,
      DeviceType.refrigerator => Icons.kitchen_outlined,
      DeviceType.dishwasher => Icons.local_laundry_service_outlined,
      DeviceType.coffeeMaker => Icons.coffee_maker_outlined,
      DeviceType.blender => Icons.blender_outlined,
      DeviceType.sousVide => Icons.soup_kitchen_outlined,
      DeviceType.pressureCooker => Icons.rice_bowl_outlined,
      DeviceType.airFryer => Icons.air_outlined,
      DeviceType.scale => Icons.scale_outlined,
      DeviceType.thermometer => Icons.thermostat_outlined,
      DeviceType.hood => Icons.wind_power_outlined,
      DeviceType.other => Icons.devices_other_outlined,
    };
  }
}

class _AddDeviceSheet extends StatelessWidget {
  const _AddDeviceSheet({
    required this.devices,
    required this.connectedIds,
    required this.onSelect,
  });

  final List<Device> devices;
  final Set<String> connectedIds;
  final void Function(Device) onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final availableDevices = devices.where(
      (d) => !connectedIds.contains(d.id),
    ).toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.5,
      minChildSize: 0.3,
      maxChildSize: 0.8,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Add Device',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: availableDevices.isEmpty
                  ? Center(
                      child: Text(
                        'No more devices available',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    )
                  : ListView.builder(
                      controller: scrollController,
                      itemCount: availableDevices.length,
                      itemBuilder: (context, index) {
                        final device = availableDevices[index];
                        return ListTile(
                          leading: Icon(_getDeviceIcon(device.type)),
                          title: Text(device.name),
                          subtitle: Text(device.type.displayName),
                          trailing: device.isOnline
                              ? const Icon(
                                  Icons.wifi,
                                  color: Colors.green,
                                  size: 20,
                                )
                              : const Icon(
                                  Icons.wifi_off,
                                  color: Colors.grey,
                                  size: 20,
                                ),
                          onTap: () => onSelect(device),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  IconData _getDeviceIcon(DeviceType type) {
    return switch (type) {
      DeviceType.oven => Icons.microwave_outlined,
      DeviceType.cooktop => Icons.countertops_outlined,
      DeviceType.refrigerator => Icons.kitchen_outlined,
      DeviceType.dishwasher => Icons.local_laundry_service_outlined,
      DeviceType.coffeeMaker => Icons.coffee_maker_outlined,
      DeviceType.blender => Icons.blender_outlined,
      DeviceType.sousVide => Icons.soup_kitchen_outlined,
      DeviceType.pressureCooker => Icons.rice_bowl_outlined,
      DeviceType.airFryer => Icons.air_outlined,
      DeviceType.scale => Icons.scale_outlined,
      DeviceType.thermometer => Icons.thermostat_outlined,
      DeviceType.hood => Icons.wind_power_outlined,
      DeviceType.other => Icons.devices_other_outlined,
    };
  }
}
