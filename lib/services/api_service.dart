import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/cart_item.dart';
import '../models/product.dart';

class ApiService {
  static const String baseUrl = 'https://dummyjson.com';
  static const Duration _timeout = Duration(seconds: 10);

  List<Product> _parseProducts(http.Response response) {
    if (response.statusCode != 200) {
      throw Exception('โหลดข้อมูลไม่สำเร็จ (HTTP ${response.statusCode})');
    }
    final Map<String, dynamic> data = jsonDecode(response.body);
    final List<dynamic> items = data['products'];
    return items.map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// HTTP GET : ดึงรายการสินค้า
  Future<List<Product>> fetchProducts({int limit = 20}) async {
    final uri = Uri.parse('$baseUrl/products?limit=$limit');
    final response = await http.get(uri).timeout(_timeout);
    return _parseProducts(response);
  }

  /// (ข้อ 4 ท้าทาย) HTTP GET : ค้นหาสินค้า /products/search?q=...
  Future<List<Product>> searchProducts(String keyword) async {
    final uri = Uri.parse('$baseUrl/products/search')
        .replace(queryParameters: {'q': keyword});
    final response = await http.get(uri).timeout(_timeout);
    return _parseProducts(response);
  }

  /// (ข้อ 3) HTTP POST : ส่งตะกร้าไปที่ /carts/add
  /// Body: { "userId": 1, "products": [ {"id": 1, "quantity": 2}, ... ] }
  /// คืนค่า Map ที่ Server ตอบกลับ (มี id ของตะกร้า, total, totalQuantity)
  Future<Map<String, dynamic>> addCart({
    required int userId,
    required List<CartItem> items,
  }) async {
    final uri = Uri.parse('$baseUrl/carts/add');
    final body = jsonEncode({
      'userId': userId,
      'products': items
          .map((item) => {'id': item.product.id, 'quantity': item.quantity})
          .toList(),
    });

    final response = await http
        .post(uri, headers: {'Content-Type': 'application/json'}, body: body)
        .timeout(_timeout);

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('ส่งคำสั่งซื้อไม่สำเร็จ (HTTP ${response.statusCode})');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}
