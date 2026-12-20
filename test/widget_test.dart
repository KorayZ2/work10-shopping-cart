import 'package:flutter_test/flutter_test.dart';
import 'package:work09_shopping_cart/models/product.dart';
import 'package:work09_shopping_cart/providers/cart_provider.dart';
import 'package:work09_shopping_cart/providers/favorite_provider.dart';

const _p = Product(
  id: 1,
  title: 'Test',
  description: '',
  category: 'test',
  price: 10,
  rating: 5,
  stock: 1,
  thumbnail: '',
);

void main() {
  test('CartProvider เพิ่ม/ลบ/เลิกทำ', () {
    final cart = CartProvider();
    cart.add(_p, quantity: 2);
    expect(cart.totalQuantity, 2);
    final removed = cart.remove(1);
    expect(cart.isEmpty, isTrue);
    cart.restore(removed!);
    expect(cart.totalPrice, 20);
  });

  test('FavoriteProvider toggle', () {
    final fav = FavoriteProvider();
    fav.toggle(_p);
    expect(fav.isFavorite(1), isTrue);
    fav.toggle(_p);
    expect(fav.count, 0);
  });
}
