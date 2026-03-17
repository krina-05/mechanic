import 'package:flutter/material.dart';
import 'all_services_screen.dart';
class MyRidesScreen extends StatelessWidget {
  const MyRidesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Rides"),
        backgroundColor: const Color(0xFF0F5C63),
      ),
      body: ListView(
        children: const [
          ListTile(
            leading: Icon(Icons.directions_car),
            title: Text("Ride 1"),
            subtitle: Text("Ahmedabad - 10:30 AM"),
          ),
          ListTile(
            leading: Icon(Icons.directions_car),
            title: Text("Ride 2"),
            subtitle: Text("Surat - 2:00 PM"),
          ),
        ],
      ),
    );
  }
}