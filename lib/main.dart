import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/cart_provider.dart';
import 'providers/favorite_provider.dart';
import 'screens/product_list_screen.dart';

void main() {
  runApp(
    // (ข้อ 2) MultiProvider : วาง Provider หลายตัวไว้เหนือ MaterialApp
    // ทุกหน้าจอจึงอ่าน CartProvider และ FavoriteProvider ตัวเดียวกันได้
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => FavoriteProvider()),
      ],
      child: const ShopApp(),
    ),
  );
}

class ShopApp extends StatelessWidget {
  const ShopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mini Shop',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF6A1B9A),
        useMaterial3: true,
      ),
      home: const ProductListScreen(),
    );
  }
}
