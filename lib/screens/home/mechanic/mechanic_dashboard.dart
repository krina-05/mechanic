import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'mechanic_profile_screen.dart';
import 'mechanic_appointment.dart';
import 'mechanic_message.dart';

String mechanicId = "";

class MechanicDashboard extends StatefulWidget {
  const MechanicDashboard({super.key});

  @override
  State<MechanicDashboard> createState() => _MechanicDashboardState();
}

class _MechanicDashboardState extends State<MechanicDashboard> {
  int _currentIndex = 0;

  bool isLoading = true;
  List pendingBookings = [];
  List acceptedBookings = [];
  int newMessages = 0;

  final String baseUrl = "http://192.168.1.6:3000/api/booking";

  @override
  void initState() {
    super.initState();
    loadMechanicId();
  }

  Future<void> loadMechanicId() async {
    final prefs = await SharedPreferences.getInstance();
    mechanicId = prefs.getString("userId") ?? "";

    if (mechanicId.isEmpty) {
      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Mechanic ID not found. Please login again."),
        ),
      );
      return;
    }

    await fetchBookings();
  }

  Future<void> fetchBookings() async {
    setState(() {
      isLoading = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      String savedMechanicId = prefs.getString("userId") ?? "";

      final pendingResponse = await http.get(
        Uri.parse("$baseUrl/pending"),
      );

      final myJobsResponse = await http.get(
        Uri.parse("$baseUrl/mechanic/$savedMechanicId"),
      );

      if (pendingResponse.statusCode == 200 &&
          myJobsResponse.statusCode == 200) {
        final pendingData = jsonDecode(pendingResponse.body);
        final myJobsData = jsonDecode(myJobsResponse.body);

        List pending = pendingData["data"] ?? [];
        List myJobs = myJobsData["data"] ?? [];

        setState(() {
          pendingBookings = pending
              .where((b) =>
                  (b["status"] ?? "").toString().toLowerCase() == "pending")
              .toList();

          acceptedBookings = myJobs
              .where((b) =>
                  (b["status"] ?? "").toString().toLowerCase() == "accepted")
              .toList();

          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Failed to fetch bookings"),
          ),
        );
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error fetching bookings: $e"),
        ),
      );
    }
  }

  Future<void> updateBookingStatus(String bookingId, String action) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String savedMechanicId = prefs.getString("userId") ?? "";

      final response = await http.put(
        Uri.parse("$baseUrl/$action/$bookingId"),
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "mechanicId": savedMechanicId,
        }),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              action == "accept"
                  ? "Booking accepted successfully"
                  : "Booking rejected successfully",
            ),
          ),
        );

        await fetchBookings();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Failed to update booking"),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: $e"),
        ),
      );
    }
  }

  String formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString).toLocal();
      return "${date.day}/${date.month}/${date.year} • ${date.hour}:${date.minute.toString().padLeft(2, '0')}";
    } catch (e) {
      return dateString;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E5C63),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "Mechanic Finder",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: fetchBookings,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 10),
                    const Text(
                      "Welcome, Mechanic 👨‍🔧",
                      style:
                          TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      "Here’s your dashboard summary",
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 25),
                    Row(
                      children: [
                        dashboardCard(
                          pendingBookings.length.toString(),
                          "Pending Requests",
                          Icons.notifications_active,
                          const Color(0xFF1E5C63),
                        ),
                        const SizedBox(width: 12),
                        dashboardCard(
                          acceptedBookings.length.toString(),
                          "Accepted Jobs",
                          Icons.check_circle,
                          Colors.blue,
                        ),
                        const SizedBox(width: 12),
                        dashboardCard(
                          newMessages.toString(),
                          "New Messages",
                          Icons.message,
                          Colors.orange,
                        )
                      ],
                    ),
                    const SizedBox(height: 30),
                    const Text(
                      "Incoming Requests",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 15),
                    if (pendingBookings.isEmpty)
                      emptyCard("No pending requests right now")
                    else
                      ...pendingBookings.map((booking) => bookingRequestTile(booking)),
                    const SizedBox(height: 30),
                    const Text(
                      "Accepted Jobs",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 15),
                    if (acceptedBookings.isEmpty)
                      emptyCard("No accepted jobs yet")
                    else
                      ...acceptedBookings.map((booking) => acceptedJobTile(booking)),
                  ],
                ),
              ),
            ),

      // ✅ FIXED BOTTOM NAV
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: const Color(0xFF1E5C63),
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,

        onTap: (index) async {
          if (index == 1) {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const MechanicAppointmentScreen(),
              ),
            );
          }
          if (index == 2) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Please select a customer from Accepted Jobs to chat"),
              ),
            );
          }
          if (index == 3) {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const MechanicProfileScreen(),
              ),
            );
          }

          setState(() {
            _currentIndex = 0;
          });
        },

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: "Dashboard",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: "Appointments",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.message),
            label: "Messages",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: "Profile",
          ),
        ],
      ),
    );
  }

  Widget dashboardCard(String number, String title, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 10),
            Text(
              number,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget emptyCard(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(text),
    );
  }

  Widget bookingRequestTile(Map booking) {
    final String bookingId = booking["_id"] ?? "";
    final String name = booking["name"] ?? "Unknown Customer";
    final String vehicleType = booking["vehicleType"] ?? "Unknown Vehicle";
    final String date = booking["date"] ?? "";

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 26,
                backgroundImage: AssetImage("assets/images/profile.jpeg"),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(vehicleType),
                    Text(formatDate(date)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // ✅ FIXED BUTTONS
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E5C63),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: () {
                    updateBookingStatus(bookingId, "accept");
                  },
                  child: const Text("Accept"),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.grey,
                    side: const BorderSide(color: Colors.grey),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: () {
                    updateBookingStatus(bookingId, "reject");
                  },
                  child: const Text("Reject"),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget acceptedJobTile(Map booking) {
    final String name = booking["name"] ?? "Unknown Customer";
    final String vehicleType = booking["vehicleType"] ?? "Unknown Vehicle";
    final String date = booking["date"] ?? "";

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 26,
            backgroundImage: AssetImage("assets/images/profile.jpeg"),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(vehicleType),
                Text(formatDate(date)),
              ],
            ),
          ),
        // Inside acceptedJobTile(), we added a chat button so the mechanic
// connects to the correct customer's room:
  Column(
    children: [
      const Chip(
        label: Text("Accepted"),
        backgroundColor: Color(0xFF1E5C63),
        labelStyle: TextStyle(color: Colors.white),
      ),
      IconButton( // New Button!
        icon: const Icon(Icons.chat, color: Color(0xFF1E5C63)),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MechanicChatScreen(
                customerId: booking["customerId"], // Fixed!
                mechanicId: mechanicId,
                customerName: name,
              ),
            ),
          );
        },
      ),
    ],
  )

        ],
      ),
    );
  }
}
