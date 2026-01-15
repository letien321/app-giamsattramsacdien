class UserProfile {
  final String name;
  final String email;

  const UserProfile({required this.name, required this.email});

  factory UserProfile.empty() => const UserProfile(name: 'Guest', email: '');

  factory UserProfile.fromMap(Map<dynamic, dynamic>? m) {
    if (m == null) return UserProfile.empty();
    return UserProfile(
      name: (m['name'] ?? 'Guest').toString(),
      email: (m['email'] ?? '').toString(),
    );
  }
}