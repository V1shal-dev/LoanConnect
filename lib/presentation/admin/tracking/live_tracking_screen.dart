import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:animate_do/animate_do.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/location_model.dart';
import '../../../data/repositories/location_repository.dart';

class LiveTrackingScreen extends StatefulWidget {
  const LiveTrackingScreen({super.key});

  @override
  State<LiveTrackingScreen> createState() => _LiveTrackingScreenState();
}

class _LiveTrackingScreenState extends State<LiveTrackingScreen> {
  final LocationRepository _locationRepository = LocationRepository();
  GoogleMapController? _mapController;

  List<LocationModel> _locations = [];
  Set<Marker> _markers = {};
  bool _isLoading = true;
  LocationModel? _selectedLocation;

  // Default location (Mumbai, India)
  static const CameraPosition _initialPosition = CameraPosition(
    target: LatLng(19.0760, 72.8777),
    zoom: 12,
  );

  @override
  void initState() {
    super.initState();
    _loadLocations();
    _startLocationStream();
  }

  Future<void> _loadLocations() async {
    setState(() => _isLoading = true);
    try {
      final locations = await _locationRepository.getAllLocations();
      setState(() {
        _locations = locations;
        _updateMarkers();
        _isLoading = false;
      });

      // Move camera to show all markers
      if (locations.isNotEmpty && _mapController != null) {
        _fitBounds();
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showError('Error loading locations: $e');
    }
  }

  void _startLocationStream() {
    _locationRepository.streamLocations().listen((locations) {
      if (mounted) {
        setState(() {
          _locations = locations;
          _updateMarkers();
        });
      }
    });
  }

  void _updateMarkers() {
    _markers = _locations.map((location) {
      return Marker(
        markerId: MarkerId(location.employeeId),
        position: LatLng(location.latitude, location.longitude),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        infoWindow: InfoWindow(
          title: location.employeeName,
          snippet: DateFormatter.formatTimeAgo(location.timestamp),
        ),
        onTap: () {
          setState(() => _selectedLocation = location);
        },
      );
    }).toSet();
  }

  void _fitBounds() {
    if (_locations.isEmpty || _mapController == null) return;

    double minLat = _locations.first.latitude;
    double maxLat = _locations.first.latitude;
    double minLng = _locations.first.longitude;
    double maxLng = _locations.first.longitude;

    for (var location in _locations) {
      if (location.latitude < minLat) minLat = location.latitude;
      if (location.latitude > maxLat) maxLat = location.latitude;
      if (location.longitude < minLng) minLng = location.longitude;
      if (location.longitude > maxLng) maxLng = location.longitude;
    }

    final bounds = LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );

    _mapController!.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, 50),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Employee Tracking'),
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _loadLocations,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Google Map
          GoogleMap(
            initialCameraPosition: _initialPosition,
            markers: _markers,
            myLocationButtonEnabled: true,
            myLocationEnabled: true,
            zoomControlsEnabled: false,
            onMapCreated: (controller) {
              _mapController = controller;
              if (_locations.isNotEmpty) {
                _fitBounds();
              }
            },
          ),

          // Loading Indicator
          if (_isLoading)
            Container(
              color: Colors.black26,
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),

          // Employee List (Bottom Sheet)
          DraggableScrollableSheet(
            initialChildSize: 0.3,
            minChildSize: 0.1,
            maxChildSize: 0.7,
            builder: (context, scrollController) {
              return Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 10,
                      offset: Offset(0, -2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Handle
                    Container(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),

                    // Header
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Active Employees (${_locations.length})',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            onPressed: _loadLocations,
                            icon: const Icon(Icons.refresh, size: 20),
                          ),
                        ],
                      ),
                    ),

                    const Divider(height: 1),

                    // Employee List
                    Expanded(
                      child: _locations.isEmpty
                          ? _buildEmptyState()
                          : ListView.builder(
                        controller: scrollController,
                        padding: const EdgeInsets.all(16),
                        itemCount: _locations.length,
                        itemBuilder: (context, index) {
                          final location = _locations[index];
                          return FadeInUp(
                            delay: Duration(milliseconds: index * 50),
                            child: _buildEmployeeCard(location),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          // Selected Location Details
          if (_selectedLocation != null)
            Positioned(
              top: 16,
              left: 16,
              right: 16,
              child: FadeInDown(
                child: _buildLocationDetailsCard(_selectedLocation!),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.location_off,
            size: 80,
            color: AppColors.textLight,
          ),
          const SizedBox(height: 16),
          const Text(
            'No Active Employees',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Employee locations will appear here',
            style: TextStyle(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmployeeCard(LocationModel location) {
    final isSelected = _selectedLocation?.employeeId == location.employeeId;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: isSelected ? AppColors.primary.withOpacity(0.1) : null,
      child: ListTile(
        onTap: () {
          setState(() => _selectedLocation = location);
          _mapController?.animateCamera(
            CameraUpdate.newCameraPosition(
              CameraPosition(
                target: LatLng(location.latitude, location.longitude),
                zoom: 15,
              ),
            ),
          );
        },
        leading: CircleAvatar(
          backgroundColor: AppColors.primary.withOpacity(0.1),
          child: Text(
            location.employeeName[0].toUpperCase(),
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          location.employeeName,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.access_time, size: 14, color: AppColors.textSecondary),
                const SizedBox(width: 4),
                Text(
                  DateFormatter.formatTimeAgo(location.timestamp),
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                const Icon(Icons.gps_fixed, size: 14, color: AppColors.textSecondary),
                const SizedBox(width: 4),
                Text(
                  'Accuracy: ${location.accuracy.toStringAsFixed(0)}m',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ],
        ),
        trailing: const Icon(Icons.location_on, color: AppColors.primary),
      ),
    );
  }

  Widget _buildLocationDetailsCard(LocationModel location) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    location.employeeName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => setState(() => _selectedLocation = null),
                  icon: const Icon(Icons.close, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildDetailRow(
              Icons.location_on,
              'Coordinates',
              '${location.latitude.toStringAsFixed(6)}, ${location.longitude.toStringAsFixed(6)}',
            ),
            const SizedBox(height: 8),
            _buildDetailRow(
              Icons.access_time,
              'Last Updated',
              DateFormatter.formatDateTime(location.timestamp),
            ),
            const SizedBox(height: 8),
            _buildDetailRow(
              Icons.gps_fixed,
              'Accuracy',
              '${location.accuracy.toStringAsFixed(0)} meters',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }
}