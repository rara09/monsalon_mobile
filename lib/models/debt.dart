import 'client.dart';

class Debt {
  final int id;
  final int clientId;
  final Client? client;
  final double amount;
  final double? paidAmount;
  final String status; // IMPAYÉ, PARTIEL, PAYÉ
  final String? description;
  final DateTime? dueDate;
  final DateTime? paidAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Debt({
    required this.id,
    required this.clientId,
    this.client,
    required this.amount,
    this.paidAmount,
    required this.status,
    this.description,
    this.dueDate,
    this.paidAt,
    this.createdAt,
    this.updatedAt,
  });

  double get remainingAmount {
    final paid = paidAmount ?? 0;
    return (amount - paid).clamp(0.0, amount);
  }

  factory Debt.fromJson(Map<String, dynamic> json) {
    return Debt(
      id: json['id'],
      clientId: json['clientId'],
      client: json['client'] != null
          ? Client.fromJson(json['client'])
          : null,
      amount: (json['amount'] ?? 0).toDouble(),
      paidAmount: json['paidAmount']?.toDouble(),
      status: json['status'] ?? 'IMPAYÉ',
      description: json['description'],
      dueDate: json['dueDate'] != null
          ? DateTime.parse(json['dueDate'])
          : null,
      paidAt: json['paidAt'] != null
          ? DateTime.parse(json['paidAt'])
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
      'clientId': clientId,
      'amount': amount,
      'paidAmount': paidAmount,
      'status': status,
      'description': description,
      'dueDate': dueDate?.toIso8601String(),
    };
  }

  Map<String, dynamic> toCreateJson() {
    return {
      'clientId': clientId,
      'amount': amount,
      'paidAmount': paidAmount,
      'status': status,
      'description': description,
      'dueDate': dueDate?.toIso8601String(),
    };
  }
}

