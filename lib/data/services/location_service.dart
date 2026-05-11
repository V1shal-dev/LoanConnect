import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/location_model.dart';

class LocationService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Check and request location permissions
  static Future<bool> checkAndRequestPermissions() async {
    // Check if location service is enabled
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return false;
    }

    // Check location permission
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      // Permissions are permanently denied
      await openAppSettings();
      return false;
    }

    return true;
  }

  // Get current location
  static Future<Position?> getCurrentLocation() async {
    try {
      final hasPermission = await checkAndRequestPermissions();
      if (!hasPermission) {
        return null;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      return position;
    } catch (e) {
      print('Error getting location: $e');
      return null;
    }
  }

  // Update employee location in Firestore
  static Future<void> updateEmployeeLocation(
      String employeeId,
      String employeeName,
      ) async {
    try {
      final position = await getCurrentLocation();
      if (position == null) return;

      final location = LocationModel(
        employeeId: employeeId,
        employeeName: employeeName,
        latitude: position.latitude,
        longitude: position.longitude,
        accuracy: position.accuracy,
        timestamp: DateTime.now(),
      );

      // Save to Firestore (overwrites previous location)
      await _firestore
          .collection('locations')
          .doc(employeeId)
          .set(location.toMap());

      print('✅ Location updated: ${position.latitude}, ${position.longitude}');
    } catch (e) {
      print('❌ Error updating location: $e');
    }
  }

  // Get all employee locations (for admin)
  static Future<List<LocationModel>> getAllEmployeeLocations() async {
    try {
      final snapshot = await _firestore.collection('locations').get();

      return snapshot.docs
          .map((doc) => LocationModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      print('Error getting employee locations: $e');
      return [];
    }
  }

  // Stream employee locations (real-time updates)
  static Stream<List<LocationModel>> streamEmployeeLocations() {
    return _firestore.collection('locations').snapshots().map(
          (snapshot) => snapshot.docs
          .map((doc) => LocationModel.fromFirestore(doc))
          .toList(),
    );
  }

  // Get specific employee location
  static Future<LocationModel?> getEmployeeLocation(String employeeId) async {
    try {
      final doc = await _firestore
          .collection('locations')
          .doc(employeeId)
          .get();

      if (doc.exists) {
        return LocationModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error getting employee location: $e');
      return null;
    }
  }

  // Calculate distance between two coordinates (in km)
  static double calculateDistance(
      double lat1,
      double lon1,
      double lat2,
      double lon2,
      ) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2) / 1000;
  }

  // Start background location tracking
  static Future<void> startLocationTracking(
      String employeeId,
      String employeeName,
      ) async {
    // This would typically use WorkManager or a background service
    // For now, we'll just update once
    await updateEmployeeLocation(employeeId, employeeName);
  }

  // Stop background location tracking
  static Future<void> stopLocationTracking() async {
    // Stop background service if implemented
    print('Location tracking stopped');
  }
}