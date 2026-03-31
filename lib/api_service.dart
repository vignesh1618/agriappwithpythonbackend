import 'dart:convert';
import 'package:http/http.dart' as http;
import 'product_model.dart';

class ApiService {
  // LAPTOP WEB TESTING: Web-la run panna '127.0.0.1' (localhost) thaan sariyaana URL
  final String baseUrl = "http://127.0.0.1:8000"; 
  //final String baseUrl = "http://192.168.43.89:8000";

  // 1. REGISTER - Register logic DB-la store aaga idhu sariyaa irukkanum
  Future<bool> register(String name, String email, String phone, String password, String role) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "name": name,
          "email": email,
          "phone": phone,
          "password": password,
          "role": role 
        }),
      );
      
      // Laptop terminal-la enna status varudhu nu check panna idhu mukkhiyam
      print("Register Status Code: ${response.statusCode}");
      print("Register Response Body: ${response.body}");
      
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print("Register Error: $e");
      return false;
    }
  }

  // 2. FETCH PRODUCTS
  Future<List<Product>> fetchProducts({String? category}) async {
    final response = await http.get(Uri.parse('$baseUrl/products/'));

    if (response.statusCode == 200) {
      List jsonResponse = json.decode(response.body);
      List<Product> products = jsonResponse.map((data) => Product.fromJson(data)).toList();
      
      if (category != null && category != "All") {
        return products.where((p) => p.category == category).toList();
      }
      return products;
    } else {
      throw Exception('Products load aagala!');
    }
  }

  // 3. LOGIN
  Future<String?> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        body: {
          'username': email, 
          'password': password,
        },
      );
      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        return data['access_token']; 
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // 4. PLACE ORDER
  Future<bool> placeOrder(String token, int productId, int quantity) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/orders/'),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json"
        },
        body: jsonEncode({
          "product_id": productId,
          "quantity": quantity
        }),
      );
      return response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  // 5. ADD PRODUCT
  Future<bool> addProduct(String name, double price, String category) async {
    try {
      final url = Uri.parse('$baseUrl/products/').replace(queryParameters: {
        "product_name": name, 
        "price": price.toString(),
        "category": category, 
        "farmer_id": "1", 
      });

      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // 6. DELETE PRODUCT
  Future<bool> deleteProduct(int productId) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/products/$productId'));
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      return false;
    }
  }

  // 7. GET PROFILE
  Future<Map<String, dynamic>?> getProfile(String token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/auth/me'),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json"
        },
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}