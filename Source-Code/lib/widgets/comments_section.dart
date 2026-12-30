import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/formatters.dart';
import '../data/models/guide_comment.dart';
import '../state/mendora_controller.dart';

class CommentsSection extends StatefulWidget {
  const CommentsSection({
    super.key,
    required this.controller,
    required this.guideId,
  });

  final MendoraController controller;
  final String guideId;

  @override
  State<CommentsSection> createState() => _CommentsSectionState();
}

class _CommentsSectionState extends State<CommentsSection> {
  final _commentController = TextEditingController();
  final _replyController = TextEditingController();
  String? _replyingToCommentId;

  @override
  void dispose() {
    _commentController.dispose();
    _replyController.dispose();
    super.dispose();
  }

  void _postComment() {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;
    widget.controller.addComment(widget.guideId, text);
    _commentController.clear();
    FocusScope.of(context).unfocus();
  }

  void _postReply(String commentId) {
    final text = _replyController.text.trim();
    if (text.isEmpty) return;
    widget.controller.addReply(widget.guideId, commentId, text);
    _replyController.clear();
    setState(() => _replyingToCommentId = null);
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final comments = widget.controller.commentsForGuide(widget.guideId);
    final totalCount =
        widget.controller.totalCommentCountForGuide(widget.guideId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Community Tips & Comments', style: theme.textTheme.titleLarge),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(AppRadii.pill),
              ),
              child: Text(
                '$totalCount',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Add comment composer
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    controller: _commentController,
                    maxLines: 3,
                    minLines: 1,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      hintText: 'Share a tip, ask a question, or report results...',
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 8,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _postComment,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                  ),
                  child: const Icon(Icons.send_rounded, size: 18),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (comments.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Icon(
                    Icons.chat_bubble_outline_rounded,
                    color: colors.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'No comments yet. Be the first to share a helpful tip for this repair.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          for (final comment in comments) ...[
            _CommentCard(
              comment: comment,
              isReplying: _replyingToCommentId == comment.id,
              replyController: _replyController,
              onToggleLike: () => widget.controller
                  .toggleCommentLike(widget.guideId, comment.id),
              onStartReply: () {
                setState(() {
                  if (_replyingToCommentId == comment.id) {
                    _replyingToCommentId = null;
                  } else {
                    _replyingToCommentId = comment.id;
                    _replyController.clear();
                  }
                });
              },
              onSubmitReply: () => _postReply(comment.id),
              onDelete: comment.isOwn
                  ? () => widget.controller
                      .deleteComment(widget.guideId, comment.id)
                  : null,
              onToggleReplyLike: (replyId) => widget.controller
                  .toggleReplyLike(widget.guideId, comment.id, replyId),
            ),
            const SizedBox(height: 10),
          ],
      ],
    );
  }
}

class _CommentCard extends StatelessWidget {
  const _CommentCard({
    required this.comment,
    required this.isReplying,
    required this.replyController,
    required this.onToggleLike,
    required this.onStartReply,
    required this.onSubmitReply,
    required this.onToggleReplyLike,
    this.onDelete,
  });

  final GuideComment comment;
  final bool isReplying;
  final TextEditingController replyController;
  final VoidCallback onToggleLike;
  final VoidCallback onStartReply;
  final VoidCallback onSubmitReply;
  final ValueChanged<String> onToggleReplyLike;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: colors.primaryContainer,
                  child: Text(
                    comment.authorInitials,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        comment.authorName,
                        style: theme.textTheme.titleSmall,
                      ),
                      Text(
                        Formatters.relativeDate(comment.createdAt),
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onDelete != null)
                  IconButton(
                    tooltip: 'Delete comment',
                    visualDensity: VisualDensity.compact,
                    onPressed: onDelete,
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      size: 18,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(comment.text, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                _ActionPillButton(
                  icon: comment.isLikedByMe
                      ? Icons.thumb_up_rounded
                      : Icons.thumb_up_outlined,
                  label: '${comment.likeCount}',
                  active: comment.isLikedByMe,
                  onTap: onToggleLike,
                ),
                const SizedBox(width: 12),
                _ActionPillButton(
                  icon: Icons.reply_rounded,
                  label: isReplying ? 'Cancel' : 'Reply',
                  active: isReplying,
                  onTap: onStartReply,
                ),
              ],
            ),
            if (comment.replies.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                margin: const EdgeInsets.only(left: 14),
                padding: const EdgeInsets.only(left: 12),
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(color: colors.outline, width: 2),
                  ),
                ),
                child: Column(
                  children: [
                    for (final reply in comment.replies) ...[
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 12,
                                  backgroundColor: colors.primaryContainer,
                                  child: Text(
                                    reply.authorInitials,
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w800,
                                      color: colors.primary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  reply.authorName,
                                  style: theme.textTheme.labelMedium,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '• ${Formatters.relativeDate(reply.createdAt)}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              reply.text,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurface,
                              ),
                            ),
                            const SizedBox(height: 4),
                            _ActionPillButton(
                              icon: reply.isLikedByMe
                                  ? Icons.thumb_up_rounded
                                  : Icons.thumb_up_outlined,
                              label: '${reply.likeCount}',
                              active: reply.isLikedByMe,
                              onTap: () => onToggleReplyLike(reply.id),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            if (isReplying) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: replyController,
                      textCapitalization: TextCapitalization.sentences,
                      onSubmitted: (_) => onSubmitReply(),
                      decoration: const InputDecoration(
                        hintText: 'Write a reply...',
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: onSubmitReply,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                    child: const Text('Reply'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ActionPillButton extends StatelessWidget {
  const _ActionPillButton({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final fg = active ? colors.primary : colors.onSurfaceVariant;

    return InkWell(
      borderRadius: BorderRadius.circular(AppRadii.pill),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: fg),
            const SizedBox(width: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: fg,
                    fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
