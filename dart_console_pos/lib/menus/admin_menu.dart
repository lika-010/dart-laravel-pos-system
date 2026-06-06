import 'dart:io';
import '../services/product_service.dart';
import '../services/order_service.dart';
import '../models/product.dart';
import 'dart:async';

class AdminMenu {
  final ProductService productService;
  final OrderService orderService;

  AdminMenu(this.productService, this.orderService);

   Future<bool> run() async {
    while (true) {
      showMenu();

      stdout.write("\nSelect option: ");
      final choice = stdin.readLineSync();

      switch (choice) {
        case '1':
          await viewProducts();
          break;

        case '2':
          await searchProducts();
          break;

        case '3':
          await addProduct();
          break;

        case '4':
          await editProduct();
          break;

        case '5':
          await updateStock();
          break;

        case '6':
          await deleteProduct();
          break;

        case '7':
          await viewAllOrders();
          break;

        case '0':
          print("Goodbye Admin 👋");
          return false;

        case 'l':
        case 'L':
          // logout: clear API token and return to login
          productService.api.token = null;
          orderService.api.token = null;
          print("Logged out.");
          return true;

        default:
          print("Invalid option!");
      }
    }
  }

  // =========================================================
  // MENU UI
  // =========================================================
  void showMenu() {
  print('''
╭─────────────────────────────────────╮
│        ⚙️ ADMIN DASHBOARD            │
├─────────────────────────────────────┤
│ PRODUCT MANAGEMENT                  │
│                                     │
│  1 → View Products                  │
│  2 → Search Products                │
│  3 → Add Product                    │
│  4 → Edit Product                   │
│  5 → Update Stock                   │
│  6 → Delete Product                 │
├─────────────────────────────────────┤
│ ORDER MANAGEMENT                    │
│                                     │
│  7 → View All Orders                │
├─────────────────────────────────────┤
│ ACCOUNT                             │
│                                     │
│  L → Logout                         │
│  0 → Exit                           │
╰─────────────────────────────────────╯
''');
}

  static String readLine(String prompt, {bool allowEmpty = false}) {
    while (true) {
      stdout.write(prompt);
      final input = stdin.readLineSync();
      if (input == null) {
        print("Input was empty. Please try again.");
        continue;
      }
      final trimmed = input.trim();
      if (trimmed.isEmpty && !allowEmpty) {
        print("Input cannot be empty. Please try again.");
        continue;
      }
      return trimmed;
    }
  }

  static int readPositiveInt(String prompt) {
    while (true) {
      final raw = readLine(prompt);
      final value = int.tryParse(raw);
      if (value == null || value <= 0) {
        print("Please enter a valid number greater than 0.");
        continue;
      }
      return value;
    }
  }

  static double readPositiveDouble(String prompt) {
    while (true) {
      final raw = readLine(prompt);
      final value = double.tryParse(raw);
      if (value == null || value < 0) {
        print("Please enter a valid value.");
        continue;
      }
      return value;
    }
  }

  static void pause() {
    stdout.write("\nPress Enter to continue...");
    stdin.readLineSync();
  }

  // =========================================================
  // VIEW PRODUCTS
  // =========================================================
  Future<void> viewProducts() async {
  try {
    final products = await productService.getProducts();

    print("\n==============================================================");
    print("                      PRODUCT LIST");
    print("==============================================================");

    if (products.isEmpty) {
      print("No products available.");
    } else {
      print(
          "| ID  | NAME                     | PRICE      | STOCK |");
      print(
          "--------------------------------------------------------------");

      for (var p in products) {
        print(
          "| ${p.id.toString().padRight(3)} "
          "| ${p.name.padRight(24)} "
          "| \$${p.price.toStringAsFixed(2).padLeft(8)} "
          "| ${p.stock.toString().padLeft(5)} |",
        );
      }

      print("--------------------------------------------------------------");
      print("Total Products: ${products.length}");
    }
  } catch (e) {
    print("\n❌ Could not load products: $e");
  }

  pause();
}

  // =========================================================
  // SEARCH PRODUCTS
  // =========================================================
  Future<void> searchProducts() async {
  final keyword = AdminMenu.readLine("🔍 Enter keyword: ");

  try {
    final results = await productService.searchProducts(keyword);

    print("\n==============================================================");
    print("                    SEARCH RESULTS");
    print("==============================================================");
    print("Keyword: $keyword\n");

    if (results.isEmpty) {
      print("❌ No products found matching '$keyword'.");
    } else {
      print(
          "| ID  | NAME                     | PRICE      | CATEGORY      |");
      print(
          "----------------------------------------------------------------");

      for (var p in results) {
        print(
          "| ${p.id.toString().padRight(3)} "
          "| ${p.name.padRight(24)} "
          "| \$${p.price.toStringAsFixed(2).padLeft(8)} "
          "| ${(p.category ?? 'N/A').padRight(13)} |",
        );
      }

      print(
          "----------------------------------------------------------------");
      print("Found ${results.length} product(s).");
    }
  } catch (e) {
    print("\n❌ Could not search products: $e");
  }

  AdminMenu.pause();
}

  // =========================================================
  // ADD PRODUCT
  // =========================================================
  Future<void> addProduct() async {
    final name = readLine("Name: ");
    final price = readPositiveDouble("Price: ");
    final stock = readPositiveInt("Stock: ");
    final category = readLine("Category: ", allowEmpty: true);

    try {
      await productService.createProduct(
        Product(
          id: 0,
          name: name,
          price: price,
          stock: stock,
          category: category,
        ),
      );
      print("Product added successfully!");
    } catch (e) {
      print("Add failed: $e");
    }
    pause();
  }

  // =========================================================
  // EDIT PRODUCT
  // =========================================================
  Future<void> editProduct() async {
    final id = readPositiveInt("Enter Product ID: ");
    final name = readLine("New Name: ");
    final price = readPositiveDouble("New Price: ");
    final category = readLine("New Category: ", allowEmpty: true);

    try {
      await productService.updateProduct(
        Product(
          id: id,
          name: name,
          price: price,
          stock: 0,
          category: category,
        ),
      );
      print("Product updated successfully!");
    } catch (e) {
      print("Update failed: $e");
    }
    pause();
  }

  // =========================================================
  // UPDATE STOCK ONLY
  // =========================================================
  Future<void> updateStock() async {
    final id = readPositiveInt("Product ID: ");
    final stock = readPositiveInt("New Stock: ");

    try {
      await productService.updateStock(id, stock);
      print("Stock updated successfully!");
    } catch (e) {
      print("Stock update failed: $e");
    }
    pause();
  }

  // =========================================================
  // DELETE PRODUCT
  // =========================================================
  Future<void> deleteProduct() async {
    final id = readPositiveInt("Enter Product ID: ");

    try {
      await productService.deleteProduct(id);
      print("Product deleted successfully!");
    } catch (e) {
      print("Delete failed: $e");
    }
    pause();
  }

  // =========================================================
  // 7. VIEW ALL ORDERS
  // =========================================================
  Future<void> viewAllOrders() async {
  try {
    final orders = await orderService.getOrders();

    print('''
==================================================
                ORDERS DASHBOARD
==================================================
''');

    if (orders.isEmpty) {
      print("No orders found.\n");
    } else {
      print("ID       | TOTAL     | ITEMS");
      print("------------------------------------------");

      for (var order in orders) {
        print(
          "${order.id.toString().padRight(8)} | "
          "${order.total.toStringAsFixed(2).padLeft(10)} | "
          "${order.items.length}"
        );
      }
    }

    print("\n==================================================");
  } catch (e) {
    print("Error: $e");
  }

  pause();
}
}