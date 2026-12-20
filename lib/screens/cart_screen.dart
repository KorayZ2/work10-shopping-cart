import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/cart_item.dart';
import '../providers/cart_provider.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  /// ลบสินค้า แล้วแสดง SnackBar พร้อมปุ่ม "เลิกทำ"
  void _removeItem(BuildContext context, CartItem item) {
    final cart = context.read<CartProvider>();
    final removed = cart.remove(item.product.id);
    if (removed == null) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('ลบ ${removed.product.title} ออกจากตะกร้าแล้ว'),
        // มีปุ่ม action แล้ว SnackBar จะค้างจนกว่าจะกด จึงตั้งให้หายเองใน 4 วินาที
        persist: false,
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'เลิกทำ',
          onPressed: () => cart.restore(removed),
        ),
      ));
  }

  Future<void> _checkout(BuildContext context) async {
    final cart = context.read<CartProvider>();
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ยืนยันการสั่งซื้อ'),
        content: Text('ยอดชำระ \$${cart.totalPrice.toStringAsFixed(2)}\n'
            'ระบบจะส่งคำสั่งซื้อไปที่ dummyjson.com/carts/add'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('ยกเลิก')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('ยืนยัน')),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;

    // POST -> ระหว่างนี้ปุ่มแสดง Loading (อ่านจาก cart.isSubmitting)
    final result = await cart.checkout(userId: 1);
    if (!context.mounted) return;

    if (result == null) {
      // ล้มเหลว: ตะกร้ายังอยู่ แสดง Error (ข้อความอยู่ในแถบด้านล่างด้วย)
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        backgroundColor: Theme.of(context).colorScheme.error,
        content: Text(cart.errorMessage ?? 'ชำระเงินไม่สำเร็จ'),
      ));
      return;
    }

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.check_circle, color: Colors.green, size: 48),
        title: const Text('สั่งซื้อสำเร็จ'),
        content: Text(
          'เลขที่ตะกร้าจาก Server: ${result['id']}\n'
          'จำนวน ${result['totalQuantity']} ชิ้น · '
          'ยอดรวม \$${(result['total'] as num? ?? 0).toStringAsFixed(2)}',
        ),
        actions: [
          FilledButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('ตกลง')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ตะกร้าสินค้า')),
      // Consumer ครอบทั้ง body : เมื่อ notifyListeners() ถูกเรียก
      // builder จะทำงานใหม่และแสดงข้อมูลล่าสุดทันที
      body: Consumer<CartProvider>(
        builder: (context, cart, child) {
          if (cart.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.remove_shopping_cart, size: 72, color: Colors.grey),
                  SizedBox(height: 12),
                  Text('ยังไม่มีสินค้าในตะกร้า'),
                ],
              ),
            );
          }

          return Column(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  children: [
                    Icon(Icons.swipe_left, size: 18, color: Colors.grey),
                    SizedBox(width: 6),
                    Text('ปัดรายการไปทางซ้ายเพื่อลบ',
                        style: TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: cart.items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final item = cart.items[i];
                    final p = item.product;
                    // (ข้อ 1) Dismissible : ปัดเพื่อลบ
                    return Dismissible(
                      key: ValueKey('cart-${p.id}'),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        decoration: BoxDecoration(
                          color: Colors.red.shade400,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('ลบ',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold)),
                            SizedBox(width: 8),
                            Icon(Icons.delete, color: Colors.white),
                          ],
                        ),
                      ),
                      onDismissed: (_) => _removeItem(context, item),
                      child: Card(
                        margin: EdgeInsets.zero,
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(p.thumbnail,
                                    width: 56,
                                    height: 56,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => const SizedBox(
                                        width: 56,
                                        height: 56,
                                        child: Icon(Icons.image))),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(p.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600)),
                                    Text('\$${item.subtotal.toStringAsFixed(2)}'),
                                  ],
                                ),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                icon: const Icon(Icons.remove_circle_outline),
                                onPressed: cart.isSubmitting
                                    ? null
                                    : () => cart.decrease(p.id),
                              ),
                              Text('${item.quantity}',
                                  style:
                                      const TextStyle(fontWeight: FontWeight.bold)),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                icon: const Icon(Icons.add_circle_outline),
                                onPressed: cart.isSubmitting
                                    ? null
                                    : () => cart.increase(p.id),
                              ),
                              // (ข้อ 1) ปุ่มลบ
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                tooltip: 'ลบออกจากตะกร้า',
                                icon: Icon(Icons.delete_outline,
                                    color: Colors.red.shade400),
                                onPressed: cart.isSubmitting
                                    ? null
                                    : () => _removeItem(context, item),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: Consumer<CartProvider>(
        builder: (context, cart, _) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // (ข้อ 3) แสดง Error หาก POST ล้มเหลว
                if (cart.errorMessage != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error_outline,
                            color: Theme.of(context).colorScheme.error),
                        const SizedBox(width: 8),
                        Expanded(child: Text(cart.errorMessage!)),
                      ],
                    ),
                  ),
                Row(
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('รวม ${cart.totalQuantity} ชิ้น'),
                        Text('\$${cart.totalPrice.toStringAsFixed(2)}',
                            style: const TextStyle(
                                fontSize: 22, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const Spacer(),
                    FilledButton(
                      onPressed: cart.isEmpty || cart.isSubmitting
                          ? null
                          : () => _checkout(context),
                      // (ข้อ 3) Loading ระหว่างส่ง
                      child: cart.isSubmitting
                          ? const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: 18,
                                  height: 18,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
                                ),
                                SizedBox(width: 10),
                                Text('กำลังส่ง...'),
                              ],
                            )
                          : const Text('ชำระเงิน'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
