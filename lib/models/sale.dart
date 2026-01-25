import 'client.dart';
import 'product.dart';
import 'user.dart';

class SaleItem {
  final int id;
  final int saleId;
  final int productId;
  final int quantity;
  final double unitPrice;
  final double totalPrice;
  final Product? product;

  SaleItem({
    required this.id,
    required this.saleId,
    required this.productId,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    this.product,
  });

  factory SaleItem.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic v) {
      if (v == null) return 0.0;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString()) ?? 0.0;
    }

    return SaleItem(
      id: json['id'] ?? 0,
      saleId: json['saleId'] ?? 0,
      productId: json['productId'] ?? 0,
      quantity: json['quantity'] ?? 1,
      unitPrice: parseDouble(json['unitPrice']),
      totalPrice: parseDouble(json['totalPrice']),
      product: json['product'] != null ? Product.fromJson(json['product']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'saleId': saleId,
      'productId': productId,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'totalPrice': totalPrice,
    };
  }
}

class Sale {
  final int id;
  final double totalAmount;
  final String paymentMethod;
  final int userId;
  final int? clientId;
  final User? user;
  final Client? client;
  final List<SaleItem> items;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Sale({
    required this.id,
    required this.totalAmount,
    required this.paymentMethod,
    required this.userId,
    this.clientId,
    this.user,
    this.client,
    required this.items,
    this.createdAt,
    this.updatedAt,
  });

  factory Sale.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic v) {
      if (v == null) return 0.0;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString()) ?? 0.0;
    }

    return Sale(
      id: json['id'],
      totalAmount: parseDouble(json['totalAmount']),
      paymentMethod: json['paymentMethod'] ?? '',
      userId: json['userId'],
      clientId: json['clientId'],
      user: json['user'] != null ? User.fromJson(json['user']) : null,
      client: json['client'] != null
          ? Client.fromJson(json['client'])
          : null,
      items: json['items'] != null
          ? (json['items'] as List)
              .map((item) => SaleItem.fromJson(item))
              .toList()
          : [],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : null,
    );
  }

  bool get isPaid => paymentMethod.isNotEmpty;
  bool get isDebt => paymentMethod.isEmpty;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'totalAmount': totalAmount,
      'paymentMethod': paymentMethod,
      'userId': userId,
      'clientId': clientId,
      'items': items.map((item) => item.toJson()).toList(),
    };
  }

  Map<String, dynamic> toCreateJson() {
    return {
      'totalAmount': totalAmount,
      'paymentMethod': paymentMethod,
      'userId': userId,
      'clientId': clientId,
      'items': items.map((item) => item.toJson()).toList(),
    };
  }
}

