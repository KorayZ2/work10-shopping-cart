import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../providers/favorite_provider.dart';
import 'product_detail_screen.dart';

/// (ข้อ 2) หน้ารายการโปรด อ่านข้อมูลจาก FavoriteProvider
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // context.watch : หน้านี้ rebuild ทุกครั้งที่รายการโปรดเปลี่ยน
    final favorites = context.watch<FavoriteProvider>();

    return Scaffold(
      appBar: AppBar(title: Text('รายการโปรด (${favorites.count})')),
      body: favorites.items.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.favorite_border, size: 72, color: Colors.grey),
                  SizedBox(height: 12),
                  Text('ยังไม่มีสินค้าโปรด'),
                  Text('กดรูปหัวใจบนการ์ดสินค้าเพื่อเพิ่ม',
                      style: TextStyle(color: Colors.grey)),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: favorites.items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final p = favorites.items[i];
                return Card(
                  margin: EdgeInsets.zero,
                  child: ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(p.thumbnail,
                          width: 52,
                          height: 52,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const SizedBox(
                              width: 52, height: 52, child: Icon(Icons.image))),
                    ),
                    title: Text(p.title,
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text('\$${p.price.toStringAsFixed(2)}'),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => ProductDetailScreen(product: p)),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'เพิ่มลงตะกร้า',
                          icon: const Icon(Icons.add_shopping_cart),
                          onPressed: () {
                            context.read<CartProvider>().add(p);
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(SnackBar(
                                content: Text('เพิ่ม ${p.title} ลงตะกร้าแล้ว'),
                                duration: const Duration(seconds: 1),
                              ));
                          },
                        ),
                        IconButton(
                          tooltip: 'เอาออกจากรายการโปรด',
                          icon: const Icon(Icons.favorite, color: Colors.pink),
                          onPressed: () =>
                              context.read<FavoriteProvider>().toggle(p),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
