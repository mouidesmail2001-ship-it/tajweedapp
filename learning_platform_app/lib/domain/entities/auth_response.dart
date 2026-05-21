class AuthResponse {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String role;
  final String token;
  final DateTime tokenExpiry;

  AuthResponse({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.role,
    required this.token,
    required this.tokenExpiry,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      id: json['id']?.toString() ?? '',
      firstName: json['firstName']?.toString() ?? '',
      lastName: json['lastName']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
      token: json['token']?.toString() ?? '',
      tokenExpiry: DateTime.parse(json['tokenExpiry']?.toString() ?? DateTime.now().toIso8601String()),
    );
  }
}
