import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class LocationSearchScreen extends StatefulWidget {
  const LocationSearchScreen({super.key});

  @override
  State<LocationSearchScreen> createState() =>
      _LocationSearchScreenState();
}

class _LocationSearchScreenState extends State<LocationSearchScreen> {

  LatLng currentPosition = const LatLng(20.5937, 78.9629);
  String currentAddress = "Fetching location...";
  final TextEditingController searchController = TextEditingController();
  final MapController mapController = MapController();

  @override
  void initState() {
    super.initState();
    _determinePosition();
  }

  /// Get current location
  Future<void> _determinePosition() async {
    await Geolocator.requestPermission();

    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);

    LatLng newPosition = LatLng(position.latitude, position.longitude);

    List<Placemark> placemarks =
        await placemarkFromCoordinates(position.latitude, position.longitude);

    Placemark place = placemarks.first;

    setState(() {
      currentPosition = newPosition;
      currentAddress =
          "${place.street}, ${place.locality}, ${place.country}";
    });

    mapController.move(newPosition, 15);
  }

  /// Search location
  Future<void> searchLocation() async {
    if (searchController.text.isEmpty) return;

    List<Location> locations =
        await locationFromAddress(searchController.text);

    if (locations.isNotEmpty) {
      Location loc = locations.first;

      LatLng searchedPosition =
          LatLng(loc.latitude, loc.longitude);

      setState(() {
        currentPosition = searchedPosition;
      });

      mapController.move(searchedPosition, 15);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Select Location")),

      body: Stack(
        children: [
          FlutterMap(
            mapController: mapController,
            options: MapOptions(
              initialCenter: currentPosition,
              initialZoom: 14,
            ),
            children: [
              TileLayer(
  urlTemplate: "https://tile.openstreetmap.de/{z}/{x}/{y}.png",
  userAgentPackageName: 'com.yourcompany.mechanicfinder',
),
              MarkerLayer(
                markers: [
                  Marker(
                    point: currentPosition,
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
          ),

          /// Search box
          Positioned(
            top: 20,
            left: 15,
            right: 15,
            child: Card(
              child: TextField(
                controller: searchController,
                decoration: InputDecoration(
                  hintText: "Search location...",
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.search),
                    onPressed: searchLocation,
                  ),
                  border: InputBorder.none,
                  contentPadding:
                      const EdgeInsets.all(15),
                ),
              ),
            ),
          ),

          /// Address display
          Positioned(
            bottom: 20,
            left: 15,
            right: 15,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(currentAddress),
              ),
            ),
          ),
        ],
      ),
    );
  }
}