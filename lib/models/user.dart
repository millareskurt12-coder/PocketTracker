class AppUser {
  const AppUser({
    required this.id,
    required this.fullName,
    required this.email,
  });

  final int id;
  final String fullName;
  final String email;

  factory AppUser.fromMap(Map<String, Object?> row) {
    return AppUser(
      id: row['id'] as int,
      fullName: row['fullName'] as String,
      email: row['email'] as String,
    );
  }
}
