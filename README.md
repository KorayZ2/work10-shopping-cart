# Work10 API & JSON + State Management (Provider): ระบบตะกร้าสินค้า

นายธรรมสรณ์ สุวรรณวรภักดิ์ รหัสนักศึกษา 6704000017

ต่อยอดจากตัวอย่าง `shopping_cart_app` ของบทเรียน ดึงสินค้าจาก https://dummyjson.com และใช้ Provider จัดการสถานะตะกร้าและรายการโปรด

## แบบฝึกหัดที่ทำ

| ข้อ | สิ่งที่ทำ | ไฟล์หลัก |
|---|---|---|
| 1 | ปุ่มลบ (ถังขยะ) และ `Dismissible` ปัดซ้ายเพื่อลบสินค้าในตะกร้า พร้อม SnackBar ปุ่ม "เลิกทำ" | `screens/cart_screen.dart`, `providers/cart_provider.dart` |
| 2 | `FavoriteProvider` เก็บสินค้าโปรด ไอคอนหัวใจบนการ์ดและหน้ารายละเอียด หน้ารายการโปรด และใช้ `MultiProvider` | `providers/favorite_provider.dart`, `screens/favorites_screen.dart`, `main.dart` |
| 3 | ชำระเงินแล้ว `POST https://dummyjson.com/carts/add` (Body: `userId` และ `products [{id, quantity}]`) แสดง Loading ระหว่างส่ง แสดง Error ถ้าล้มเหลว และเรียก `clear()` หลังสำเร็จเท่านั้น | `services/api_service.dart`, `providers/cart_provider.dart` |
| 4 (ท้าทาย) | ค้นหาสินค้าด้วย `GET /products/search?q=...` จากช่องค้นหาใต้ AppBar | `services/api_service.dart`, `screens/product_list_screen.dart` |

## วิธีรัน

repo นี้เก็บเฉพาะ `lib/`, `test/` และ `pubspec.yaml` ให้สร้างโฟลเดอร์ android ก่อนรันครั้งแรก

```bash
flutter create . --org com.siamu --platforms android
flutter pub get
flutter run
```

## ภาพหน้าจอ (โฟลเดอร์ screenshots/)

1. `01_products_favorite_badge.png`: หน้ารายการ หัวใจบนการ์ด และตัวเลขบนไอคอนรายการโปรด/ตะกร้า
2. `02_favorites_page.png`: หน้ารายการโปรด
3. `03_cart.png`: หน้าตะกร้า มีปุ่มลบ
4. `04_swipe_delete_undo.png`: ปัดเพื่อลบ และ SnackBar "เลิกทำ"
5. `05_checkout_loading.png`: กำลังส่ง POST (Loading)
6. `06_checkout_success.png`: สั่งซื้อสำเร็จ ได้เลขที่ตะกร้าจาก Server และตะกร้าถูกล้าง
7. `07_search_phone.png`: ค้นหา "phone" ด้วย /products/search
