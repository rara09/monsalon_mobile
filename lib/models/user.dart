class User {
  final int? id;
  final String email;
  final String? firstName;
  final String? lastName;
  final String? token;

  User({
    this.id,
    required this.email,
    this.firstName,
    this.lastName,
    this.token,
  });

  String get fullName {
    if (firstName != null && lastName != null) {
      return '$firstName $lastName';
    }
    if (firstName != null) return firstName!;
    if (lastName != null) return lastName!;
    return email;
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? json['userId'],
      email: json['email'] ?? '',
      firstName: json['firstName'],
      lastName: json['lastName'],
      token: json['token'] ?? json['access_token'] ?? json['accessToken'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'token': token,
    };
  }
}

