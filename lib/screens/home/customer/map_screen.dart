import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'mechanic_detail_page.dart';

class MapScreen extends StatefulWidget {
  final String? searchText;

  const MapScreen({super.key, this.searchText});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();

  LatLng? currentLocation;
  LatLng? searchedLocation;

  List mechanics = [];

  // UI only
  String selectedVehicle = "Auto";

  @override
  void initState() {
    super.initState();
    getLocation();
  }

  Future<void> getLocation() async {
    await Geolocator.requestPermission();
    Position position = await Geolocator.getCurrentPosition();

    LatLng userLatLng = LatLng(position.latitude, position.longitude);

    setState(() {
      currentLocation = userLatLng;
    });

    if (widget.searchText != null && widget.searchText!.trim().isNotEmpty) {
      // If searched location is passed
      searchLocation(widget.searchText!);
    } else {
      // Original behavior: fetch mechanics near current location
      fetchNearestMechanics(position.latitude, position.longitude);
    }
  }

  Future<void> searchLocation(String query) async {
    final url =
        "https://nominatim.openstreetmap.org/search?format=json&q=${Uri.encodeComponent(query)}&limit=1";

    final response = await http.get(
      Uri.parse(url),
      headers: {
        "User-Agent": "mechanic_finder_app (test@gmail.com)",
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data.isNotEmpty) {
        double lat = double.parse(data[0]['lat']);
        double lon = double.parse(data[0]['lon']);

        LatLng newLocation = LatLng(lat, lon);
 _mapController.move(newLocation, 15);

      fetchNearestMechanics(lat, lon);
        setState(() {
          searchedLocation = newLocation;
        });

        // Move map to searched location
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _mapController.move(newLocation, 15);
        });

        // Show vehicle selection popup
        showVehiclePopup();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Location not found")),
        );
      }
    } else {
      debugPrint("Search failed: ${response.statusCode}");
    }
  }

  void showVehiclePopup() {
    showModalBottomSheet(
      context: context,
      isDismissible: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            List<String> vehicles = ["Auto", "Bike", "Car", "Truck"];

            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 45,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(height: 14),

                  const Text(
                    "Select Vehicle",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 14),

                  // One-line vehicle row like Uber
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: vehicles.map((vehicle) {
                        bool isSelected = selectedVehicle == vehicle;

                        return Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: GestureDetector(
                            onTap: () {
                              setModalState(() {
                                selectedVehicle = vehicle;
                              });

                              setState(() {
                                selectedVehicle = vehicle;
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Colors.black
                                    : Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(25),
                              ),
                              child: Text(
                                vehicle,
                                style: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.black,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Choose button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context); // close vehicle popup
                        showConfirmBookingPopup(); // open confirm popup
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        "Choose $selectedVehicle",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void showConfirmBookingPopup() {
    showModalBottomSheet(
      context: context,
      isDismissible: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 45,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 14),

              const Text(
                "Confirm Booking",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 16),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Vehicle: $selectedVehicle",
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Location: ${widget.searchText != null && widget.searchText!.isNotEmpty ? widget.searchText : "Current Location"}",
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context); // close confirm popup

                    // IMPORTANT:
                    // Keeping your original backend functionality
                    // Fetch all registered mechanics near searched/current location
                    if (searchedLocation != null) {
                      fetchNearestMechanics(
                        searchedLocation!.latitude,
                        searchedLocation!.longitude,
                      );
                    } else if (currentLocation != null) {
                      fetchNearestMechanics(
                        currentLocation!.latitude,
                        currentLocation!.longitude,
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    "Confirm Booking",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // KEEPING YOUR ORIGINAL FUNCTIONALITY
  Future<void> fetchNearestMechanics(double lat, double lng) async {
final url =
"http://192.168.1.6:3000/api/mechanic/nearest?lat=$lat&lng=$lng";

    final response = await http.get(Uri.parse(url));
 print(response.body); // 👈 IMPORTANT DEBUG

    if (response.statusCode == 200) {
     final decoded = jsonDecode(response.body);

    setState(() {
      mechanics = decoded; // FIX
    });
    print("Mechanics count: ${mechanics.length}");
  } else {
    debugPrint("Mechanic fetch failed: ${response.statusCode}");
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: currentLocation == null
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: currentLocation!,
                    initialZoom: 15,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
                      subdomains: ['a', 'b', 'c'],
                      userAgentPackageName: 'com.mechanicfinder.app',
                    ),

                    MarkerLayer(
                      markers: [
                        // ONLY YOUR ORIGINAL BLUE CURRENT LOCATION MARKER
                        Marker(
                          point: currentLocation!,
                          width: 60,
                          height: 60,
                          child: const Icon(
                            Icons.person_pin_circle,
                            color: Colors.blue,
                            size: 40,
                          ),
                        ),

                        // YOUR ORIGINAL RED MECHANIC MARKERS
                        ...mechanics.map((mechanic) {
                          if (mechanic['location'] == null) {
                            return const Marker(
                              point: LatLng(0, 0),
                              width: 0,
                              height: 0,
                              child: SizedBox(),
                            );
                          }

                          double lat = mechanic['location']['coordinates'][1];
                          double lng = mechanic['location']['coordinates'][0];

                          return Marker(
                            point: LatLng(lat, lng),
                            width: 60,
                            height: 60,
                            child: GestureDetector(
                              onTap: () {
                                debugPrint("Marker tapped");

                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => MechanicDetailPage(
  mechanic: mechanic,
 selectedVehicle: selectedVehicle,
),
                                  ),
                                );
                              },
                              child: Container(
                                alignment: Alignment.center,
                                child: const Icon(
                                  Icons.build_circle,
                                  color: Colors.red,
                                  size: 40,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ],
                    ),
                  ],
                ),

                // Top location label
                Positioned(
                  top: 50,
                  left: 16,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Text(
                      widget.searchText != null && widget.searchText!.isNotEmpty
                          ? "Location: ${widget.searchText}"
                          : "Current Location",
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}