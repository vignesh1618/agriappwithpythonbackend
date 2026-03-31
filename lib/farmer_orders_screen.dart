import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class FarmerOrdersScreen extends StatefulWidget {
  const FarmerOrdersScreen({super.key});

  @override
  State<FarmerOrdersScreen> createState() => _FarmerOrdersScreenState();
}

class _FarmerOrdersScreenState extends State<FarmerOrdersScreen> {
  final ApiService apiService = ApiService();

  Future<List<dynamic>> fetchIncomingOrders() async {
    final prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('user_token');
    
    final response = await http.get(
      Uri.parse('${apiService.baseUrl}/orders/incoming-orders'),
      headers: {"Authorization": "Bearer $token"},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Incoming orders fetch panna mudiyala');
    }
  }

  Future<void> _updateStatus(int orderId, String newStatus) async {
    final prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('user_token');

    // Backend-la 'new_status' query parameter-ah use pannuradhal URL-ah ippadi mathirukken
    final response = await http.patch(
      Uri.parse('${apiService.baseUrl}/orders/$orderId/status?new_status=$newStatus'),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json"
      },
    );

    if (response.statusCode == 200) {
      setState(() {}); // UI-ah refresh panni pudhu status-ah kaattum
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Order status updated to $newStatus")),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to update status!")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // FIXED: 'app_appBar'-ah 'appBar'-nu mathiyaachu
      appBar: AppBar(
        title: const Text("Incoming Orders"),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: fetchIncomingOrders(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.green));
          } else if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text("No orders received yet.", style: TextStyle(color: Colors.grey)),
            );
          }

          return ListView.builder(
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final order = snapshot.data![index];
              return Card(
                elevation: 4,
                margin: const EdgeInsets.all(10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Order ID: #${order['id']}", 
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.orange.shade100,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              order['status'],
                              style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text("Product ID: ${order['product_id']}"),
                      Text("Quantity: ${order['quantity']} kg"),
                      Text("Total Amount: ₹${order['total_price']}", 
                        style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 15)),
                      const Divider(height: 25),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          PopupMenuButton<String>(
                            onSelected: (String status) => _updateStatus(order['id'], status),
                            itemBuilder: (context) => [
                              const PopupMenuItem(value: "Shipped", child: Text("Mark as Shipped")),
                              const PopupMenuItem(value: "Delivered", child: Text("Mark as Delivered")),
                              const PopupMenuItem(value: "Cancelled", child: Text("Cancel Order")),
                            ],
                            child: Chip(
                              label: const Text("Change Status", style: TextStyle(color: Colors.white)),
                              backgroundColor: Colors.green.shade600,
                              avatar: const Icon(Icons.edit, size: 16, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}