import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;
import 'customer_message.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MechanicDetailPage extends StatefulWidget {
  final Map mechanic;
  final String selectedVehicle;

  const MechanicDetailPage({
    super.key,
    required this.mechanic,
    required this.selectedVehicle,
  });

  @override
  State<MechanicDetailPage> createState() => _MechanicDetailPageState();
}

class _MechanicDetailPageState extends State<MechanicDetailPage> {
  bool isBooking = false;

  void callMechanic(String phone) async {
    final Uri url = Uri.parse("tel:$phone");

    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  Future<void> bookNow() async {
    setState(() {
      isBooking = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      String customerId = prefs.getString("userId") ?? "";
      String name = widget.mechanic['userId']?['name'] ?? "Unknown Mechanic";

      String date = DateTime.now().toIso8601String();

      print("CustomerId sending: $customerId");

      final response = await http.post(
        Uri.parse("http://192.168.1.6:3000/api/booking/registration1"),
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "customerId": customerId,
          "name": name,
          "date": date,
          "vehicleType": widget.selectedVehicle,
        }),
      );

      setState(() {
        isBooking = false;
      });

      print("BOOKING STATUS: ${response.statusCode}");
      print("BOOKING BODY: ${response.body}");

      if (response.statusCode == 200) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text("Booking Confirmed"),
            content: Text(
              "Your ${widget.selectedVehicle} booking with $name has been sent successfully.",
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                child: const Text("OK"),
              ),
            ],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Booking failed: ${response.statusCode}"),
          ),
        );
      }
    } catch (e) {
      setState(() {
        isBooking = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Booking error: $e"),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    String name = widget.mechanic['userId']?['name'] ?? "Unknown Mechanic";
    String phone = widget.mechanic['userId']?['phoneNo'] ?? "No phone";
    String email = widget.mechanic['userId']?['userEmail'] ?? "No email";

    return Scaffold(
      appBar: AppBar(
        title: Text(name),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              height: 200,
              width: double.infinity,
              color: Colors.grey[300],
              child: const Icon(Icons.garage, size: 100),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: const [
                      Icon(Icons.star, color: Colors.amber),
                      SizedBox(width: 5),
                      Text("4.5"),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      const Icon(Icons.directions_bike),
                      const SizedBox(width: 10),
                      Text("Vehicle: ${widget.selectedVehicle}"),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.phone),
                      const SizedBox(width: 10),
                      Expanded(child: Text(phone)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.email),
                      const SizedBox(width: 10),
                      Expanded(child: Text(email)),
                    ],
                  ),
                  const SizedBox(height: 30),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                         // Fetching the real logged-in ID instead of hardcoding "customer123"
  onPressed: () async {
    final prefs = await SharedPreferences.getInstance();
    String customerId = prefs.getString("userId") ?? "";
    
    if (customerId.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => CustomerChatScreen(
            customerId: customerId, // Fixed!
            mechanicId: widget.mechanic['userId']['_id'],
            mechanicName: name,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please login first")),
      );
    }
  },

                            
                          icon: const Icon(Icons.chat),
                          label: const Text("Chat"),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            callMechanic(phone);
                          },
                          icon: const Icon(Icons.call),
                          label: const Text("Call"),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: isBooking ? null : bookNow,
                      icon: isBooking
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.build),
                      label: Text(isBooking ? "Booking..." : "Book Now"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}