import 'package:flutter_background_geolocation/flutter_background_geolocation.dart' as bg;
import 'package:geocoding/geocoding.dart';
import 'package:uuid/uuid.dart';
import '../models/location_entry.dart';
import 'database_service.dart';

class LocationService {
  static final LocationService instance = LocationService._init();
  LocationService._init();

  final _uuid = const Uuid();

  Future<void> initialize() async {
    // Whenever the plugin captures a new location, hand it to _onLocation.
    bg.BackgroundGeolocation.onLocation(_onLocation, _onLocationError);

    bg.BackgroundGeolocation.ready(bg.Config(
      desiredAccuracy: bg.Config.DESIRED_ACCURACY_MEDIUM,
      distanceFilter: 500.0,
      stopOnTerminate: false,
      startOnBoot: true,
      debug: false,
      logLevel: bg.Config.LOG_LEVEL_OFF,
      locationUpdateInterval: 3600000,
      fastestLocationUpdateInterval: 1800000,
    )).then((bg.State state) {
      if (!state.enabled) {
        bg.BackgroundGeolocation.start();
      }
    });
  }

  Future<void> _onLocation(bg.Location location) async {
    final lat = location.coords.latitude;
    final lng = location.coords.longitude;

    try {
      final placemarks = await Geocoding().placemarkFromCoordinates(lat, lng);
      if (placemarks.isEmpty) return;

      final place = placemarks.first;
      final city = place.locality?.isNotEmpty == true
          ? place.locality!
          : (place.subAdministrativeArea ?? 'Unknown');
      final country = place.country ?? 'Unknown';

      final entry = LocationEntry(
        id: _uuid.v4(),
        startTimestamp: DateTime.parse(location.timestamp),
        latitude: lat,
        longitude: lng,
        city: city,
        country: country,
        source: LocationSource.gps,
      );

      await DatabaseService.instance.insertEntry(entry);
    } catch (e) {
      // No network or geocoding failed — skip this one for now.
    }
  }

  void _onLocationError(bg.LocationError error) {
    // A location fetch attempt failed — safe to ignore, it'll try again.
  }

  Future<void> stop() async {
    await bg.BackgroundGeolocation.stop();
  }
}