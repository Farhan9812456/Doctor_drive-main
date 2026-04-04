import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/vehicle_providers.dart';

class VehicleListScreen extends ConsumerWidget {
  const VehicleListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehiclesAsync = ref.watch(vehiclesProvider);
    final activeVehicleAsync = ref.watch(activeVehicleProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Vehicles'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              context.push('/vehicles/add');
            },
          ),
        ],
      ),
      body: vehiclesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
        data: (vehicles) {
          if (vehicles.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.directions_car,
                    size: 80,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  const Text('No vehicles registered'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.push('/vehicles/add'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                    ),
                    child: const Text('Add Vehicle'),
                  ),
                ],
              ),
            );
          }

          final activeId = activeVehicleAsync.valueOrNull?.id;

          return ListView.builder(
            itemCount: vehicles.length,
            itemBuilder: (context, index) {
              final vehicle = vehicles[index];
              final isActive = vehicle.id == activeId;

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                shape: RoundedRectangleBorder(
                  side: BorderSide(
                    color: isActive ? AppColors.primary : Colors.transparent,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: const Icon(Icons.directions_car),
                  title: Text(
                    '${vehicle.year} ${vehicle.make} ${vehicle.model}',
                  ),
                  subtitle: Text(
                    'Engine: ${vehicle.engineType}\nVIN: ${vehicle.vin}',
                  ),
                  isThreeLine: true,
                  trailing: isActive
                      ? const Icon(Icons.check_circle, color: AppColors.primary)
                      : TextButton(
                          onPressed: () {
                            ref
                                .read(activeVehicleProvider.notifier)
                                .setActiveVehicle(vehicle.id);
                          },
                          child: const Text('Select'),
                        ),
                  onLongPress: () {
                    // Show delete confirmation
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Delete Vehicle'),
                        content: Text(
                          'Are you sure you want to delete ${vehicle.make} ${vehicle.model}?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () {
                              ref
                                  .read(vehiclesProvider.notifier)
                                  .removeVehicle(vehicle.id);
                              Navigator.pop(ctx);
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.error,
                            ),
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
