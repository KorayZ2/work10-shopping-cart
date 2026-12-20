import 'product.dart';

/// สินค้า 1 รายการในตะกร้า = สินค้า + จำนวน
class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});

  double get subtotal => product.price * quantity;
}
