import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class CustomerActivityScreen extends StatefulWidget {
  const CustomerActivityScreen({super.key});

  @override
  State<CustomerActivityScreen> createState() => _CustomerActivityScreenState();
}

class _CustomerActivityScreenState extends State<CustomerActivityScreen> {
  bool isLoading = true;
  List activities = [];

  final String baseUrl = "http://192.168.1.6:3000/api/booking";

  @override
  void initState() {
    super.initState();
    fetchCustomerActivity();
  }

  Future<void> fetchCustomerActivity() async {
    setState(() {
      isLoading = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      String customerId = prefs.getString("userId") ?? "";

      print("CustomerId sending: $customerId");

      if (customerId.isEmpty) {
        setState(() {
          isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Customer ID not found. Please login again."),
          ),
        );
        return;
      }

      final response = await http.get(
        Uri.parse("$baseUrl/activity/$customerId"),
      );

      print("STATUS: ${response.statusCode}");
      print("BODY: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        setState(() {
          activities = data["data"] ?? [];
          isLoading = false;
        });
      } else {
        String message = "Failed to fetch activity";

        try {
          final data = jsonDecode(response.body);
          message = data["message"] ?? message;
        } catch (_) {}

        setState(() {
          isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
    } catch (e) {
      print("Activity fetch error: $e");

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  Future<void> rebookService(Map booking) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String customerId = prefs.getString("userId") ?? "";

      if (customerId.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Customer ID not found. Please login again."),
          ),
        );
        return;
      }

      final response = await http.post(
        Uri.parse("$baseUrl/registration1"),
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "customerId": customerId,
          "name": booking["name"] ?? "Mechanic",
          "date": DateTime.now().toIso8601String(),
          "vehicleType": booking["vehicleType"] ?? "Vehicle",
        }),
      );

      print("REBOOK STATUS: ${response.statusCode}");
      print("REBOOK BODY: ${response.body}");

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Rebooked successfully"),
          ),
        );

        await fetchCustomerActivity();
      } else {
        String message = "Failed to rebook";

        try {
          final data = jsonDecode(response.body);
          message = data["message"] ?? message;
        } catch (_) {}

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
    } catch (e) {
      print("Rebook error: $e");

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  String formatDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return "No Date";

    try {
      final date = DateTime.parse(dateString).toLocal();
      return "${date.day}/${date.month}/${date.year} • ${date.hour}:${date.minute.toString().padLeft(2, '0')}";
    } catch (e) {
      return dateString;
    }
  }

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case "accepted":
        return Colors.green;
      case "rejected":
        return Colors.red;
      case "completed":
        return Colors.blue;
      case "pending":
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  String getDisplayStatus(String status) {
    if (status.toLowerCase() == "rejected") {
      return "Cancelled";
    }
    return status;
  }

  IconData getVehicleIcon(String vehicleType) {
    final type = vehicleType.toLowerCase();

    if (type.contains("bike")) {
      return Icons.two_wheeler;
    } else if (type.contains("truck")) {
      return Icons.local_shipping;
    } else if (type.contains("car")) {
      return Icons.directions_car;
    } else {
      return Icons.build_circle;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: const Text(
          "My Activity",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1E5C63),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: fetchCustomerActivity,
              child: activities.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 150),
                        Center(
                          child: Text(
                            "No activity found",
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(14),
                      itemCount: activities.length,
                      itemBuilder: (context, index) {
                        final booking = activities[index];

                        final String name = booking["name"] ?? "Mechanic";
                        final String vehicleType =
                            booking["vehicleType"] ?? "Vehicle";
                        final String date = booking["date"] ?? "";
                        final String status = booking["status"] ?? "Pending";
                        final String mechanicName =
                            booking["mechanicName"] ?? "Not Assigned";

                        final Color statusColor = getStatusColor(status);
                        final String displayStatus = getDisplayStatus(status);

                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.12),
                                blurRadius: 10,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                height: 58,
                                width: 58,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1E5C63),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Icon(
                                  getVehicleIcon(vehicleType),
                                  color: Colors.white,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      name,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      formatDate(date),
                                      style: const TextStyle(
                                        color: Color(0xFF1E5C63),
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      "Vehicle: $vehicleType",
                                      style: const TextStyle(
                                        color: Colors.grey,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      "Mechanic: $mechanicName",
                                      style: const TextStyle(
                                        color: Colors.grey,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      "₹0 · $displayStatus",
                                      style: TextStyle(
                                        color: statusColor,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              ElevatedButton(
                                onPressed: () {
                                  rebookService(booking);
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF0F6A74),
                                  foregroundColor: Colors.white,
                                  elevation: 2,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(22),
                                  ),
                                ),
                                child: const Text(
                                  "Rebook",
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}