import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import '../../controllers/location_controller.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final LocationController locCtrl = Get.find<LocationController>();
  late final MapController _mapController;
  double _zoom = 16.0;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();

    // Move map whenever latitude/longitude change
    everAll([locCtrl.latitude, locCtrl.longitude], (_) {
      final lat = locCtrl.latitude.value;
      final lng = locCtrl.longitude.value;
      final point = LatLng(lat, lng);
      // move (no animation) to keep behavior simple; you can use animatedMove if desired
      try {
        _mapController.move(point, _zoom);
      } catch (_) {
        // ignore if mapController not ready yet
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Peta Lokasi")),
      body: Obx(() {
        final currentLatLng = LatLng(
          locCtrl.latitude.value,
          locCtrl.longitude.value,
        );

        return FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: currentLatLng,
            initialZoom: 16,
          ),
          children: [
            TileLayer(
              urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
              // identify your app to OSM tile servers
              userAgentPackageName: 'com.example.galon',
            ),
            MarkerLayer(
              markers: [
                Marker(
                  point: currentLatLng,
                  width: 80,
                  height: 80,
                  child: const Icon(
                    Icons.location_pin,
                    color: Colors.red,
                    size: 40,
                  ),
                ),
              ],
            ),
          ],
        );
      }),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Live Tracking button
          Obx(
            () => FloatingActionButton(
              heroTag: "liveTrackBtn",
              onPressed: () {
                if (locCtrl.isLiveTracking.value) {
                  locCtrl.stopLiveTracking();
                } else {
                  // Ask user: GPS or Network?
                  _showLiveTrackingDialog();
                }
              },
              backgroundColor:
                  locCtrl.isLiveTracking.value ? Colors.red : Colors.blue,
              tooltip: locCtrl.isLiveTracking.value
                  ? "Stop Live Tracking"
                  : "Start Live Tracking",
              child: Icon(locCtrl.isLiveTracking.value
                  ? Icons.stop_circle
                  : Icons.play_circle),
            ),
          ),
          const SizedBox(height: 10),
          // Zoom controls
          FloatingActionButton(
            heroTag: "zoomInBtn",
            mini: true,
            onPressed: _zoomIn,
            tooltip: "Zoom In",
            child: const Icon(Icons.zoom_in),
          ),
          const SizedBox(height: 6),
          FloatingActionButton(
            heroTag: "zoomOutBtn",
            mini: true,
            onPressed: _zoomOut,
            tooltip: "Zoom Out",
            child: const Icon(Icons.zoom_out),
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            heroTag: "gpsBtn",
            onPressed: () => locCtrl.getLocation(useGPS: true),
            tooltip: "GPS Location",
            child: const Icon(Icons.gps_fixed),
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            heroTag: "networkBtn",
            onPressed: () => locCtrl.getLocation(useGPS: false),
            tooltip: "Network Location",
            child: const Icon(Icons.network_wifi),
          ),
        ],
      ),
    );
  }

  void _zoomIn() {
    setState(() {
      _zoom = _zoom + 1.0;
      if (_zoom > 19.0) _zoom = 19.0;
    });
    try {
      final center = LatLng(locCtrl.latitude.value, locCtrl.longitude.value);
      _mapController.move(center, _zoom);
    } catch (_) {}
  }

  void _zoomOut() {
    setState(() {
      _zoom = _zoom - 1.0;
      if (_zoom < 3.0) _zoom = 3.0;
    });
    try {
      final center = LatLng(locCtrl.latitude.value, locCtrl.longitude.value);
      _mapController.move(center, _zoom);
    } catch (_) {}
  }

  void _showLiveTrackingDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Live Tracking Provider'),
        content: const Text('Select the location provider for live tracking:'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              locCtrl.startLiveTracking(useGPS: true);
            },
            child: const Text('GPS'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              locCtrl.startLiveTracking(useGPS: false);
            },
            child: const Text('Network'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}
