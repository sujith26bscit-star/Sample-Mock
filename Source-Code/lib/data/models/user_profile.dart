class UserProfile {
  const UserProfile({
    required this.name,
    required this.email,
    required this.phone,
    required this.createdAt,
  });

  final String name;
  final String email;
  final String phone;
  final DateTime createdAt;

  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'M';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}
