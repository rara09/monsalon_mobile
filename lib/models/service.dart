import 'client.dart';

class Service {
  final int id;
  final String name;
  final String type;
  final double amount;
  final String paymentMethod;
  final DateTime serviceDate;
  final int? stylistId;
  final int? clientId;
  final Client? client;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Service({
    required this.id,
    required this.name,
    required this.type,
    required this.amount,
    required this.paymentMethod,
    required this.serviceDate,
    this.stylistId,
    this.clientId,
    this.client,
    this.createdAt,
    this.updatedAt,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['id'],
      name: json['name'] ?? '',
      type: json['type'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      paymentMethod: json['paymentMethod'] ?? 'Espèces',
      serviceDate: json['serviceDate'] != null
          ? DateTime.parse(json['serviceDate'])
          : DateTime.now(),
      stylistId: json['stylistId'],
      clientId: json['clientId'],
      client: json['client'] != null
          ? Client.fromJson(json['client'])
          : null,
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
      'type': type,
      'amount': amount,
      'paymentMethod': paymentMethod,
      'serviceDate': serviceDate.toIso8601String(),
      'stylistId': stylistId,
      'clientId': clientId,
    };
  }

  Map<String, dynamic> toCreateJson() {
    return {
      'name': name,
      'type': type,
      'amount': amount,
      'paymentMethod': paymentMethod,
      'serviceDate': serviceDate.toIso8601String(),
      'stylistId': stylistId,
      'clientId': clientId,
    };
  }
}

