class Product {
  final int id;
  final String name;
  final String category;
  final String description;
  final String image;
  final double price;
  final int stock;

  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.image,
    required this.price,
    required this.stock,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    final id = int.tryParse(json['id']?.toString() ?? '');
    final price = double.tryParse(json['price']?.toString() ?? '');
    final stock = int.tryParse(json['stock']?.toString() ?? '');

    if (id == null || price == null || !price.isFinite || stock == null) {
      throw const FormatException('Data produk dari API tidak valid');
    }

    return Product(
      id: id,
      name: json['name']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      image: json['image']?.toString() ?? '',
      price: price,
      stock: stock,
    );
  }
}
