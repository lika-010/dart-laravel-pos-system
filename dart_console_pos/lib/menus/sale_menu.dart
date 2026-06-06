import 'dart:io';
import '../models/cart_item.dart';
import '../services/product_service.dart';
import '../services/order_service.dart';
import '../menus/admin_menu.dart';

class SaleMenu {
  final ProductService productService;
  final OrderService orderService;

  List<CartItem> cart = [];

  SaleMenu(this.productService, this.orderService);

  // =========================================================
  // MAIN LOOP
  // =========================================================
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
          await addToCart();
          break;

        case '4':
          viewCart();
          break;

        case '5':
          updateCartQuantity();
          break;

        case '6':
          removeFromCart();
          break;

        case '7':
          clearCart();
          break;

        case '8':
          await checkout();
          break;

        case '9':
          await viewOrders();
          break;

        case '10':
          await viewOrderDetails();
          break;

        case '11':
          await viewProductDetails();
          break;

        case '0':
          print("Goodbye Sale 👋");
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
│          🛍 SALE DASHBOARD           │
├─────────────────────────────────────┤
│ PRODUCTS                            │
│  1 → View Products                  │
│  2 → Search Products                │
│ 11 → Product Details                │
├─────────────────────────────────────┤
│ CART                                │
│  3 → Add to Cart                    │
│  4 → View Cart                      │
│  5 → Update Quantity                │
│  6 → Remove Item                    │
│  7 → Clear Cart                     │
├─────────────────────────────────────┤
│ ORDERS                              │
│  8 → Checkout                       │
│  9 → View Orders                    │
│ 10 → Order Details                  │
├─────────────────────────────────────┤
│ ACCOUNT                             │
│  L → Logout                         │
│  0 → Exit                           │
╰─────────────────────────────────────╯
''');
}

  // String _readLine(String prompt, {bool allowEmpty = false}) {
  //   while (true) {
  //     stdout.write(prompt);
  //     final input = stdin.readLineSync();
  //     if (input == null) {
  //       print("Input was empty. Please try again.");
  //       continue;
  //     }
  //     final trimmed = input.trim();
  //     if (trimmed.isEmpty && !allowEmpty) {
  //       print("Input cannot be empty. Please try again.");
  //       continue;
  //     }
  //     return trimmed;
  //   }
  // }

  // int _readPositiveInt(String prompt) {
  //   while (true) {
  //     final raw = _readLine(prompt);
  //     final value = int.tryParse(raw);
  //     if (value == null || value <= 0) {
  //       print("Please enter a valid number greater than 0.");
  //       continue;
  //     }
  //     return value;
  //   }
  // }

  // void _pause() {
  //   stdout.write("\nPress Enter to continue...");
  //   stdin.readLineSync();
  // }


  // =========================================================
  // 1. VIEW PRODUCTS (API)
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

  AdminMenu.pause();
}

  // =========================================================
  // 2. SEARCH PRODUCTS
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
  // 3. ADD TO CART (LOCAL)
  // =========================================================
  Future<void> addToCart() async {
    while (true) {
      final id = AdminMenu.readPositiveInt("Product ID: ");
      try {
        final product = await productService.getProductById(id);

        final qty = AdminMenu.readPositiveInt("Quantity: ");
        final existing = cart.indexWhere((item) => item.product.id == id);

        if (existing != -1) {
          cart[existing].qty += qty;
        } else {
          cart.add(CartItem(product: product, qty: qty));
        }

        print("Added ${product.name} x$qty to cart!");
        break;
      } catch (e) {
        print("Could not add product to cart: $e");
        final retry = AdminMenu.readLine("Try another product ID? (y/N): ", allowEmpty: true).toLowerCase();
        if (retry != 'y') {
          break;
        }
      }
    }
    AdminMenu.pause();
  }

  // =========================================================
  // 4. VIEW CART
  // =========================================================
  void viewCart() {
  print("\n╔════════════════════════════════════════╗");
  print("║               SHOPPING CART           ║");
  print("╚════════════════════════════════════════╝");

  if (cart.isEmpty) {
    print("\n🛒 Cart is empty");
    print("Add products to start selling.");
    AdminMenu.pause();
    return;
  }

  print("\n╔════╦══════════════════════╦═════╦══════════════╗");
  print("║ NO ║ PRODUCT              ║ QTY ║ SUBTOTAL     ║");
  print("╠════╬══════════════════════╬═════╬══════════════╣");

  int index = 1;

  for (var item in cart) {
    final name = item.product.name.length > 20
        ? item.product.name.substring(0, 17) + "..."
        : item.product.name;

    print(
      "║ ${index.toString().padRight(2)} "
      "║ ${name.padRight(20)} "
      "║ ${item.qty.toString().padLeft(3)} "
      "║ \$${item.total.toStringAsFixed(2).padLeft(11)} ║",
    );

    index++;
  }

  print("╚════╩══════════════════════╩═════╩══════════════╝");

  print("\n💰 TOTAL SUMMARY");
  print("────────────────────────────────────────");
  print("Total Items : ${cart.length}");
  print("Grand Total : \$${total.toStringAsFixed(2)}");
  print("────────────────────────────────────────");

  AdminMenu.pause();
}

  // =========================================================
  // 5. UPDATE CART QTY
  // =========================================================
  void updateCartQuantity() {
    if (cart.isEmpty) {
      print("Cart is empty, nothing to update.");
      AdminMenu.pause();
      return;
    }

    while (true) {
      final id = AdminMenu.readPositiveInt("Product ID to update: ");
      final index = cart.indexWhere((item) => item.product.id == id);
      if (index == -1) {
        print("Product not found in cart.");
        final retry = AdminMenu.readLine("Try another ID? (y/N): ", allowEmpty: true).toLowerCase();
        if (retry != 'y') {
          break;
        }
        continue;
      }

      final qty = AdminMenu.readPositiveInt("New Quantity: ");
      cart[index].qty = qty;
      print("Updated ${cart[index].product.name} quantity to $qty.");
      break;
    }
    AdminMenu.pause();
  }

  // =========================================================
  // 6. REMOVE ITEM
  // =========================================================
  void removeFromCart() {
    if (cart.isEmpty) {
      print("Cart is empty, nothing to remove.");
      AdminMenu.pause();
      return;
    }

    while (true) {
      final id = AdminMenu.readPositiveInt("Product ID to remove: ");
      final initialLength = cart.length;
      cart.removeWhere((item) => item.product.id == id);
      if (cart.length < initialLength) {
        print("Item removed from cart.");
        break;
      }
      print("Item not found in cart.");
      final retry = AdminMenu.readLine("Try another ID? (y/N): ", allowEmpty: true).toLowerCase();
      if (retry != 'y') {
        break;
      }
    }
    AdminMenu.pause();
  }

  // =========================================================
  // 7. CLEAR CART
  // =========================================================
  void clearCart() {
    cart.clear();
    print("Cart cleared!");
    AdminMenu.pause();
  }

  // =========================================================
  // 8. VIEW PRODUCT DETAILS (API)
  // =========================================================
  Future<void> viewProductDetails() async {
  while (true) {
    final id = AdminMenu.readPositiveInt("Enter Product ID: ");

    try {
      final product = await productService.getProductById(id);

      print("\n╔════════════════════════════════════════╗");
      print("║            PRODUCT DETAILS            ║");
      print("╚════════════════════════════════════════╝");

      print("\n────────────────────────────────────────");
      print(" ID        : ${product.id}");
      print(" Name      : ${product.name}");
      print(" Category  : ${product.category ?? 'N/A'}");
      print(" Price     : \$${product.price.toStringAsFixed(2)}");
      print(" Stock     : ${product.stock}");
      print("────────────────────────────────────────");

      // Optional status label (POS feel)
      if (product.stock == 0) {
        print("🔴 Status   : OUT OF STOCK");
      } else if (product.stock < 10) {
        print("🟠 Status   : LOW STOCK");
      } else {
        print("🟢 Status   : AVAILABLE");
      }

      print("────────────────────────────────────────");

      break;
    } catch (e) {
      print("\n❌ ERROR: Could not load product details");
      print("Reason: $e");

      final retry = AdminMenu.readLine(
        "Try another product ID? (y/N): ",
        allowEmpty: true,
      ).toLowerCase();

      if (retry != 'y') break;
    }
  }

  AdminMenu.pause();
}

  // =========================================================
  // 8. CHECKOUT (ORDER API)
  // =========================================================
  Future<void> checkout() async {
    if (cart.isEmpty) {
      print("Cart is empty!");
      AdminMenu.pause();
      return;
    }

    try {
      final orderItems = cart
          .map((item) => {
                "product_id": item.product.id,
                "quantity": item.qty,
                "price": item.product.price,
              })
          .toList();

      final totalAmount = total;

      final orderId = await orderService.createOrder(
        items: orderItems,
        total: totalAmount,
      );

      print("\nOrder Created Successfully!");
      print("Order ID: $orderId");
      print("TOTAL: \$${totalAmount.toStringAsFixed(2)}");
      cart.clear();
    } catch (e) {
      print("Checkout failed: $e");
    }
    AdminMenu.pause();
  }

  // =========================================================
  // 9. VIEW ORDERS
  // =========================================================
  Future<void> viewOrders() async {
  try {
    final orders = await orderService.getOrders();

    print("\n╔════════════════════════════════════════╗");
    print("║            ORDER HISTORY             ║");
    print("╚════════════════════════════════════════╝");

    if (orders.isEmpty) {
      print("\n📭 No orders found.");
      AdminMenu.pause();
      return;
    }

    print("\n╔═══════╦══════════════════════╦══════════════╗");
    print("║ ORDER ║ ITEMS                ║ TOTAL        ║");
    print("╠═══════╬══════════════════════╬══════════════╣");

    for (var order in orders) {
      // If you have items count (recommended)
      final itemCount = order.items.length;

      print(
        "║ #${order.id.toString().padRight(5)} "
        "║ ${('$itemCount item(s)').padRight(20)} "
        "║ \$${order.total.toStringAsFixed(2).padLeft(11)} ║",
      );
    }

    print("╚═══════╩══════════════════════╩══════════════╝");

    print("\n📊 SUMMARY");
    print("────────────────────────────────────────");
    print("Total Orders : ${orders.length}");

    final grandTotal =
        orders.fold<double>(0, (sum, o) => sum + o.total);

    print("Revenue      : \$${grandTotal.toStringAsFixed(2)}");
    print("────────────────────────────────────────");

  } catch (e) {
    print("\n❌ Could not load order history");
    print("Reason: $e");
  }

  AdminMenu.pause();
}

  // =========================================================
  // 10. ORDER DETAILS (RECEIPT)
  // =========================================================
  Future<void> viewOrderDetails() async {
  while (true) {
    final id = AdminMenu.readPositiveInt("Enter Order ID: ");

    try {
      final order = await orderService.getOrderById(id);

      if (order == null) {
        print("\n❌ Order not found (ID: $id)");

        final retry = AdminMenu.readLine(
          "Try another order ID? (y/N): ",
          allowEmpty: true,
        ).toLowerCase();

        if (retry != 'y') break;
        continue;
      }

      print("\n╔════════════════════════════════════════╗");
      print("║              RECEIPT                  ║");
      print("╚════════════════════════════════════════╝");

      print("\nOrder ID : #${order.id}");
      print("────────────────────────────────────────");

      print("\n╔════╦══════════════════════╦═════╦══════════════╗");
      print("║ NO ║ PRODUCT              ║ QTY ║ SUBTOTAL     ║");
      print("╠════╬══════════════════════╬═════╬══════════════╣");

      int index = 1;

      for (var item in order.items) {
        final name = item.productName.length > 20
            ? item.productName.substring(0, 17) + "..."
            : item.productName;

        print(
          "║ ${index.toString().padRight(2)} "
          "║ ${name.padRight(20)} "
          "║ ${item.quantity.toString().padLeft(3)} "
          "║ \$${item.subtotal.toStringAsFixed(2).padLeft(11)} ║",
        );

        index++;
      }

      print("╚════╩══════════════════════╩═════╩══════════════╝");

      print("\n💰 TOTAL");
      print("────────────────────────────────────────");
      print("Total Items : ${order.items.length}");
      print("Grand Total : \$${order.total.toStringAsFixed(2)}");
      print("────────────────────────────────────────");

      print("\n🙏 THANK YOU FOR YOUR PURCHASE");
      print("========================================");

      break;
    } catch (e) {
      print("\n❌ Could not load order details");
      print("Reason: $e");

      final retry = AdminMenu.readLine(
        "Try another order ID? (y/N): ",
        allowEmpty: true,
      ).toLowerCase();

      if (retry != 'y') break;
    }
  }

  AdminMenu.pause();
}
  // =========================================================
  // TOTAL CALCULATION
  // =========================================================
  double get total =>
      cart.fold(0, (sum, item) => sum + item.total);
}