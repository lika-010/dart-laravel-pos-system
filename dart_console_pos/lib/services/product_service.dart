import '../models/product.dart';
import 'api_service.dart';

class ProductService {
  final ApiService api;

  ProductService(this.api);

  Future<List<Product>> getAll() async {
    final res = await api.get("products");
    final list = res is Map && res['data'] != null
        ? res['data']
        : res;

    return (list as List)
        .map((e) => Product.fromJson(e))
        .toList();
  }

  Future add(Map data) => api.post("products", data);

  Future update(int id, Map data) => api.put("products/$id", data);

  Future delete(int id) => api.delete("products/$id");

  Future<void> deleteProduct(int id) async {
    await delete(id);
  }

  Future<void> createProduct(Product product) async {
    await add({
      'name': product.name,
      'price': product.price,
      'stock': product.stock,
      'category_id': 1,
    });
  }

  Future<List<Product>> getProducts() async {
    return getAll();
  }

  Future<void> updateStock(int id, int stock) async {
    await update(id, {
      'stock': stock,
    });
  }

  Future<void> updateProduct(Product product) async {
    await update(product.id, {
      'name': product.name,
      'price': product.price,
      'stock': product.stock,
      'category_id': 1,
    });
  }

  Future<Product> getProductById(int id) async {
    final res = await api.get("products/$id");
    return Product.fromJson(res);
  }

  Future<List<Product>> searchProducts(String keyword) async {
    final lowerKeyword = keyword.toLowerCase();
    final products = await getAll();

    final id = int.tryParse(keyword);

    return products.where((product) {
      final matchesId = id != null && product.id == id;
      final matchesName = product.name.toLowerCase().contains(lowerKeyword);
      final matchesCategory = product.category?.toLowerCase().contains(lowerKeyword) ?? false;
      return matchesId || matchesName || matchesCategory;
    }).toList();
  }
}