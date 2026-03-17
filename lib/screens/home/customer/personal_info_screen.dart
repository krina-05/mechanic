import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:finder/services/user_services.dart';

class PersonalInfoScreen extends StatefulWidget {
  const PersonalInfoScreen({super.key});

  @override
  State<PersonalInfoScreen> createState() => _PersonalInfoScreenState();
}

class _PersonalInfoScreenState extends State<PersonalInfoScreen> {
  bool isLoading = true;

  String userId = "";

  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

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
    userId = prefs.getString("userId") ?? "";

    if (userId.isNotEmpty) {
      try {
        final profile = await UserService.getProfile(userId);

        nameController.text = profile["name"] ?? "";
        phoneController.text = profile["phoneNo"] ?? "";
        emailController.text = profile["userEmail"] ?? "";
      } catch (e) {
        debugPrint("loadProfile error: $e");
      }
    }

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });
  }

  Future<void> saveProfile() async {
    if (userId.isEmpty) return;

    final success = await UserService.updateProfile(
      userId: userId,
      name: nameController.text.trim(),
      phoneNo: phoneController.text.trim(),
      userEmail: emailController.text.trim(),
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile updated successfully")),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to update profile")),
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
              controller.text = tempController.text.trim();
              Navigator.pop(context);
              setState(() {});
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F5C63),
        elevation: 0,
        title: const Text("Personal Info"),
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
                      "Personal Info",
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
                  ],
                ),
              ),
            ),
    );
  }
}