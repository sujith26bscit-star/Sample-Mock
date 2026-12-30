class CommentReply {
  const CommentReply({
    required this.id,
    required this.authorName,
    required this.text,
    required this.createdAt,
    this.likeCount = 0,
    this.isLikedByMe = false,
    this.isOwn = false,
  });

  final String id;
  final String authorName;
  final String text;
  final DateTime createdAt;
  final int likeCount;
  final bool isLikedByMe;
  final bool isOwn;

  String get authorInitials {
    final parts = authorName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'M';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  CommentReply copyWith({
    int? likeCount,
    bool? isLikedByMe,
  }) {
    return CommentReply(
      id: id,
      authorName: authorName,
      text: text,
      createdAt: createdAt,
      likeCount: likeCount ?? this.likeCount,
      isLikedByMe: isLikedByMe ?? this.isLikedByMe,
      isOwn: isOwn,
    );
  }
}

class GuideComment {
  const GuideComment({
    required this.id,
    required this.guideId,
    required this.authorName,
    required this.text,
    required this.createdAt,
    this.likeCount = 0,
    this.isLikedByMe = false,
    this.isOwn = false,
    this.replies = const [],
  });

  final String id;
  final String guideId;
  final String authorName;
  final String text;
  final DateTime createdAt;
  final int likeCount;
  final bool isLikedByMe;
  final bool isOwn;
  final List<CommentReply> replies;

  String get authorInitials {
    final parts = authorName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'M';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  GuideComment copyWith({
    int? likeCount,
    bool? isLikedByMe,
    List<CommentReply>? replies,
  }) {
    return GuideComment(
      id: id,
      guideId: guideId,
      authorName: authorName,
      text: text,
      createdAt: createdAt,
      likeCount: likeCount ?? this.likeCount,
      isLikedByMe: isLikedByMe ?? this.isLikedByMe,
      isOwn: isOwn,
      replies: replies ?? this.replies,
    );
  }
}
