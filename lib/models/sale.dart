import 'client.dart';

class SaleItem {
  final int productId;
  final int quantity;
  final double unitPrice;

  SaleItem({
    required this.productId,
    required this.quantity,
    required this.unitPrice,
  });

  factory SaleItem.fromJson(Map<String, dynamic> json) {
    return SaleItem(
      productId: json['productId'],
      quantity: json['quantity'] ?? 1,
      unitPrice: (json['unitPrice'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'quantity': quantity,
      'unitPrice': unitPrice,
    };
  }
}

class Sale {
  final int id;
  final String paymentMethod;
  final int userId;
  final int? clientId;
  final Client? client;
  final List<SaleItem> items;
  final double? total;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Sale({
    required this.id,
    required this.paymentMethod,
    required this.userId,
    this.clientId,
    this.client,
    required this.items,
    this.total,
    this.createdAt,
    this.updatedAt,
  });

  factory Sale.fromJson(Map<String, dynamic> json) {
    return Sale(
      id: json['id'],
      paymentMethod: json['paymentMethod'] ?? 'Espèces',
      userId: json['userId'],
      clientId: json['clientId'],
      client: json['client'] != null
          ? Client.fromJson(json['client'])
          : null,
      items: json['items'] != null
          ? (json['items'] as List)
              .map((item) => SaleItem.fromJson(item))
              .toList()
          : [],
      total: json['total']?.toDouble(),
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
      'paymentMethod': paymentMethod,
      'userId': userId,
      'clientId': clientId,
      'items': items.map((item) => item.toJson()).toList(),
    };
  }

  Map<String, dynamic> toCreateJson() {
    return {
      'paymentMethod': paymentMethod,
      'userId': userId,
      'clientId': clientId,
      'items': items.map((item) => item.toJson()).toList(),
    };
  }
}

