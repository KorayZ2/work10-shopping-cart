import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/product.dart';
import '../services/api_service.dart';

/// CartProvider : เก็บ "สถานะของตะกร้าสินค้า" ที่ทุกหน้าจอใช้ร่วมกัน
///
/// - extends ChangeNotifier  -> ทำให้คลาสนี้ "แจ้งเตือน" ผู้ฟังได้
/// - notifyListeners()       -> เรียกทุกครั้งที่ข้อมูลเปลี่ยน
///                              เพื่อให้ Consumer / context.watch สร้าง UI ใหม่
class CartProvider extends ChangeNotifier {
  CartProvider({ApiService? api}) : _api = api ?? ApiService();

  final ApiService _api;

  // key = product.id  (ป้องกันสินค้าซ้ำในตะกร้า)
  final Map<int, CartItem> _items = {};

  // ---------- สถานะการชำระเงิน (ข้อ 3) ----------
  bool _isSubmitting = false;
  String? _errorMessage;

  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  // ---------- Getter (อ่านอย่างเดียว) ----------
  List<CartItem> get items => _items.values.toList();

  bool get isEmpty => _items.isEmpty;

  /// จำนวนชิ้นทั้งหมด (ใช้แสดงบน Badge)
  int get totalQuantity =>
      _items.values.fold<int>(0, (sum, item) => sum + item.quantity);

  /// ราคารวมทั้งตะกร้า
  double get totalPrice =>
      _items.values.fold<double>(0.0, (sum, item) => sum + item.subtotal);

  int quantityOf(int productId) => _items[productId]?.quantity ?? 0;

  // ---------- Action (เปลี่ยนสถานะ + แจ้งเตือน) ----------
  void add(Product product, {int quantity = 1}) {
    if (_items.containsKey(product.id)) {
      _items[product.id]!.quantity += quantity;
    } else {
      _items[product.id] = CartItem(product: product, quantity: quantity);
    }
    notifyListeners();
  }

  void increase(int productId) {
    final item = _items[productId];
    if (item == null) return;
    item.quantity++;
    notifyListeners();
  }

  void decrease(int productId) {
    final item = _items[productId];
    if (item == null) return;
    if (item.quantity > 1) {
      item.quantity--;
    } else {
      _items.remove(productId);
    }
    notifyListeners();
  }

  /// (ข้อ 1) ลบสินค้าออกจากตะกร้าทั้งรายการ
  /// คืนค่า CartItem ที่ลบ เพื่อใช้ทำปุ่ม "เลิกทำ"
  CartItem? remove(int productId) {
    final removed = _items.remove(productId);
    notifyListeners();
    return removed;
  }

  /// ใส่รายการที่เพิ่งลบกลับคืน (ปุ่มเลิกทำใน SnackBar)
  void restore(CartItem item) {
    _items[item.product.id] = item;
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }

  /// (ข้อ 3) ชำระเงิน: POST ไปที่ dummyjson.com/carts/add
  /// - ระหว่างส่ง isSubmitting = true (หน้าจอแสดง Loading)
  /// - สำเร็จ: เรียก clear() แล้วคืนค่าผลจาก Server
  /// - ล้มเหลว: เก็บ errorMessage ไม่ล้างตะกร้า แล้วคืนค่า null
  Future<Map<String, dynamic>?> checkout({int userId = 1}) async {
    if (_items.isEmpty || _isSubmitting) return null;

    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _api.addCart(userId: userId, items: items);
      _isSubmitting = false;
      clear(); // เรียก clear() หลัง POST สำเร็จเท่านั้น (clear มี notifyListeners แล้ว)
      return result;
    } catch (e) {
      _isSubmitting = false;
      _errorMessage = 'ชำระเงินไม่สำเร็จ: ${e.toString().replaceFirst('Exception: ', '')}';
      notifyListeners();
      return null;
    }
  }
}
