import 'package:hive/hive.dart';

class Operation {
  int id;
  String service;
  String client;
  int amount;
  DateTime date;
  String paymentMode;

  Operation({
    required this.id,
    required this.service,
    required this.client,
    required this.amount,
    required this.date,
    required this.paymentMode,
  });

  factory Operation.fromJson(Map<String, dynamic> json) {
    return Operation(
      id: json['id'] ?? DateTime.now().millisecondsSinceEpoch,
      service: json['service'] ?? '',
      client: json['client'] ?? '',
      amount: json['amount'] ?? 0,
      date: json['date'] != null
          ? DateTime.parse(json['date'])
          : DateTime.now(),
      paymentMode: json['payment_mode'] ?? json['paymentMode'] ?? 'Espèces',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'service': service,
      'client': client,
      'amount': amount,
      'date': date.toIso8601String(),
      'payment_mode': paymentMode,
    };
  }
}

class OperationAdapter extends TypeAdapter<Operation> {
  @override
  final int typeId = 0;

  @override
  Operation read(BinaryReader reader) {
    final id = reader.readInt();
    final service = reader.readString();
    final client = reader.readString();
    final amount = reader.readInt();
    final dateMillis = reader.readInt();
    final paymentMode = reader.readString();
    return Operation(
      id: id,
      service: service,
      client: client,
      amount: amount,
      date: DateTime.fromMillisecondsSinceEpoch(dateMillis),
      paymentMode: paymentMode,
    );
  }

  @override
  void write(BinaryWriter writer, Operation obj) {
    writer.writeInt(obj.id);
    writer.writeString(obj.service);
    writer.writeString(obj.client);
    writer.writeInt(obj.amount);
    writer.writeInt(obj.date.millisecondsSinceEpoch);
    writer.writeString(obj.paymentMode);
  }
}
