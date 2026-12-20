import 'package:flutter/foundation.dart';

import '../models/product.dart';

/// (ข้อ 2) FavoriteProvider : เก็บ "สินค้าโปรด" ที่ทุกหน้าจอใช้ร่วมกัน
/// - หน้ารายการสินค้า แสดงหัวใจบนการ์ด
/// - หน้ารายละเอียด กดหัวใจได้
/// - หน้ารายการโปรด แสดงสินค้าที่เลือกไว้ทั้งหมด
class FavoriteProvider extends ChangeNotifier {
  // key = product.id ป้องกันซ้ำ และค้นหาเร็ว
  final Map<int, Product> _items = {};

  List<Product> get items => _items.values.toList();

  int get count => _items.length;

  bool isFavorite(int productId) => _items.containsKey(productId);

  /// กดหัวใจ: ถ้ายังไม่มีให้เพิ่ม ถ้ามีแล้วให้เอาออก
  void toggle(Product product) {
    if (_items.containsKey(product.id)) {
      _items.remove(product.id);
    } else {
      _items[product.id] = product;
    }
    notifyListeners();
  }

  void remove(int productId) {
    _items.remove(productId);
    notifyListeners();
  }
}
