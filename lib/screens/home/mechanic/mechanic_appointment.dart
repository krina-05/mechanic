import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class MechanicAppointmentScreen extends StatefulWidget {
  const MechanicAppointmentScreen({super.key});

  @override
  State<MechanicAppointmentScreen> createState() =>
      _MechanicAppointmentScreenState();
}

class _MechanicAppointmentScreenState extends State<MechanicAppointmentScreen> {
  bool isLoading = true;
  List allBookings = [];

  final String baseUrl = "http://192.168.1.6:3000/api/booking";

  @override
  void initState() {
    super.initState();
    fetchAllBookings();
  }

Future<void> fetchAllBookings() async {
  setState(() {
    isLoading = true;
  });

  try {
    final prefs = await SharedPreferences.getInstance();
    String mechanicId = prefs.getString("userId") ?? "";

    final response = await http.get(
      Uri.parse("$baseUrl/mechanic/$mechanicId"),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      setState(() {
        allBookings = data["data"] ?? [];
        isLoading = false;
      });
    } else {
      setState(() {
        isLoading = false;
      });
    }
  } catch (e) {
    setState(() {
      isLoading = false;
    });
    print("Fetch bookings error: $e");
  }
}

  String formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString).toLocal();

      final String day = date.day.toString();
      final String month = _monthName(date.month);
      final String year = date.year.toString();

      int hour = date.hour;
      final String minute = date.minute.toString().padLeft(2, '0');
      final String amPm = hour >= 12 ? "PM" : "AM";

      hour = hour % 12;
      if (hour == 0) hour = 12;

      return "$month $day, $year • $hour:$minute $amPm";
    } catch (e) {
      return dateString;
    }
  }

  String _monthName(int month) {
    const months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec"
    ];
    return months[month - 1];
  }

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case "accepted":
      case "confirmed":
      case "confirm":
        return const Color(0xFF1E5C63);
      case "pending":
        return Colors.orange;
      case "rejected":
      case "reject":
      case "cancelled":
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String getDisplayStatus(String status) {
    switch (status.toLowerCase()) {
      case "accepted":
        return "Confirmed";
      case "confirmed":
        return "Confirmed";
      case "pending":
        return "Pending";
      case "rejected":
        return "Rejected";
      case "reject":
        return "Rejected";
      default:
        return status;
    }
  }

  String getCustomerName(Map booking) {
    if (booking["customerId"] is Map) {
      final customer = booking["customerId"];
      return customer["name"] ??
          customer["fullName"] ??
          customer["username"] ??
          booking["name"] ??
          "Unknown Customer";
    }

    return booking["name"] ??
        booking["customerName"] ??
        "Unknown Customer";
  }

  String getVehicleName(Map booking) {
    return booking["vehicleType"] ??
        booking["vehicleName"] ??
        booking["carModel"] ??
        "Unknown Vehicle";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E5C63),
        elevation: 0,
        foregroundColor: Colors.white,
        title: const Text(
          "Appointments",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: fetchAllBookings,
              child: allBookings.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 180),
                        Center(
                          child: Text(
                            "No appointments found",
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(18),
                      itemCount: allBookings.length,
                      itemBuilder: (context, index) {
                        final booking = allBookings[index];
                        return appointmentCard(booking);
                      },
                    ),
            ),
    );
  }

  Widget appointmentCard(Map booking) {
    final String customerName = getCustomerName(booking);
    final String vehicleName = getVehicleName(booking);
    final String date = booking["date"] ?? "";
    final String status = booking["status"] ?? "Pending";

    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 30,
            backgroundImage: AssetImage("assets/images/profile.jpeg"),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  customerName,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  vehicleName,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  formatDate(date),
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: getStatusColor(status),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Text(
              getDisplayStatus(status),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}