import 'package:baby_care/features/profile/data/models/user_dto.dart';

UserModel registrationUserFromForm({
  required String fullName,
  String? ageText,
  String? location,
  String? gender,
  int? childrenCount,
  String? youngestChildAgeMonths,
  bool? isPregnant,
}) {
  final trimmedLocation = location?.trim();
  final youngest = youngestChildAgeMonths?.trim();
  final hasChildren = childrenCount != null && childrenCount > 0;
  return UserModel(
    fullName: fullName.trim(),
    age: int.tryParse(ageText?.trim() ?? ''),
    location: (trimmedLocation == null || trimmedLocation.isEmpty)
        ? null
        : trimmedLocation,
    gender: gender,
    childrenCount: childrenCount,
    youngestChildAgeMonths:
        hasChildren && youngest != null && youngest.isNotEmpty
        ? youngest
        : null,
    isPregnant: gender == 'female' ? isPregnant : null,
  );
}
