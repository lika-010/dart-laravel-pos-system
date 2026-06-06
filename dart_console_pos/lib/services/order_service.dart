import '../models/order.dart';
import '../services/api_service.dart';

class OrderService {
  final ApiService api;

  OrderService(this.api);

  Future<int> createOrder({required List<Map<String, dynamic>> items, required double total}) async {
    final res = await api.post("orders", {
      "items": items,
      "total": total,
    });
    return res['id'];
  }

  Future<List<Order>> getOrders() async {
    final res = await api.get("orders");
    if (res is List) {
      return res.map((item) => Order.fromJson(item as Map<String, dynamic>)).toList();
    }
    return [];
  }

  Future<Order?> getOrderById(int id) async {
    try {
      final res = await api.get("orders/$id");
      return Order.fromJson(res as Map<String, dynamic>);
    } catch (e) {
      final msg = e.toString();
      if (msg.contains('(404)')) {
        return null;
      }
      rethrow;
    }
  }
}