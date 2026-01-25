import 'package:hive/hive.dart';

class Operation {
  int id;
  String name;
  String type;
  double amount;
  String paymentMethod;
  DateTime serviceDate;
  String? notes;
  int? clientId;
  String? guestName;
  DateTime createdAt;
  DateTime updatedAt;
  String clientName;

  Operation({
    required this.id,
    required this.name,
    required this.type,
    required this.amount,
    required this.paymentMethod,
    required this.serviceDate,
    this.notes,
    this.clientId,
    this.guestName,
    required this.clientName,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory Operation.fromJson(Map<String, dynamic> json) {
    return Operation(
      id: json['id'] ?? 0,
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
      notes: json['notes'],
      clientId: json['clientId'],
      guestName: json['guestName'],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : DateTime.now(),
      clientName: json['clientName'] ?? json['guestName'] ?? 'Client Inconnu',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'amount': amount.toStringAsFixed(2),
      'paymentMethod': paymentMethod,
      'serviceDate': serviceDate.toIso8601String(),
      'notes': notes,
      'clientId': clientId,
      'guestName': guestName,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'clientName': clientName,
    };
  }

  // Helper getters for backward compatibility
  String get service => name;
  String get client => clientName;
  DateTime get date => serviceDate;
  String get paymentMode => paymentMethod;

  // Check if operation is paid (not a debt)
  // An operation is considered paid if it has a paymentMethod
  bool get isPaid => paymentMethod.isNotEmpty;

  // Check if operation is a debt
  // An operation is a debt if paymentMethod is empty or null
  bool get isDebt => paymentMethod.isEmpty;
}

class OperationAdapter extends TypeAdapter<Operation> {
  @override
  final int typeId = 0;

  @override
  Operation read(BinaryReader reader) {
    final id = reader.readInt();
    final name = reader.readString();
    final type = reader.readString();
    final amount = reader.readDouble();
    final paymentMethod = reader.readString();
    final serviceDateMillis = reader.readInt();
    final notes = reader.readString();
    final clientId = reader.readInt();
    final guestName = reader.readString();
    final createdAtMillis = reader.readInt();
    final updatedAtMillis = reader.readInt();
    final clientName = reader.readString();
    return Operation(
      id: id,
      name: name,
      type: type,
      amount: amount,
      paymentMethod: paymentMethod,
      serviceDate: DateTime.fromMillisecondsSinceEpoch(serviceDateMillis),
      notes: notes.isEmpty ? null : notes,
      clientId: clientId == 0 ? null : clientId,
      guestName: guestName.isEmpty ? null : guestName,
      createdAt: DateTime.fromMillisecondsSinceEpoch(createdAtMillis),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(updatedAtMillis),
      clientName: clientName,
    );
  }

  @override
  void write(BinaryWriter writer, Operation obj) {
    writer.writeInt(obj.id);
    writer.writeString(obj.name);
    writer.writeString(obj.type);
    writer.writeDouble(obj.amount);
    writer.writeString(obj.paymentMethod);
    writer.writeInt(obj.serviceDate.millisecondsSinceEpoch);
    writer.writeString(obj.notes ?? '');
    writer.writeInt(obj.clientId ?? 0);
    writer.writeString(obj.guestName ?? '');
    writer.writeInt(obj.createdAt.millisecondsSinceEpoch);
    writer.writeInt(obj.updatedAt.millisecondsSinceEpoch);
    writer.writeString(obj.clientName);
  }
}
