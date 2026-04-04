import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/vehicle_profile.dart';

final vehicleRepositoryProvider = Provider<VehicleRepository>((ref) {
  return VehicleRepositoryImpl();
});

abstract class VehicleRepository {
  Future<List<VehicleProfile>> getVehicles();
  Future<void> saveVehicle(VehicleProfile vehicle);
  Future<void> deleteVehicle(String id);
  Future<VehicleProfile?> getActiveVehicle();
  Future<void> setActiveVehicle(String id);
}

class VehicleRepositoryImpl implements VehicleRepository {
  static const String _vehiclesKey = 'registered_vehicles';
  static const String _activeVehicleIdKey = 'active_vehicle_id';

  @override
  Future<List<VehicleProfile>> getVehicles() async {
    final prefs = await SharedPreferences.getInstance();
    final String? vehiclesJson = prefs.getString(_vehiclesKey);

    if (vehiclesJson == null) return [];

    try {
      final List<dynamic> decodedList = jsonDecode(vehiclesJson);
      return decodedList.map((item) => VehicleProfile.fromJson(item)).toList();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<void> saveVehicle(VehicleProfile vehicle) async {
    final prefs = await SharedPreferences.getInstance();
    final vehicles = await getVehicles();

    final index = vehicles.indexWhere((v) => v.id == vehicle.id);
    if (index >= 0) {
      vehicles[index] = vehicle;
    } else {
      vehicles.add(vehicle);
    }

    final String encodedList = jsonEncode(
      vehicles.map((v) => v.toJson()).toList(),
    );
    await prefs.setString(_vehiclesKey, encodedList);

    // If it's the first vehicle, make it active
    if (vehicles.length == 1) {
      await setActiveVehicle(vehicle.id);
    }
  }

  @override
  Future<void> deleteVehicle(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final vehicles = await getVehicles();

    vehicles.removeWhere((v) => v.id == id);

    final String encodedList = jsonEncode(
      vehicles.map((v) => v.toJson()).toList(),
    );
    await prefs.setString(_vehiclesKey, encodedList);

    // If we deleted the active vehicle, clear the active key
    final activeId = await _getActiveVehicleId();
    if (activeId == id) {
      await prefs.remove(_activeVehicleIdKey);
      if (vehicles.isNotEmpty) {
        // Fallback to the first available vehicle
        await setActiveVehicle(vehicles.first.id);
      }
    }
  }

  @override
  Future<VehicleProfile?> getActiveVehicle() async {
    final activeId = await _getActiveVehicleId();
    if (activeId == null) return null;

    final vehicles = await getVehicles();
    try {
      return vehicles.firstWhere((v) => v.id == activeId);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> setActiveVehicle(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_activeVehicleIdKey, id);
  }

  Future<String?> _getActiveVehicleId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_activeVehicleIdKey);
  }
}
