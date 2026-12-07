class RegisterRequest {
  final String fullName;
  final String phone;
  final String password;

  RegisterRequest({
    required this.fullName,
    required this.phone,
    required this.password,
  });

  Map<String, dynamic> toJson() {
    return {
      'full_name': fullName,
      'phone': '+${phone.trim()}',
      'password': password,
    };
  }
}

class LoginRequest {
  final String phone;
  final String password;

  LoginRequest({required this.phone, required this.password});

  Map<String, dynamic> toJson() {
    return {'phone': '+${phone.trim()}', 'password': password};
  }
}
