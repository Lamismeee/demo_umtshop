class Product {
  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.stock,
    required this.description,
    required this.label,
    required this.featured,
    this.variantLabel,
    this.variantHint,
    this.totalSold = 0,
  });

  final String id;
  final String name;
  final String category;
  final int price;
  final int stock;
  final String description;
  final String label;
  final bool featured;
  final String? variantLabel;
  final String? variantHint;
  final int totalSold;
}
