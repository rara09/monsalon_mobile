class Client {
  final int id;
  final String firstName;
  final String? lastName;
  final String? phone;
  final String? email;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Client({
    required this.id,
    required this.firstName,
    this.lastName,
    this.phone,
    this.email,
    this.createdAt,
    this.updatedAt,
  });

  String get fullName {
    if (lastName != null) {
      return '$firstName $lastName';
    }
    return firstName;
  }

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      id: json['id'],
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'],
      phone: json['phone'],
      email: json['email'],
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
      'firstName': firstName,
      'lastName': lastName,
      'phone': phone,
      'email': email,
    };
  }

  Map<String, dynamic> toCreateJson() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'phone': phone,
      'email': email,
    };
  }
}

