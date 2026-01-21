import 'package:demiand_ai/features/devices/domain/entities/device.dart';
import 'package:demiand_ai/features/devices/domain/repositories/device_repository.dart';
import 'package:flutter/material.dart';

/// Card widget for displaying a discovered device during pairing
class DiscoveredDeviceCard extends StatelessWidget {
  /// Creates a DiscoveredDeviceCard
  const DiscoveredDeviceCard({
    required this.device,
    required this.onTap,
    this.isSelected = false,
    super.key,
  });

  /// The discovered device to display
  final DiscoveredDevice device;

  /// Callback when card is tapped
  final VoidCallback onTap;

  /// Whether this device is selected
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isSelected
            ? BorderSide(color: colorScheme.primary, width: 2)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Device icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isSelected
                      ? colorScheme.primaryContainer
                      : colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getDeviceIcon(device.type),
                  size: 24,
                  color: isSelected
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
                      device.model,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      device.type.displayName,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (device.manufacturer != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        device.manufacturer!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // Signal strength indicator
              if (device.signalStrength != null) ...[
                const SizedBox(width: 8),
                _SignalStrengthIndicator(strength: device.signalStrength!),
              ],

              // Selection indicator
              if (isSelected) ...[
                const SizedBox(width: 8),
                Icon(
                  Icons.check_circle,
                  color: colorScheme.primary,
                ),
              ] else ...[
                const SizedBox(width: 8),
                Icon(
                  Icons.add_circle_outline,
                  color: colorScheme.onSurfaceVariant,
                ),
              ],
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

class _SignalStrengthIndicator extends StatelessWidget {
  const _SignalStrengthIndicator({required this.strength});

  final int strength;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bars = _getSignalBars(strength);

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < 4; i++)
          Container(
            width: 3,
            height: 4.0 + (i * 3),
            margin: const EdgeInsets.only(right: 1),
            decoration: BoxDecoration(
              color: i < bars
                  ? _getSignalColor(strength)
                  : theme.colorScheme.outlineVariant,
              borderRadius: BorderRadius.circular(1),
            ),
          ),
      ],
    );
  }

  int _getSignalBars(int strength) {
    if (strength >= 75) return 4;
    if (strength >= 50) return 3;
    if (strength >= 25) return 2;
    return 1;
  }

  Color _getSignalColor(int strength) {
    if (strength >= 75) return Colors.green;
    if (strength >= 50) return Colors.lightGreen;
    if (strength >= 25) return Colors.orange;
    return Colors.red;
  }
}
