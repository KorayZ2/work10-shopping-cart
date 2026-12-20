import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/favorite_provider.dart';

/// หน้ารายละเอียดสินค้า
/// - จำนวนที่เลือก (_qty) เป็น "Local State" ใช้ setState() ก็เพียงพอ
/// - ตะกร้าสินค้าเป็น "Shared State" ใช้ Provider
class ProductDetailScreen extends StatefulWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _qty = 1; // Local State

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final color = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(p.title, overflow: TextOverflow.ellipsis),
        actions: [
          // (ข้อ 2) กดหัวใจในหน้ารายละเอียดได้ด้วย
          Consumer<FavoriteProvider>(
            builder: (context, fav, _) {
              final isFav = fav.isFavorite(p.id);
              return IconButton(
                tooltip: isFav ? 'เอาออกจากรายการโปรด' : 'เพิ่มในรายการโปรด',
                icon: Icon(isFav ? Icons.favorite : Icons.favorite_border,
                    color: isFav ? Colors.pink : null),
                onPressed: () => fav.toggle(p),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 1.3,
              child: Image.network(p.thumbnail, fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      const Center(child: Icon(Icons.image_not_supported, size: 48))),
            ),
          ),
          const SizedBox(height: 16),
          Text(p.title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text('\$${p.price.toStringAsFixed(2)}',
              style: TextStyle(
                  fontSize: 22, fontWeight: FontWeight.bold, color: color.primary)),
          const SizedBox(height: 8),
          Text(p.description),
          const SizedBox(height: 16),

          // แสดงจำนวนที่อยู่ในตะกร้าแล้ว (อ่านจาก Shared State)
          Consumer<CartProvider>(
            builder: (_, cart, __) => Text(
              'ในตะกร้าแล้ว: ${cart.quantityOf(p.id)} ชิ้น',
              style: TextStyle(color: color.secondary),
            ),
          ),
          const SizedBox(height: 16),

          // ตัวเลือกจำนวน (Local State + setState)
          Row(
            children: [
              const Text('จำนวน', style: TextStyle(fontSize: 16)),
              const Spacer(),
              IconButton.outlined(
                onPressed: _qty > 1 ? () => setState(() => _qty--) : null,
                icon: const Icon(Icons.remove),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text('$_qty',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ),
              IconButton.outlined(
                onPressed: () => setState(() => _qty++),
                icon: const Icon(Icons.add),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            icon: const Icon(Icons.add_shopping_cart),
            label: Text('เพิ่ม $_qty ชิ้นลงตะกร้า'),
            onPressed: () {
              context.read<CartProvider>().add(p, quantity: _qty);
              Navigator.pop(context);
            },
          ),
        ),
      ),
    );
  }
}
