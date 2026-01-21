import 'package:demiand_ai/features/devices/domain/entities/device.dart';
import 'package:flutter/material.dart';

/// Card widget for displaying a registered device
class DeviceCard extends StatelessWidget {
  /// Creates a DeviceCard
  const DeviceCard({
    required this.device,
    required this.onTap,
    super.key,
  });

  /// The device to display
  final Device device;

  /// Callback when card is tapped
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Device icon
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: device.isOnline
                      ? colorScheme.primaryContainer
                      : colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getDeviceIcon(device.type),
                  size: 28,
                  color: device.isOnline
                      ? colorScheme.onPrimaryContainer
                      : colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 16),

              // Device info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      device.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        _StatusIndicator(status: device.status),
                        const SizedBox(width: 8),
                        Text(
                          device.type.displayName,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    if (device.isActive && device.currentState != null) ...[
                      const SizedBox(height: 8),
                      _DeviceStateIndicator(state: device.currentState!),
                    ],
                  ],
                ),
              ),

              // Chevron
              Icon(
                Icons.chevron_right,
                color: colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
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

class _StatusIndicator extends StatelessWidget {
  const _StatusIndicator({required this.status});

  final DeviceStatus status;

  @override
  Widget build(BuildContext context) {
    final (color, label) = switch (status) {
      DeviceStatus.online => (Colors.green, 'Online'),
      DeviceStatus.offline => (Colors.grey, 'Offline'),
      DeviceStatus.connecting => (Colors.orange, 'Connecting'),
      DeviceStatus.error => (Colors.red, 'Error'),
      DeviceStatus.pairing => (Colors.blue, 'Pairing'),
      DeviceStatus.updating => (Colors.purple, 'Updating'),
    };

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w500,
              ),
        ),
      ],
    );
  }
}

class _DeviceStateIndicator extends StatelessWidget {
  const _DeviceStateIndicator({required this.state});

  final DeviceState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (state.currentTemperature != null) ...[
            Icon(
              Icons.thermostat,
              size: 14,
              color: theme.colorScheme.onSecondaryContainer,
            ),
            const SizedBox(width: 4),
            Text(
              '${state.currentTemperature!.round()}°',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSecondaryContainer,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          if (state.timerRemaining != null) ...[
            if (state.currentTemperature != null) const SizedBox(width: 12),
            Icon(
              Icons.timer,
              size: 14,
              color: theme.colorScheme.onSecondaryContainer,
            ),
            const SizedBox(width: 4),
            Text(
              state.formattedRemainingTime,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSecondaryContainer,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          if (state.currentMode != null &&
              state.currentTemperature == null &&
              state.timerRemaining == null) ...[
            Text(
              state.currentMode!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSecondaryContainer,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
