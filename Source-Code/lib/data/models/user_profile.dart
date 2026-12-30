import '../../core/constants/user_role.dart';

class UserProfile {
  const UserProfile({
    required this.name,
    required this.email,
    required this.phone,
    required this.createdAt,
    this.role = UserRole.user,
    this.bio = '',
    this.location = '',
    this.avatarPath,
    this.avatarUrl,
    this.avatarPresetId,
  });

  final String name;
  final String email;
  final String phone;
  final DateTime createdAt;
  final UserRole role;
  final String bio;
  final String location;

  /// Local file path to a photo chosen from Gallery or Camera.
  final String? avatarPath;

  /// Remote download URL after uploading to Firebase Storage.
  final String? avatarUrl;

  /// Optional built-in Mendora avatar preset identifier.
  final String? avatarPresetId;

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

  UserProfile copyWith({
    String? name,
    String? email,
    String? phone,
    DateTime? createdAt,
    UserRole? role,
    String? bio,
    String? location,
    String? avatarPath,
    bool clearAvatarPath = false,
    String? avatarUrl,
    bool clearAvatarUrl = false,
    String? avatarPresetId,
    bool clearAvatarPresetId = false,
  }) {
    return UserProfile(
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      createdAt: createdAt ?? this.createdAt,
      role: role ?? this.role,
      bio: bio ?? this.bio,
      location: location ?? this.location,
      avatarPath: clearAvatarPath ? null : (avatarPath ?? this.avatarPath),
      avatarUrl: clearAvatarUrl ? null : (avatarUrl ?? this.avatarUrl),
      avatarPresetId: clearAvatarPresetId
          ? null
          : (avatarPresetId ?? this.avatarPresetId),
    );
  }
}
