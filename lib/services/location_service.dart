import 'package:geocoding/geocoding.dart';

class LocationService {
  static Future<Map<String, double>> getLatLng(String address) async {
    List<Location> locations = await locationFromAddress(address);

    return {
      "lat": locations.first.latitude,
      "lng": locations.first.longitude,
    };
  }
}