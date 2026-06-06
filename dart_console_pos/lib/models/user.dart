class User {
  final int id;
  final String name;
  final String email;
  final String? role;
  final String? token;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.role,
    this.token,
  });

  // Convert JSON → User object
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      role: json['role'],
      token: json['token'], // from login response
    );
  }

  // Convert User → JSON (for storage if needed)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'token': token,
    };
  }
}