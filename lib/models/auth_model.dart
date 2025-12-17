class AuthResponse {
  final String token;
  final int? userId;
  final String email;
  final String firstname;
  final String lastname;
  final String? role;

  AuthResponse({
    required this.token,
    this.userId,
    required this.email,
    required this.firstname,
    required this.lastname,
    this.role,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      token: json['token'] as String,
      userId: json['userId'] as int?,
      email: json['email'] as String,
      firstname: json['firstname'] as String,
      lastname: json['lastname'] as String,
      role: json['role'] as String?,
    );
  }

  String get fullName => '$firstname $lastname';
}

class UserModel {
  final int? id;
  final String email;
  final String firstname;
  final String lastname;
  final String? role;

  UserModel({
    this.id,
    required this.email,
    required this.firstname,
    required this.lastname,
    this.role,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int?,
      email: json['email'] as String,
      firstname: json['firstname'] as String,
      lastname: json['lastname'] as String,
      role: json['role'] as String?,
    );
  }

  String get fullName => '$firstname $lastname';
}

