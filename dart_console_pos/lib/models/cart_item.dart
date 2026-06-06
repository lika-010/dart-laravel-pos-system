import 'product.dart';

class CartItem {
  Product product;
  int qty;

  CartItem({required this.product, required this.qty});

  double get total => product.price * qty;
}