import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'api_service.dart';
import 'product_model.dart';
import 'login_screen.dart';
import 'add_product_screen.dart';
import 'my_orders_screen.dart'; // Step 4 dashboard-kku mukkhiyam

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final ApiService apiService = ApiService();
  String _searchQuery = ""; 
  bool _isSearching = false; 

  String _selectedCategory = "All";
  final List<String> _categories = ["All", "Vegetables", "Fruits", "Grains"];

  String? userName;
  String? userEmail;
  String? userPhone;
  String? userRole; 
  
  File? _profileImage;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadUserProfile(); 
  }

  // Identity & Access Management: Role-ah fetch pannudhu
  _loadUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('user_token');

    if (token != null) {
      final profile = await apiService.getProfile(token);
      if (profile != null) {
        setState(() {
          userName = profile['name'];
          userEmail = profile['email'];
          userPhone = profile['phone'];
          userRole = profile['role']; // Inga dhaan 'customer' or 'farmer' varum
        });
      }
    }
  }

  // Farmer Details & Order Popup
  void _showProductDetails(Product product) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Text(product.name, style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Category: ${product.category}"),
            const Divider(),
            const Text("Farmer Details:", style: TextStyle(fontWeight: FontWeight.bold)),
            Text("Name: ${product.farmerName}"), 
            Text("Phone: ${product.farmerPhone}"), 
            const SizedBox(height: 10),
            const Text("Bio: Organic farming expert from Tiruchi.", style: TextStyle(fontStyle: FontStyle.italic)),
          ],
        ),
        actions: [
          if (userRole == "customer") 
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _placeOrder(product.id);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              child: const Text("Place Order"),
            ),
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Close")),
        ],
      ),
    );
  }

  void _placeOrder(int productId) async {
    final prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('user_token');

    if (token != null) {
      bool success = await apiService.placeOrder(token, productId, 1);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Order Placed Successfully!")),
        );
        setState(() {}); // Stock refresh panna
      }
    }
  }

  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _profileImage = File(pickedFile.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _isSearching 
          ? TextField(
              autofocus: true,
              decoration: const InputDecoration(
                hintText: "Search products...",
                border: InputBorder.none,
                hintStyle: TextStyle(color: Colors.white60),
              ),
              style: const TextStyle(color: Colors.white),
              onChanged: (query) {
                setState(() {
                  _searchQuery = query.toLowerCase();
                });
              },
            )
          : const Text("Smart Agri Marketplace"),
        backgroundColor: Colors.green,
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) _searchQuery = ""; 
              });
            },
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader( 
              decoration: const BoxDecoration(color: Colors.green),
              accountName: Text(userName ?? "Loading..."), 
              accountEmail: Text("Role: ${userRole ?? 'Fetching...'}"), 
              currentAccountPicture: GestureDetector(
                onTap: _pickImage,
                child: CircleAvatar(
                  backgroundColor: Colors.white,
                  backgroundImage: _profileImage != null ? FileImage(_profileImage!) : null,
                  child: _profileImage == null 
                    ? const Icon(Icons.camera_alt, size: 30, color: Colors.green) 
                    : null,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text("Home"),
              onTap: () => Navigator.pop(context),
            ),
            if (userRole == "customer")
              ListTile(
                leading: const Icon(Icons.shopping_bag),
                title: const Text("My Orders"),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const MyOrdersScreen()));
                },
              ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text("Logout"),
              onTap: () async {
                final prefs = await SharedPreferences.getInstance();
                await prefs.remove('user_token');
                if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
              },
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 5),
            child: Row(
              children: _categories.map((cat) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: _selectedCategory == cat,
                    onSelected: (selected) {
                      setState(() {
                        _selectedCategory = cat;
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Product>>(
              future: apiService.fetchProducts(category: _selectedCategory),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                
                final products = snapshot.data!.where((p) => 
                  p.name.toLowerCase().contains(_searchQuery)).toList();

                return ListView.builder(
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return Card(
                      margin: const EdgeInsets.all(8.0),
                      child: ListTile(
                        onTap: () => _showProductDetails(product), 
                        leading: const Icon(Icons.agriculture, color: Colors.green),
                        title: Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text("₹${product.price} | Stock: ${product.stockQuantity}"),
                        trailing: userRole == "customer" 
                          ? ElevatedButton(
                              onPressed: () => _placeOrder(product.id),
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                              child: const Text("Buy", style: TextStyle(color: Colors.white)),
                            )
                          : IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () async {
                                if (await apiService.deleteProduct(product.id)) setState(() {}); 
                              },
                            ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: userRole == "farmer" 
        ? FloatingActionButton(
            onPressed: () async {
              if (await Navigator.push(context, MaterialPageRoute(builder: (context) => const AddProductScreen())) == true) {
                setState(() {});
              }
            },
            backgroundColor: Colors.green,
            child: const Icon(Icons.add, color: Colors.white),
          )
        : null,
    );
  }
}