import 'package:flutter/material.dart';
import 'package:finder/services/user_services.dart';
import '../home/customer/customer_dashboard.dart';
import '../home/mechanic/mechanic_dashboard.dart';
import 'login_screen.dart'; // Single login screen
import 'package:geocoding/geocoding.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';

class UserRegistrationScreen extends StatefulWidget {
  const UserRegistrationScreen({super.key});

  @override
  State<UserRegistrationScreen> createState() => _UserRegistrationScreenState();
}

class _UserRegistrationScreenState extends State<UserRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();

  String role = "customer";

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController certificateController = TextEditingController();
  final TextEditingController aadhaarController = TextEditingController();
final TextEditingController locationController = TextEditingController();
File? mechanicImage;
final ImagePicker picker = ImagePicker();
  bool obscurePassword = true;
  bool isLoading = false;
Future<void> pickImage() async {
  final pickedFile =
      await picker.pickImage(source: ImageSource.camera);

  if (pickedFile != null) {
    setState(() {
      mechanicImage = File(pickedFile.path);
    });
  }
}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F5C63),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 30),
              CircleAvatar(
                radius: 40,
                backgroundColor: Colors.white,
                child: Icon(Icons.build, size: 40, color: Colors.teal.shade700),
              ),
              const SizedBox(height: 15),
              const Text(
                "Mechanic Finder",
                style: TextStyle(
                    fontSize: 24, color: Colors.white, fontWeight: FontWeight.bold),
              ),
              const Text(
                "Find mechanics near you",
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 30),

              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      const Text(
                        "Sign Up",
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 20),

                      TextFormField(
                        controller: nameController,
                        decoration: inputDecoration("Username", Icons.person),
                        validator: (value) =>
                            value == null || value.isEmpty ? "Enter username" : null,
                      ),
                      const SizedBox(height: 15),

                      TextFormField(
                        controller: emailController,
                        decoration: inputDecoration("Email", Icons.email),
                        validator: (value) =>
                            value == null || value.isEmpty ? "Enter email" : null,
                      ),
                      const SizedBox(height: 15),

                      TextFormField(
                        controller: phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: inputDecoration("Phone Number", Icons.phone),
                        validator: (value) =>
                            value == null || value.isEmpty ? "Enter phone number" : null,
                      ),
                      const SizedBox(height: 15),

                      TextFormField(
                        controller: passwordController,
                        obscureText: obscurePassword,
                        decoration: InputDecoration(
                          labelText: "Password",
                          prefixIcon: const Icon(Icons.lock),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                                obscurePassword ? Icons.visibility : Icons.visibility_off),
                            onPressed: () {
                              setState(() {
                                obscurePassword = !obscurePassword;
                              });
                            },
                          ),
                        ),
                        validator: (value) =>
                            value == null || value.isEmpty ? "Enter password" : null,
                      ),
                      const SizedBox(height: 20),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                       Radio(
  value: "customer",
  groupValue: role,
  onChanged: (value) {
    setState(() {
      role = value!;
    });
  },
),
const Text("Customer"),

Radio(
  value: "mechanic",
  groupValue: role,
  onChanged: (value) {
    setState(() {
      role = value!;
    });
  },
),
const Text("Mechanic"),
                        ],
                      ),

                    if (role == "mechanic") ...[
  const SizedBox(height: 15),

  /// Aadhaar Number
  TextFormField(
    controller: aadhaarController,
    keyboardType: TextInputType.number,
    decoration: inputDecoration("Aadhaar Number", Icons.credit_card),
    validator: (value) =>
        value == null || value.isEmpty ? "Enter Aadhaar Number" : null,
  ),

  const SizedBox(height: 15),

  /// Location
  TextFormField(
    controller: locationController,
    decoration: inputDecoration("Location", Icons.location_on),
    validator: (value) =>
        value == null || value.isEmpty ? "Enter Location" : null,
  ),

  const SizedBox(height: 15),

  /// Image Upload
  GestureDetector(
    onTap: pickImage,
    child: Container(
      height: 120,
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(12),
      ),
      child: mechanicImage == null
          ? const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.camera_alt, size: 40),
                Text("Upload Mechanic Photo"),
              ],
            )
          : ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                mechanicImage!,
                fit: BoxFit.cover,
              ),
            ),
    ),
  ),
],

                      const SizedBox(height: 20),

                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0F5C63),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                  onPressed: isLoading
    ? null
    : () async {
        if (_formKey.currentState!.validate()) {

          setState(() => isLoading = true);

          double? lat;
          double? lng;

          // ✅ Convert text location to lat/lng if mechanic
          if (role == "mechanic") {
            try {
              List<Location> locations =
                  await locationFromAddress(locationController.text.trim());

              lat = locations.first.latitude;
              lng = locations.first.longitude;

            } catch (e) {
              setState(() => isLoading = false);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Invalid location entered")),
              );
              return;
            }
          }

          bool success = await UserService.registerUser(
            name: nameController.text.trim(),
            userEmail: emailController.text.trim(),
            phoneNo: phoneController.text.trim(),
            password: passwordController.text.trim(),
            role: role,
            aadhaarNumber: role == "mechanic"
                ? aadhaarController.text.trim()
                : null,
            lat: lat,
            lng: lng,
          );

          setState(() => isLoading = false);

          if (success) {
final prefs = await SharedPreferences.getInstance();

prefs.setString("name", nameController.text.trim());
prefs.setString("phoneNo", phoneController.text.trim());
prefs.setString("userEmail", emailController.text.trim());
prefs.setString("role", role);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Registration Successful")),
            );

            if (role == "customer") {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => CustomerDashboard(),
                ),
              );
            } else {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => MechanicDashboard(),
                ),
              );
            }

          } else {

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Registration Failed")),
            );

          }
        }
      },
                          child: isLoading
                              ? const CircularProgressIndicator(color: Colors.white)
                              : const Text(
                                  "Sign Up",
                                  style: TextStyle(fontSize: 18),
                                ),
                        ),
                      ),

                      const SizedBox(height: 15),

                      /// Single Login Link
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("Already have an account? "),
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
  context,
  MaterialPageRoute(builder: (_) => UserLoginScreen()),
);
                            },
                            child: const Text(
                              "Login",
                              style: TextStyle(
                                  color: Colors.teal,
                                  fontWeight: FontWeight.bold,
                                  decoration: TextDecoration.underline),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}