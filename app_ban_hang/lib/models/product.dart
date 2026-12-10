class Product {
  final int id;
  final String title;
  final double price;
  final String description;
  final String category;
  final String image;
  final double ratingRate;
  final int ratingCount;

  Product({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.category,
    required this.image,
    required this.ratingRate,
    required this.ratingCount,
  });

  // Hàm này đã được sửa để khớp với tên cột trong Supabase
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      title: json['title'],
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      description: json['description'] ?? 'Không có mô tả',
      category: json['category'] ?? 'Chưa phân loại',
      image: json['image'] ?? '',
      ratingRate: (json['rating_rate'] as num?)?.toDouble() ?? 0.0,
      ratingCount: json['rating_count'] ?? 0,
    );
  }
}