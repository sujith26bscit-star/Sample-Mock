enum UserRole {
  user('Member', 'Browse guides, rate repairs, save favorites, and log work.'),
  moderator('Moderator', 'Verify local shops and moderate community tips.'),
  admin('Administrator', 'Full platform access including catalog and audit logs.');

  const UserRole(this.label, this.description);
  final String label;
  final String description;

  bool get canAccessAdminPanel =>
      this == UserRole.admin || this == UserRole.moderator;

  bool get canVerifyShops =>
      this == UserRole.admin || this == UserRole.moderator;

  bool get canModerateContent =>
      this == UserRole.admin || this == UserRole.moderator;

  bool get canManageCatalog => this == UserRole.admin;

  bool get canViewAuditLog => this == UserRole.admin;
}

class AdminAuditEvent {
  const AdminAuditEvent({
    required this.id,
    required this.actorEmail,
    required this.action,
    required this.timestamp,
    this.isWarning = false,
  });

  final String id;
  final String actorEmail;
  final String action;
  final DateTime timestamp;
  final bool isWarning;
}
