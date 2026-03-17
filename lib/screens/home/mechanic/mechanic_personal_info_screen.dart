import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:finder/services/mechanic_profile_service.dart';

class MechanicPersonalInfoScreen extends StatefulWidget {
  const MechanicPersonalInfoScreen({super.key});

  @override
  State<MechanicPersonalInfoScreen> createState() =>
      _MechanicPersonalInfoScreenState();
}

class _MechanicPersonalInfoScreenState extends State<MechanicPersonalInfoScreen> {
  bool isLoading = true;

  String mechanicId = "";

  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController aadhaarController = TextEditingController();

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

    if (mechanicId.isNotEmpty) {
      try {
        final profile = await MechanicProfileService.getProfile(mechanicId);

        setState(() {
          nameController.text = profile["name"]?.toString() ?? "";
          phoneController.text = profile["phoneNo"]?.toString() ?? "";
          emailController.text = profile["userEmail"]?.toString() ?? "";
          aadhaarController.text = profile["aadhaarNumber"]?.toString() ?? "";
        });
      } catch (e) {
        print("Mechanic load profile error: $e");
      }
    }

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });
  }

  Future<void> saveProfile() async {
    if (mechanicId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Mechanic ID not found")),
      );
      return;
    }

    final success = await MechanicProfileService.updateProfile(
      mechanicId: mechanicId,
      name: nameController.text.trim(),
      phoneNo: phoneController.text.trim(),
      userEmail: emailController.text.trim(),
      aadhaarNumber: aadhaarController.text.trim(),
    );

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("name", nameController.text.trim());
    await prefs.setString("phoneNo", phoneController.text.trim());
    await prefs.setString("userEmail", emailController.text.trim());
    await prefs.setString("aadhaarNumber", aadhaarController.text.trim());

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Mechanic profile updated successfully")),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to update mechanic profile")),
      );
    }
  }

  Future<void> editField({
    required String title,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
  }) async {
    final tempController = TextEditingController(text: controller.text);

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Edit $title"),
        content: TextField(
          controller: tempController,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: "Enter $title",
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0F5C63),
            ),
            onPressed: () {
              setState(() {
                controller.text = tempController.text.trim();
              });
              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  Widget infoTile({
    required String title,
    required String value,
    required VoidCallback onTap,
    bool verified = false,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: Colors.grey.shade300),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          value.isEmpty ? "Add your $title" : value,
                          style: TextStyle(
                            fontSize: 15,
                            color: value.isEmpty ? Colors.grey : Colors.black54,
                          ),
                        ),
                      ),
                      if (verified) ...[
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.verified,
                          color: Colors.green,
                          size: 18,
                        ),
                      ]
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 18, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    aadhaarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F5C63),
        elevation: 0,
        title: const Text("Mechanic Personal Info"),
        actions: [
          TextButton(
            onPressed: saveProfile,
            child: const Text(
              "Save",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          )
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Mechanic Info",
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F5C63),
                      ),
                    ),
                    const SizedBox(height: 25),

                    Center(
                      child: CircleAvatar(
                        radius: 52,
                        backgroundColor: Colors.grey.shade300,
                        child: const Icon(
                          Icons.person,
                          size: 55,
                          color: Colors.white,
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    infoTile(
                      title: "Name",
                      value: nameController.text,
                      onTap: () => editField(
                        title: "Name",
                        controller: nameController,
                      ),
                    ),

                    infoTile(
                      title: "Phone number",
                      value: phoneController.text,
                      verified: true,
                      onTap: () => editField(
                        title: "Phone number",
                        controller: phoneController,
                        keyboardType: TextInputType.phone,
                      ),
                    ),

                    infoTile(
                      title: "Email",
                      value: emailController.text,
                      onTap: () => editField(
                        title: "Email",
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                      ),
                    ),

                    infoTile(
                      title: "Aadhaar Number",
                      value: aadhaarController.text,
                      onTap: () => editField(
                        title: "Aadhaar Number",
                        controller: aadhaarController,
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}