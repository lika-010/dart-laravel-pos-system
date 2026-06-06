class OrderItem {
  final int id;
  final int productId;
  final String productName;
  final int quantity;
  final double price;

  OrderItem({
    required this.id,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.price,
  });

  double get subtotal => quantity * price;

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    final product = json['product'];
    final productName = product is Map
        ? (product['name']?.toString() ?? 'Product ${json['product_id']}')
        : (json['name']?.toString() ?? 'Product ${json['product_id']}');

    return OrderItem(
      id: json['id'],
      productId: json['product_id'],
      productName: productName,
      quantity: json['quantity'],
      price: double.parse(json['price'].toString()),
    );
  }
}
