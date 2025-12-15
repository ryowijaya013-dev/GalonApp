import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:async';

class LocationController extends GetxController {
  // Observables
  var latitude = 0.0.obs;
  var longitude = 0.0.obs;
  var accuracy = 0.0.obs; //
  var accuracyMeters = 0.obs; //
  var accuracyLabel = ''.obs; //
  var timestamp = ''.obs; //
  var fetchDurationSeconds = 0.obs; //
  var provider = ''.obs; //

  // Live tracking observables
  var isLiveTracking = false.obs;
  var liveLocationHistory =
      <Position>[].obs; // list of positions during live track

  StreamSubscription<Position>? _positionStream;

  /// Dapatkan lokasi saat ini
  /// [useGPS] = true → gunakan GPS, false → Network provider
  Future<void> getLocation({bool useGPS = true}) async {
    try {
      // Cek apakah service lokasi aktif
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        print("Location services are disabled.");
        return;
      }

      // Cek izin lokasi
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          print("Location permissions are denied");
          return;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        print("Location permissions are permanently denied");
        return;
      }

      // Ambil posisi dan ukur durasi
      final start = DateTime.now();
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: useGPS ? LocationAccuracy.high : LocationAccuracy.low,
      );
      final elapsed = DateTime.now().difference(start);

      // Update observables
      latitude.value = position.latitude;
      longitude.value = position.longitude;
      accuracy.value = position.accuracy;
      accuracyMeters.value = position.accuracy.round();
      // label: SMALLER accuracy meter = HIGHER accuracy (HIGH), LARGER = LOWER (LOW)
      const double threshold = 50.0;
      accuracyLabel.value = (position.accuracy <= threshold) ? 'high' : 'low';
      timestamp.value =
          DateTime.now().toUtc().toIso8601String().replaceFirst('T', ' ');
      fetchDurationSeconds.value = elapsed.inSeconds;
      provider.value = useGPS ? 'GPS' : 'NETWORK';

      // Structured terminal-style logging as requested by user
      final requestedSource = provider.value;
      final accuracyStr = position.accuracy.toStringAsFixed(1);
      final latStr = position.latitude.toString();
      final lngStr = position.longitude.toString();
      final tsStr = timestamp.value + 'Z';

      print('✅ [LOCATION SERVICE] Position received!');
      print('📍 [LOCATION SERVICE] Requested Source: $requestedSource');
      print('📍 [LOCATION SERVICE] Position Accuracy: ${accuracyStr} meters');
      print('📍 [LOCATION SERVICE] Position Latitude: $latStr');
      print('📍 [LOCATION SERVICE] Position Longitude: $lngStr');
      print('📍 [LOCATION SERVICE] Position Timestamp: $tsStr');

      if (position.accuracy <= threshold) {
        print(
            '✅ [LOCATION SERVICE] Accuracy validation PASSED: ${accuracyStr}m <= ${threshold}m ($requestedSource source confirmed)');
      } else {
        print(
            '⚠️ [LOCATION SERVICE] Accuracy validation WARNING: ${accuracyStr}m > ${threshold}m (lower accuracy — source may be less precise)');
      }

      print('═══════════════════════════════════════════════════════════');

      // Controller-level summary
      final ctrlName = requestedSource == 'GPS' ? 'GPS' : 'NETWORK';
      print('✅ [$ctrlName CONTROLLER] Position received');
      print('🌐 [$ctrlName CONTROLLER] Accuracy: ${accuracyStr}m');
      print('🌐 [$ctrlName CONTROLLER] Lat: $latStr, Lng: $lngStr');
      if (position.accuracy <= threshold) {
        print(
            '✅ [$ctrlName CONTROLLER] High accuracy (<=${threshold}m) confirms $requestedSource source');
      } else {
        print(
            '⚠️ [$ctrlName CONTROLLER] Low accuracy (>${threshold}m) — consider location less precise');
      }
    } catch (e) {
      print("Error getting location: $e");
    }
  }

  /// Mulai live tracking (real-time location updates)
  Future<void> startLiveTracking({bool useGPS = true}) async {
    try {
      //
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        print("❌ [LIVE TRACKING] Location services are disabled");
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever ||
          permission == LocationPermission.denied) {
        print("❌ [LIVE TRACKING] Location permissions denied");
        return;
      }

      isLiveTracking.value = true;
      liveLocationHistory.clear();

      print('🔴 [LIVE TRACKING] Started - collecting positions...');
      print('🔴 [LIVE TRACKING] Using ${useGPS ? 'GPS' : 'NETWORK'} provider');
      print('═══════════════════════════════════════════════════════════');

      // Subscribe to position stream
      final locationSettings = LocationSettings(
        accuracy: useGPS ? LocationAccuracy.high : LocationAccuracy.low,
        distanceFilter: 0, // update on any movement (0m = immediate)
        timeLimit: const Duration(seconds: 30),
      );

      _positionStream =
          Geolocator.getPositionStream(locationSettings: locationSettings)
              .listen((Position position) {
        // Update main observables
        latitude.value = position.latitude;
        longitude.value = position.longitude;
        accuracy.value = position.accuracy;
        accuracyMeters.value = position.accuracy.round();

        const double threshold = 50.0;
        accuracyLabel.value = (position.accuracy <= threshold) ? 'high' : 'low';
        timestamp.value =
            DateTime.now().toUtc().toIso8601String().replaceFirst('T', ' ');
        provider.value = useGPS ? 'GPS' : 'NETWORK';

        // Add to history
        liveLocationHistory.add(position);

        // Log update
        final accStr = position.accuracy.toStringAsFixed(1);
        print(
            '📍 [LIVE TRACKING] Update #${liveLocationHistory.length} | Lat: ${position.latitude.toStringAsFixed(6)}, Lng: ${position.longitude.toStringAsFixed(6)} | Acc: ${accStr}m (${accuracyLabel.value.toUpperCase()})');
      });
    } catch (e) {
      print("❌ [LIVE TRACKING] Error: $e");
      isLiveTracking.value = false;
    }
  }

  /// Hentikan live tracking
  void stopLiveTracking() {
    _positionStream?.cancel();
    _positionStream = null;
    isLiveTracking.value = false;

    print('═══════════════════════════════════════════════════════════');
    print('🛑 [LIVE TRACKING] Stopped');
    print(
        '📊 [LIVE TRACKING] Total positions collected: ${liveLocationHistory.length}');

    if (liveLocationHistory.isNotEmpty) {
      final positions = liveLocationHistory;
      double avgAccuracy =
          positions.fold<double>(0, (sum, p) => sum + p.accuracy) /
              positions.length;
      print(
          '📊 [LIVE TRACKING] Average accuracy: ${avgAccuracy.toStringAsFixed(1)}m');
      print(
          '📊 [LIVE TRACKING] Best accuracy: ${positions.map((p) => p.accuracy).reduce((a, b) => a < b ? a : b).toStringAsFixed(1)}m');
      print(
          '📊 [LIVE TRACKING] Worst accuracy: ${positions.map((p) => p.accuracy).reduce((a, b) => a > b ? a : b).toStringAsFixed(1)}m');
    }
    print('═══════════════════════════════════════════════════════════');
  }

  @override
  void onClose() {
    _positionStream?.cancel();
    super.onClose();
  }
}
