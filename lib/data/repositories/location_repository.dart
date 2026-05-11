import '../models/location_model.dart';
import '../services/location_service.dart';

class LocationRepository {
  // Get current location
  Future<LocationModel?> getCurrentLocation(
      String employeeId,
      String employeeName,
      ) async {
    try {
      final position = await LocationService.getCurrentLocation();
      if (position == null) return null;

      return LocationModel(
        employeeId: employeeId,
        employeeName: employeeName,
        latitude: position.latitude,
        longitude: position.longitude,
        accuracy: position.accuracy,
        timestamp: DateTime.now(),
      );
    } catch (e) {
      throw Exception('Error getting current location: ${e.toString()}');
    }
  }

  // Update employee location
  Future<void> updateLocation(String employeeId, String employeeName) async {
    try {
      await LocationService.updateEmployeeLocation(employeeId, employeeName);
    } catch (e) {
      throw Exception('Error updating location: ${e.toString()}');
    }
  }

  // Get all employee locations
  Future<List<LocationModel>> getAllLocations() async {
    try {
      return await LocationService.getAllEmployeeLocations();
    } catch (e) {
      throw Exception('Error getting all locations: ${e.toString()}');
    }
  }

  // Stream employee locations (real-time)
  Stream<List<LocationModel>> streamLocations() {
    return LocationService.streamEmployeeLocations();
  }

  // Get specific employee location
  Future<LocationModel?> getEmployeeLocation(String employeeId) async {
    try {
      return await LocationService.getEmployeeLocation(employeeId);
    } catch (e) {
      throw Exception('Error getting employee location: ${e.toString()}');
    }
  }

  // Check permissions
  Future<bool> checkPermissions() async {
    return await LocationService.checkAndRequestPermissions();
  }

  // Start tracking
  Future<void> startTracking(String employeeId, String employeeName) async {
    await LocationService.startLocationTracking(employeeId, employeeName);
  }

  // Stop tracking
  Future<void> stopTracking() async {
    await LocationService.stopLocationTracking();
  }
}