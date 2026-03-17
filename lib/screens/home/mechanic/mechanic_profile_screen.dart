import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:finder/services/mechanic_profile_service.dart';
import 'mechanic_personal_info_screen.dart';
import 'mechanic_settings_screen.dart';

class MechanicProfileScreen extends StatefulWidget {
  const MechanicProfileScreen({super.key});

  @override
  State<MechanicProfileScreen> createState() => _MechanicProfileScreenState();
}

class _MechanicProfileScreenState extends State<MechanicProfileScreen> {
  bool isLoading = true;

  String mechanicId = "";
  String name = "No Name";
  String phoneNo = "No Phone";
  String userEmail = "";
  String aadhaarNumber = "";

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    setState(() {
      isLoading = true;
    });

    final prefs = await SharedPreferences.getInstance();

    mechanicId = prefs.getString("mechanicId") ?? "";
    print("Saved mechanicId: $mechanicId");

    if (mechanicId.isNotEmpty) {
      try {
        final profile = await MechanicProfileService.getProfile(mechanicId);

        print("Mechanic profile response: $profile");

        setState(() {
          name = (profile["name"] ?? "").toString().isNotEmpty
              ? profile["name"].toString()
              : "No Name";

          phoneNo = (profile["phoneNo"] ?? "").toString().isNotEmpty
              ? profile["phoneNo"].toString()
              : "No Phone";

          userEmail = profile["userEmail"]?.toString() ?? "";
          aadhaarNumber = profile["aadhaarNumber"]?.toString() ?? "";
        });
      } catch (e) {
        print("Mechanic profile load error: $e");
      }
    } else {
      print("mechanicId is empty in SharedPreferences");
    }

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });
  }

  Widget profileTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.black87),
      title: Text(
        title,
        style: const TextStyle(fontSize: 17),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 18),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F3),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F5C63),
        elevation: 0,
        title: const Text(
          "Mechanic Profile",
          style: TextStyle(color: Colors.black87),
        ),
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    margin: const EdgeInsets.only(top: 18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 34,
                          backgroundColor: const Color(0xFF0F5C63),
                          child: Text(
                            name.isNotEmpty && name != "No Name"
                                ? name[0].toUpperCase()
                                : "M",
                            style: const TextStyle(
                              fontSize: 26,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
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
                              const SizedBox(height: 4),
                              Text(
                                phoneNo,
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  Container(
                    color: Colors.white,
                    child: Column(
                      children: [
                        profileTile(
                          icon: Icons.person_outline,
                          title: "Personal Information",
                          onTap: () async {
                            final updated = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const MechanicPersonalInfoScreen(),
                              ),
                            );

                            if (updated == true) {
                              loadProfile();
                            }
                          },
                        ),

                        const Divider(height: 1),

                        profileTile(
                          icon: Icons.settings_outlined,
                          title: "Settings",
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const MechanicSettingsScreen(),
                              ),
                            );
                          },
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