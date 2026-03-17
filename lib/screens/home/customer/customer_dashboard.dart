import 'package:flutter/material.dart';
import 'search_history_screen.dart';
import 'all_services_screen.dart';
import 'location_search_screen.dart';
import 'activity_screen.dart';
import 'report_screen.dart';        // 👈 REPORT SCREEN IMPORT
import 'pdf_service.dart'; // PDF service import
import 'package:shared_preferences/shared_preferences.dart';
import 'map_screen.dart';
import 'profile_screen.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class CustomerDashboard extends StatefulWidget {
  const CustomerDashboard({super.key});

  @override
  State<CustomerDashboard> createState() => _CustomerDashboardState();
}

class _CustomerDashboardState extends State<CustomerDashboard> {

  int selectedIndex = 0;
  List<String> searchHistory = [];
  String yourLocation = "Not selected";

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  Future<void> getCurrentLocationName() async {
    try {

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      List<Placemark> placemarks =
          await placemarkFromCoordinates(position.latitude, position.longitude);

      Placemark place = placemarks.first;

      setState(() {
        yourLocation = [
          place.subThoroughfare,
          place.thoroughfare,
          place.subLocality,
          place.locality,
        ].where((e) => e != null && e.isNotEmpty).join(", ");
      });

    } catch (e) {
      print("Location error: $e");
    }
  }

  Future<void> loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      searchHistory = prefs.getStringList('history') ?? [];
    });
  }

  void onItemTapped(int index) {

    setState(() => selectedIndex = index);

    if (index == 3) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ProfileScreen()),
      );
    }

    if (index == 2) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const CustomerActivityScreen()),
      );
    }

    if (index == 1) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const AllServicesScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        backgroundColor: const Color(0xFF0F5C63),
        elevation: 0,
        title: Row(
          children: const [
            CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.build, color: Color(0xFF0F5C63)),
            ),
            SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Mechanic Finder",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  "Find help nearby",
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
          ],
        ),
        actions: const [
          CircleAvatar(
            backgroundColor: Colors.white,
            child: Text("T"),
          ),
          SizedBox(width: 10),
        ],
      ),

      body: SingleChildScrollView(
        child: Column(
          children: [

            /// SEARCH SECTION
            Container(
              color: const Color(0xFF0F5C63),
              padding: const EdgeInsets.all(15),
              child: Column(
                children: [

                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: GestureDetector(
                      onTap: () async {

                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SearchScreen(),
                          ),
                        );

                        if (result != null) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => MapScreen(searchText: result),
                            ),
                          );
                        }

                        loadHistory();
                      },
                      child: const AbsorbPointer(
                        child: TextField(
                          decoration: InputDecoration(
                            icon: Icon(Icons.search),
                            hintText: "Search for locations...",
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  if (searchHistory.isNotEmpty)
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount:
                            searchHistory.length > 3 ? 3 : searchHistory.length,
                        itemBuilder: (context, index) {

                          return ListTile(
                            leading: const Icon(Icons.history),
                            title: Text(searchHistory[index]),
                            onTap: () {

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => MapScreen(
                                    searchText: searchHistory[index],
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            /// SELECT VEHICLE
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),

                child: Column(
                  children: [

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [

                        const Text(
                          "Select Your Vehicle",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AllServicesScreen(),
                              ),
                            );
                          },
                          child: const Text("View All"),
                        ),
                      ],
                    ),

                    const SizedBox(height: 15),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        vehicleIcon(Icons.directions_car, "Car"),
                        vehicleIcon(Icons.motorcycle, "Bike"),
                        vehicleIcon(Icons.local_shipping, "Truck"),
                        vehicleIcon(Icons.fire_truck, "Auto"),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            /// LOCATION BOX
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 15),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.grey,
                    blurRadius: 8,
                    spreadRadius: 1,
                  )
                ],
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text(
                        "Your Location",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Icon(Icons.location_on, color: Colors.green),
                    ],
                  ),

                  const SizedBox(height: 10),

                  Text(
                    "Current Location:\n$yourLocation",
                    style: const TextStyle(fontSize: 14),
                  ),

                  const SizedBox(height: 15),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.my_location),
                      label: const Text("Update Location"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0F5C63),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {},
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            /// FIVE DASHBOARD BOXES (REPORT BUTTON ADDED 👇)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                childAspectRatio: 0.85,  // 👈 Thoda adjust kiya 5 buttons ke liye
                children: [

                  dashboardBox(
                    icon: Icons.calendar_today,
                    title: "Book Service",
                    subtitle: "Find nearby mechanics",
                    color: const Color(0xFF0F5C63),
                    buttonText: "Book Now",
                    buttonColor: const Color(0xFF0F5C63),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const MapScreen()),
                      );
                    },
                  ),

                  dashboardBox(
                    icon: Icons.history,
                    title: "History",
                    subtitle: "View past services",
                    color: Colors.orange.shade100,
                    buttonText: "View All",
                    buttonColor: Colors.orange,
                    onTap: () {},
                  ),

                  dashboardBox(
                    icon: Icons.payment,
                    title: "Payment",
                    subtitle: "Manage payments",
                    color: Colors.green.shade100,
                    buttonText: "Pay Now",
                    buttonColor: Colors.green,
                    onTap: () {},
                  ),

                  dashboardBox(
                    icon: Icons.star,
                    title: "Feedback",
                    subtitle: "Rate your service",
                    color: Colors.purple.shade100,
                    buttonText: "Rate",
                    buttonColor: Colors.purple,
                    onTap: () {},
                  ),

                  // 🔥 REPORT BUTTON - YE NAYA ADDED ✅
                  dashboardBox(
                    icon: Icons.analytics,
                    title: "Analytics",
                    subtitle: "View app reports",
                    color: Colors.blue.shade100,
                    buttonText: "Reports",
                    buttonColor: Colors.blue,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => ReportScreen()),
                      );
                    },
                  ),

                ],
              ),
            ),

            const SizedBox(height: 20),

          ],
        ),
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        selectedItemColor: const Color(0xFF0F5C63),
        unselectedItemColor: Colors.grey,
        onTap: onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.grid_view), label: "All Services"),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: "Activity"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }

  Widget vehicleIcon(IconData icon, String title) {
  return GestureDetector(
    onTap: () async {

      final result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const SearchScreen(),
        ),
      );

      if (result != null) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MapScreen(searchText: result),
          ),
        );
      }

      loadHistory();
    },
    child: Column(
      children: [
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(icon, size: 30),
        ),
        const SizedBox(height: 5),
        Text(title),
      ],
    ),
  );
}

  Widget dashboardBox({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required String buttonText,
    required Color buttonColor,
    required VoidCallback onTap,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: Colors.white),
          ),
          Column(
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: buttonColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: onTap,
            child: Text(
              buttonText,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}