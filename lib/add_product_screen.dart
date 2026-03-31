import 'package:flutter/material.dart';
import 'api_service.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key}); 

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final ApiService _apiService = ApiService();

  // CATEGORY SELECTION (Module 3 logic-kaga)
  String _selectedCategory = "Vegetables"; 
  final List<String> _categories = ["Vegetables", "Fruits", "Grains"];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add New Product"),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: "Product Name",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _priceController,
              decoration: const InputDecoration(
                labelText: "Price per kg",
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 15),
            
            // PUDHUSA SETHTHA DROPDOWN (Category select panna)
            DropdownButtonFormField<String>(
              value: _selectedCategory,
              decoration: const InputDecoration(
                labelText: "Category",
                border: OutlineInputBorder(),
              ),
              items: _categories.map((String category) {
                return DropdownMenuItem(
                  value: category,
                  child: Text(category),
                );
              }).toList(),
              onChanged: (String? newValue) {
                setState(() {
                  _selectedCategory = newValue!;
                });
              },
            ),
            
            const SizedBox(height: 30),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: () async {
                if (_nameController.text.isNotEmpty && _priceController.text.isNotEmpty) {
                  // Ippo category-ahyum sethu anuppurom (Error Fix!)
                  bool success = await _apiService.addProduct(
                    _nameController.text,
                    double.parse(_priceController.text),
                    _selectedCategory, // <--- Inga dhaan munnadi error vandhudhu
                  );
                  if (success && mounted) {
                    Navigator.pop(context, true); 
                  }
                }
              },
              child: const Text("List Product", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}