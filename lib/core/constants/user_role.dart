/// Roles supported in the temple book distribution community.
/// Admin names are always read from the logged-in admin's profile;
/// never hardcode any person's name.
enum UserRole {
  devotee('devotee'),
  teamLeader('teamLeader'),
  admin('admin');

  const UserRole(this.firestoreValue);

  final String firestoreValue;

  static UserRole fromString(String? value) {
    return UserRole.values.firstWhere(
      (role) => role.firestoreValue == value,
      orElse: () => UserRole.devotee,
    );
  }
}

