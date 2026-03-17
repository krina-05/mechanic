import 'package:flutter/material.dart';
import 'package:finder/services/user_services.dart';
import 'user_screen.dart';
import '../home/customer/customer_dashboard.dart';
import '../home/mechanic/mechanic_dashboard.dart';
import 'package:shared_preferences/shared_preferences.dart';
class UserLoginScreen extends StatefulWidget {
  const UserLoginScreen({super.key});

  @override
  State<UserLoginScreen> createState() => _UserLoginScreenState();
}

class _UserLoginScreenState extends State<UserLoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  String role = "Customer"; // Default role
  bool obscurePassword = true;
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F5C63),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 40),

              const CircleAvatar(
                radius: 40,
                backgroundColor: Colors.white,
                child: Icon(Icons.build, size: 40, color: Color(0xFF0F5C63)),
              ),
              const SizedBox(height: 15),

              const Text("Mechanic Finder",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold)),
              const Text("Find mechanics near you",
                  style: TextStyle(color: Colors.white70)),
              const SizedBox(height: 30),

              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Column(
                  children: [
                    const Text("Welcome Back",
                        style: TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),

                    /// Email
                    TextField(
                      controller: emailController,
                      decoration: InputDecoration(
                        labelText: "Email Address",
                        prefixIcon: const Icon(Icons.email),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),

                    /// Password
                    TextField(
                      controller: passwordController,
                      obscureText: obscurePassword,
                      decoration: InputDecoration(
                        labelText: "Password",
                        prefixIcon: const Icon(Icons.lock),
                        suffixIcon: IconButton(
                          icon: Icon(obscurePassword
                              ? Icons.visibility
                              : Icons.visibility_off),
                          onPressed: () {
                            setState(() {
                              obscurePassword = !obscurePassword;
                            });
                          },
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    /// Role selection
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Radio(
                          value: "Customer",
                          groupValue: role,
                          onChanged: (value) {
                            setState(() {
                              role = value!;
                            });
                          },
                        ),
                        const Text("Customer"),
                        const SizedBox(width: 20),
                        Radio(
                          value: "Mechanic",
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

                    const SizedBox(height: 20),

                    /// Sign In button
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
        if (emailController.text.isEmpty ||
            passwordController.text.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text("Please enter email and password")),
          );
          return;
        }

        setState(() {
          isLoading = true;
        });

        final result = await UserService.loginUser(
          email: emailController.text.trim(),
          password: passwordController.text.trim(),
          role: role,
        );

        setState(() {
          isLoading = false;
        });

        if (result["success"] == true) {
        final prefs = await SharedPreferences.getInstance();

prefs.setString("name", result["name"] ?? "");
prefs.setString("phoneNo", result["phoneNo"] ?? "");
prefs.setString("userEmail", result["userEmail"] ?? "");
prefs.setString("userId", result["userId"] ?? "");
prefs.setString("role", result["role"] ?? "");

if (result["mechanicId"] != null) {
  prefs.setString("mechanicId", result["mechanicId"]);
}
ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(result["message"] ?? "Login Successful")),
  );
          

          if (role == "Customer") {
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
            SnackBar(
              content: Text(
                result["message"] ?? "Invalid Email, Password or Role",
              ),
            ),
          );
        }
      },
                        child: isLoading
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Text("Sign In", style: TextStyle(fontSize: 18)),
                      ),
                    ),

                    const SizedBox(height: 15),

                    const Text("or"),

                    const SizedBox(height: 10),

                    /// Google login button
                  OutlinedButton.icon(
  onPressed: () async {
    bool success = await UserService.loginWithGoogle();
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Login Successful")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Google Login Failed")),
      );
    }
  },
  icon: const Icon(Icons.g_mobiledata, size: 28),
  label: const Text("Continue with Google"),
  style: OutlinedButton.styleFrom(
    minimumSize: const Size(double.infinity, 50),
  ),
),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              /// Signup link
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Don't have an account? ",
                    style: TextStyle(color: Colors.white),
                  ),
                  GestureDetector(
                    onTap: () {
                     Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => UserRegistrationScreen(),
  ),
);
                    },
                    child: const Text(
                      "Sign Up",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}