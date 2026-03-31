import 'package:flutter/material.dart';
import 'api_service.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final ApiService apiService = ApiService(); 
  bool _isOtpSent = false;
  bool _isLoading = false;

  // STEP 2: Role selection variable - Default-ah customer
  String _selectedRole = "customer"; 

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Register Account"), 
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: "Full Name", border: OutlineInputBorder()),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: "Email Address", border: OutlineInputBorder()),
              ),
              const SizedBox(height: 15),
              
              TextField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: "Phone Number",
                  prefixText: "+91 ",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
                enabled: !_isOtpSent,
              ),
              const SizedBox(height: 15),

              // ROLE SELECTION RADIO BUTTONS
              const Align(
                alignment: Alignment.centerLeft,
                child: Text("Register as:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
              ),
              Row(
                children: [
                  Expanded(
                    child: RadioListTile(
                      title: const Text("Customer", style: TextStyle(fontSize: 14)),
                      value: "customer",
                      groupValue: _selectedRole,
                      onChanged: (val) => setState(() => _selectedRole = val.toString()),
                    ),
                  ),
                  Expanded(
                    child: RadioListTile(
                      title: const Text("Farmer", style: TextStyle(fontSize: 14)),
                      value: "farmer",
                      groupValue: _selectedRole,
                      onChanged: (val) => setState(() => _selectedRole = val.toString()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),

              if (_isOtpSent) ...[
                TextField(
                  controller: _otpController,
                  decoration: const InputDecoration(
                    labelText: "Enter 4-digit OTP",
                    border: OutlineInputBorder(),
                    helperText: "Use 1234 for testing",
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 15),
              ],

              TextField(
                controller: _passwordController,
                decoration: const InputDecoration(labelText: "Password", border: OutlineInputBorder()),
                obscureText: true,
              ),
              const SizedBox(height: 30),

              _isLoading 
              ? const CircularProgressIndicator() 
              : ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  minimumSize: const Size(double.infinity, 50),
                ),
                onPressed: () async {
                  if (!_isOtpSent) {
                    if (_phoneController.text.length == 10) {
                      setState(() => _isOtpSent = true);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("OTP Sent (Use 1234)")),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Enter a valid 10-digit number")),
                      );
                    }
                  } else {
                    if (_otpController.text == "1234") { 
                      setState(() => _isLoading = true);
                      
                      try {
                        // ROLE-AHYUM SETHU ANUPPUROM
                        bool isRegistered = await apiService.register(
                          _nameController.text,
                          _emailController.text,
                          _phoneController.text,
                          _passwordController.text,
                          _selectedRole, // Role dynamic-aa anuppurom
                        );

                        setState(() => _isLoading = false);

                        if (isRegistered && mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Registration Successful! Please Login.")),
                          );
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (context) => const LoginScreen()),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Registration Failed! Email/Phone already exists.")),
                          );
                        }
                      } catch (e) {
                        setState(() => _isLoading = false);
                        print("Error: $e");
                      }
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Invalid OTP!")),
                      );
                    }
                  }
                },
                child: Text(
                  _isOtpSent ? "Verify & Register" : "Send OTP", 
                  style: const TextStyle(color: Colors.white, fontSize: 16)
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}