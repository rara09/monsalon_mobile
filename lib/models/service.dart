import 'client.dart';

class Service {
  final int id;
  final String name;
  final String type;
  final double amount;
  final String paymentMethod;
  final DateTime serviceDate;
  final String? guestName;
  final int? stylistId;
  final int? clientId;
  final Client? client;
  final String? clientName;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Service({
    required this.id,
    required this.name,
    required this.type,
    required this.amount,
    required this.paymentMethod,
    required this.serviceDate,
    this.guestName,
    this.stylistId,
    this.clientId,
    this.client,
    this.clientName,
    this.createdAt,
    this.updatedAt,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['id'],
      name: json['name'] ?? '',
      type: json['type'] ?? '',
      amount: json['amount'] != null
          ? (json['amount'] is String
              ? double.tryParse(json['amount']) ?? 0.0
              : (json['amount'] as num).toDouble())
          : 0.0,
      paymentMethod: json['paymentMethod'] ?? '',
      serviceDate: json['serviceDate'] != null
          ? DateTime.parse(json['serviceDate'])
          : DateTime.now(),
      guestName: json['guestName'],
      clientName: json['clientName'],
      clientId: json['clientId'],
      client: json['client'] != null ? Client.fromJson(json['client']) : null,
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
      'guestName': guestName,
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
      'guestName': guestName,
      'stylistId': stylistId,
      'clientId': clientId,
    };
  }
}
