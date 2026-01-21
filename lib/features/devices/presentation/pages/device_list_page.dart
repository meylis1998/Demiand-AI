import 'package:demiand_ai/core/di/injection.dart';
import 'package:demiand_ai/core/router/route_names.dart';
import 'package:demiand_ai/features/devices/presentation/bloc/device_list_bloc.dart';
import 'package:demiand_ai/features/devices/presentation/bloc/device_list_event.dart';
import 'package:demiand_ai/features/devices/presentation/bloc/device_list_state.dart';
import 'package:demiand_ai/features/devices/presentation/widgets/device_card.dart';
import 'package:demiand_ai/features/devices/presentation/widgets/discovered_device_card.dart';
import 'package:demiand_ai/shared/presentation/widgets/app_error_widget.dart';
import 'package:demiand_ai/shared/presentation/widgets/loading_indicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Page displaying list of devices
class DeviceListPage extends StatelessWidget {
  /// Creates a DeviceListPage
  const DeviceListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<DeviceListBloc>()
        ..add(const DeviceListLoadRequested())
        ..add(const DeviceListSubscribeRequested()),
      child: const _DeviceListView(),
    );
  }
}

class _DeviceListView extends StatelessWidget {
  const _DeviceListView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Devices'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddDeviceSheet(context),
          ),
        ],
      ),
      body: BlocBuilder<DeviceListBloc, DeviceListState>(
        builder: (context, state) {
          return switch (state.status) {
            DeviceListStatus.initial ||
            DeviceListStatus.loading =>
              const LoadingIndicator(),
            DeviceListStatus.error when state.devices.isEmpty => AppErrorWidget(
                message: state.errorMessage ?? 'Failed to load devices',
                onRetry: () => context
                    .read<DeviceListBloc>()
                    .add(const DeviceListLoadRequested()),
              ),
            _ => _buildContent(context, state),
          };
        },
      ),
    );
  }

  Widget _buildContent(BuildContext context, DeviceListState state) {
    return RefreshIndicator(
      onRefresh: () async {
        context.read<DeviceListBloc>().add(const DeviceListRefreshRequested());
      },
      child: state.devices.isEmpty
          ? _buildEmptyState(context)
          : _buildDeviceList(context, state),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.devices, size: 80, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            'No devices yet',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Add your smart kitchen devices to get started',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => _showAddDeviceSheet(context),
            icon: const Icon(Icons.add),
            label: const Text('Add Device'),
          ),
        ],
      ),
    );
  }

  Widget _buildDeviceList(BuildContext context, DeviceListState state) {
    final onlineDevices = state.onlineDevices;
    final offlineDevices = state.offlineDevices;

    return CustomScrollView(
      slivers: [
        // Online devices
        if (onlineDevices.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: _SectionHeader(
              title: 'Online',
              count: onlineDevices.length,
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final device = onlineDevices[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: DeviceCard(
                      device: device,
                      onTap: () => _navigateToDevice(context, device.id),
                    ),
                  );
                },
                childCount: onlineDevices.length,
              ),
            ),
          ),
        ],

        // Offline devices
        if (offlineDevices.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: _SectionHeader(
              title: 'Offline',
              count: offlineDevices.length,
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final device = offlineDevices[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: DeviceCard(
                      device: device,
                      onTap: () => _navigateToDevice(context, device.id),
                    ),
                  );
                },
                childCount: offlineDevices.length,
              ),
            ),
          ),
        ],

        const SliverToBoxAdapter(
          child: SizedBox(height: 80),
        ),
      ],
    );
  }

  void _navigateToDevice(BuildContext context, String deviceId) {
    context.goNamed(
      RouteNames.deviceDetail,
      pathParameters: {'deviceId': deviceId},
    );
  }

  void _showAddDeviceSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => BlocProvider.value(
        value: context.read<DeviceListBloc>(),
        child: const _AddDeviceSheet(),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.count,
  });

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
      child: Row(
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              count.toString(),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _AddDeviceSheet extends StatefulWidget {
  const _AddDeviceSheet();

  @override
  State<_AddDeviceSheet> createState() => _AddDeviceSheetState();
}

class _AddDeviceSheetState extends State<_AddDeviceSheet> {
  final _nameController = TextEditingController();
  String? _selectedPairingCode;

  @override
  void initState() {
    super.initState();
    context.read<DeviceListBloc>().add(const DeviceListScanRequested());
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.outline,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Add Device',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        context
                            .read<DeviceListBloc>()
                            .add(const DeviceListScanStopped());
                        Navigator.of(context).pop();
                      },
                    ),
                  ],
                ),
              ),

              const Divider(),

              // Content
              Expanded(
                child: BlocBuilder<DeviceListBloc, DeviceListState>(
                  builder: (context, state) {
                    if (state.isScanning) {
                      return const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 16),
                            Text('Scanning for devices...'),
                          ],
                        ),
                      );
                    }

                    if (state.discoveredDevices.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.search_off, size: 64),
                            const SizedBox(height: 16),
                            const Text('No devices found'),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: () => context
                                  .read<DeviceListBloc>()
                                  .add(const DeviceListScanRequested()),
                              child: const Text('Scan again'),
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      controller: scrollController,
                      padding: const EdgeInsets.all(16),
                      itemCount: state.discoveredDevices.length,
                      itemBuilder: (context, index) {
                        final device = state.discoveredDevices[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: DiscoveredDeviceCard(
                            device: device,
                            isSelected:
                                _selectedPairingCode == device.pairingCode,
                            onTap: () {
                              setState(() {
                                _selectedPairingCode = device.pairingCode;
                              });
                              _showNameDialog(device.pairingCode, device.model);
                            },
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showNameDialog(String pairingCode, String model) {
    _nameController.text = model;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Name your device'),
        content: TextField(
          controller: _nameController,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Device name',
            hintText: 'Enter a name for your device',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (_nameController.text.isNotEmpty) {
                context.read<DeviceListBloc>().add(
                      DeviceListRegisterRequested(
                        pairingCode: pairingCode,
                        name: _nameController.text,
                      ),
                    );
                Navigator.of(dialogContext).pop();
                Navigator.of(context).pop();
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
