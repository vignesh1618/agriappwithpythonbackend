class Product {
  final int id;
  final String name;
  final String description; // Pudhusa seththathu
  final double price;
  final double stockQuantity; // stock_quantity-ah dynamic-aa mathiyachu
  final String unit;
  final String category; // category-ah null-la irundhu field-aa mathiyachu
  final int farmerId;
  final String farmerName; // Farmer details-ah display panna
  final String farmerPhone;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.stockQuantity,
    required this.unit,
    required this.category,
    required this.farmerId,
    required this.farmerName,
    required this.farmerPhone,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'],
      description: json['description'] ?? "",
      price: json['price'].toDouble(),
      // Backend-la namba 'stock_quantity' nu kuduthurukkom
      stockQuantity: (json['stock_quantity'] ?? 0.0).toDouble(),
      unit: json['unit'] ?? "kg",
      category: json['category'] ?? "General",
      farmerId: json['farmer_id'],
      // Backend relationship-la irundhu farmer details edukkurom
      farmerName: json['farmer'] != null ? json['farmer']['name'] : "Unknown Farmer",
      farmerPhone: json['farmer'] != null ? json['farmer']['phone'] : "No Contact",
    );
  }
}