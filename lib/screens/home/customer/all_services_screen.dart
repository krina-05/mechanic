import 'package:flutter/material.dart';
import 'search_history_screen.dart';
import 'map_screen.dart';

class AllServicesScreen extends StatelessWidget {
  const AllServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("All Services"),
        backgroundColor: const Color(0xFF0F5C63),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 15,
          mainAxisSpacing: 15,
          children: [
            serviceBox(context, Icons.directions_car, "Car"),
            serviceBox(context, Icons.motorcycle, "Bike"),
            serviceBox(context, Icons.local_shipping, "Truck"),
            serviceBox(context, Icons.fire_truck, "Auto"),
          ],
        ),
      ),
    );
  }

  Widget serviceBox(BuildContext context, IconData icon, String title) {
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
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}