import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/vehicle_profile.dart';
import '../../data/repositories/vehicle_repository.dart';

// Provider for the list of vehicles
final vehiclesProvider =
    StateNotifierProvider<VehiclesNotifier, AsyncValue<List<VehicleProfile>>>((
      ref,
    ) {
      final repository = ref.watch(vehicleRepositoryProvider);
      return VehiclesNotifier(repository)..loadVehicles();
    });

class VehiclesNotifier extends StateNotifier<AsyncValue<List<VehicleProfile>>> {
  final VehicleRepository _repository;

  VehiclesNotifier(this._repository) : super(const AsyncValue.loading());

  Future<void> loadVehicles() async {
    try {
      state = const AsyncValue.loading();
      final vehicles = await _repository.getVehicles();
      state = AsyncValue.data(vehicles);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addOrUpdateVehicle(VehicleProfile vehicle) async {
    try {
      await _repository.saveVehicle(vehicle);
      await loadVehicles();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> removeVehicle(String id) async {
    try {
      await _repository.deleteVehicle(id);
      await loadVehicles();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

// Provider for the active vehicle
final activeVehicleProvider =
    StateNotifierProvider<ActiveVehicleNotifier, AsyncValue<VehicleProfile?>>((
      ref,
    ) {
      final repository = ref.watch(vehicleRepositoryProvider);
      // Re-fetch active vehicle when the vehicles list changes
      ref.watch(vehiclesProvider);
      return ActiveVehicleNotifier(repository)..loadActiveVehicle();
    });

class ActiveVehicleNotifier extends StateNotifier<AsyncValue<VehicleProfile?>> {
  final VehicleRepository _repository;

  ActiveVehicleNotifier(this._repository) : super(const AsyncValue.loading());

  Future<void> loadActiveVehicle() async {
    try {
      state = const AsyncValue.loading();
      final active = await _repository.getActiveVehicle();
      state = AsyncValue.data(active);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> setActiveVehicle(String id) async {
    try {
      await _repository.setActiveVehicle(id);
      await loadActiveVehicle();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
