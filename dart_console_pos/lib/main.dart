import 'dart:io';

import 'services/api_service.dart';
import 'services/auth_service.dart';
import 'services/product_service.dart';
import 'services/order_service.dart';
import 'menus/sale_menu.dart';
import 'menus/admin_menu.dart';

void main() async {
  final api = ApiService();
  final auth = AuthService(api);
  final productService = ProductService(api);
  final orderService = OrderService(api);

  while (true) {
    print("=== POS SYSTEM ===");

    stdout.write("Email: ");
    String email = stdin.readLineSync()!;

    stdout.write("Password: ");
    String password = stdin.readLineSync()!;

    final user = await auth.login(email, password);

    if (user == null) {
      print("Login failed. Check credentials or backend.");
      continue;
    }

    print("Login Success!");
    final role = user.role ?? '';

    bool didLogout = false;

    if (role == 'admin') {
      final adminMenu = AdminMenu(productService, orderService);
      didLogout = await adminMenu.run();
    } else {
      final saleMenu = SaleMenu(productService, orderService);
      didLogout = await saleMenu.run();
    }

    if (didLogout) {
      // loop back to login
      continue;
    }

    // Not a logout -> exit application
    break;
  }
}