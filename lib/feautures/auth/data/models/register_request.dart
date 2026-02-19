class RegisterRequest {
  final String fullName;
  final int age;
  final String gender;
  final String location;
  final String phone;
  final String password;
  final int childrenCount;
  final int youngestChildAgeMonths;
  final bool isPregnant;

  RegisterRequest({
    required this.fullName,
    required this.age,
    required this.gender,
    required this.location,
    required this.phone,
    required this.password,
    required this.childrenCount,
    required this.youngestChildAgeMonths,
    required this.isPregnant,
  });

  Map<String, dynamic> toJson() {
    return {
      "full_name": fullName,
      "age": age,
      "gender": gender,
      "location": location,
      "phone": phone,
      "password": password,
      "children_count": childrenCount,
      "youngest_child_age_months": youngestChildAgeMonths,
      "is_pregnant": isPregnant,
    };
  }
}

class LoginRequest {
  final String phone;
  final String password;

  LoginRequest({
    required this.phone,
    required this.password,
  });

  Map<String, dynamic> toJson() {
    return {
      "phone": phone.trim(),
      "password": password,
    };
  }
}
