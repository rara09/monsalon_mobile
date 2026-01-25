class Product {
  final int id;
  final String name;
  final String category; // Hair, Nails, Aesthetics, Accessories...
  final double costPrice;
  final double sellingPrice;
  final int stockLevel;
  final String? image;
  final String? description;
  final bool lowStockAlert;
  final int lowStockThreshold;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.costPrice,
    required this.sellingPrice,
    required this.stockLevel,
    this.image,
    this.description,
    required this.lowStockAlert,
    required this.lowStockThreshold,
    this.createdAt,
    this.updatedAt,
  });

  bool get isOutOfStock => stockLevel <= 0;
  bool get isLowStock => lowStockAlert && stockLevel <= lowStockThreshold;
  bool get isCriticalLowStock => isLowStock && stockLevel > 0;

  factory Product.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic v) {
      if (v == null) return 0.0;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString()) ?? 0.0;
    }

    int parseInt(dynamic v) {
      if (v == null) return 0;
      if (v is int) return v;
      if (v is num) return v.toInt();
      return int.tryParse(v.toString()) ?? 0;
    }

    return Product(
      id: parseInt(json['id']),
      name: json['name'] ?? '',
      description: json['description'],
      category: json['category'] ?? '',
      costPrice: parseDouble(json['costPrice'] ?? json['cost_price']),
      sellingPrice: parseDouble(
        json['sellingPrice'] ?? json['selling_price'] ?? json['price'],
      ),
      stockLevel: parseInt(json['stockLevel'] ?? json['stock']),
      image: json['image'],
      lowStockAlert: (json['lowStockAlert'] ?? false) == true,
      lowStockThreshold: parseInt(
        json['lowStockThreshold'] ?? json['minStock'] ?? 0,
      ),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'costPrice': costPrice,
      'sellingPrice': sellingPrice,
      'stockLevel': stockLevel,
      'image': image,
      'description': description,
      'lowStockAlert': lowStockAlert,
      'lowStockThreshold': lowStockThreshold,
    };
  }

  Map<String, dynamic> toCreateJson() {
    return {
      'name': name,
      'category': category,
      'costPrice': costPrice,
      'sellingPrice': sellingPrice,
      'stockLevel': stockLevel,
      if (image != null) 'image': image,
      'description': description,
      'lowStockAlert': lowStockAlert,
      'lowStockThreshold': lowStockThreshold,
    };
  }
}

