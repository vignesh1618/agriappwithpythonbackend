import 'package:agriapp/api_service.dart';
import 'package:agriapp/product_list_screen.dart';
import 'package:agriapp/register_screen.dart'; // <--- IDHA MARAKKAMA SETHUKKONGA
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Farmer Login"), 
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView( // Keyboard open aana scroll aaga idhu nallathu
          child: Column(
            children: [
              // Unga screenshot-la irukkura andha Tractor icon (Optional)
              const Icon(Icons.agriculture, size: 100, color: Colors.green),
              const SizedBox(height: 20),
              
              TextField(
                controller: _emailController, 
                decoration: const InputDecoration(
                  labelText: "Email",
                  border: OutlineInputBorder(),
                )
              ),
              const SizedBox(height: 15),
              TextField(
                controller: _passwordController, 
                decoration: const InputDecoration(
                  labelText: "Password",
                  border: OutlineInputBorder(),
                ), 
                obscureText: true
              ),
              const SizedBox(height: 20),
              
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  minimumSize: const Size(double.infinity, 50), // Full width button
                ),
                onPressed: () async {
                  String? token = await ApiService().login(
                    _emailController.text, 
                    _passwordController.text
                  );
                  
                  if (token != null) {
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.setString('user_token', token);

                    if (mounted) {
                      Navigator.pushReplacement(
                        context, 
                        MaterialPageRoute(builder: (context) => const ProductListScreen())
                      );
                    }
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Login Failed! Check Email/Password"))
                    );
                  }
                },
                child: const Text("Login", style: TextStyle(color: Colors.white, fontSize: 16)),
              ),

              const SizedBox(height: 30),

              // --- REGISTER PAGE NAVIGATION LOGIC ---
              // Idhu dhaan unga mobile screen-la missing-aa irukku
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const RegisterScreen()),
                  );
                },
                child: const Text(
                  "Don't have an account? Register with Phone & OTP",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}