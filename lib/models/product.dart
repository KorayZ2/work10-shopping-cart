/// โมเดลสินค้า (Dart Object) ที่แปลงมาจาก JSON
///
/// ตัวอย่าง JSON จาก https://dummyjson.com/products
/// {
///   "id": 1,
///   "title": "Essence Mascara Lash Princess",
///   "description": "...",
///   "category": "beauty",
///   "price": 9.99,
///   "rating": 4.94,
///   "stock": 5,
///   "thumbnail": "https://cdn.dummyjson.com/..."
/// }
class Product {
  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final double rating;
  final int stock;
  final String thumbnail;

  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.rating,
    required this.stock,
    required this.thumbnail,
  });

  /// แปลง Map (ที่ได้จาก jsonDecode) -> Product
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? '-',
      // ตัวเลขใน JSON อาจเป็น int หรือ double จึงรับเป็น num แล้วแปลง
      price: (json['price'] as num? ?? 0).toDouble(),
      rating: (json['rating'] as num? ?? 0).toDouble(),
      stock: (json['stock'] as num? ?? 0).toInt(),
      thumbnail: json['thumbnail'] as String? ?? '',
    );
  }

  /// แปลง Product -> Map เพื่อส่งกลับไปยัง Server (ใช้กับ POST)
  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'category': category,
      'price': price,
      'stock': stock,
    };
  }
}
