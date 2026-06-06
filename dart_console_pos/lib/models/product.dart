class Product {
  int id;
  String name;
  double price;
  int stock;
  String? category;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.stock,
    this.category,
  });

  factory Product.fromJson(Map json) {
    final categoryData = json['category'];
    String? category;

    if (categoryData is Map && categoryData['name'] != null) {
      category = categoryData['name'].toString();
    } else if (categoryData is String) {
      category = categoryData;
    }

    return Product(
      id: json['id'],
      name: json['name'],
      price: double.parse(json['price'].toString()),
      stock: json['stock'],
      category: category,
    );
  }
}