import 'package:flutter/material.dart';
import '../../core/models/models.dart';
import '../../core/constants/constants.dart';
import '../../core/utils/utils.dart';
import '../../shared/services/api_service.dart';
import '../../features/auth/data/auth_service.dart';
import '../../features/profile/presentation/profile_screen.dart';

class PostCard extends StatefulWidget {
  final Post post;
  final VoidCallback? onTap;
  final VoidCallback? onRefresh;
  final VoidCallback? onDeleted;

  const PostCard({
    super.key,
    required this.post,
    this.onTap,
    this.onRefresh,
    this.onDeleted,
  });

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  final ApiService _apiService = ApiService();
  final AuthService _authService = AuthService();
  
  bool _isLiked = false;
  int _likeCount = 0;
  bool _isLikeLoading = false;
  bool _isOwnPost = false;
  bool _isDeletingPost = false;

  static const String _deleteAction = 'delete';

  @override
  void initState() {
    super.initState();
    _isOwnPost = _authService.currentUserLogin == widget.post.userLogin;
    _loadLikes();
  }

  Future<void> _loadLikes() async {
    try {
      final List<Like> likes = await _apiService.getPostLikes(widget.post.id);
      final currentUserLogin = _authService.currentUserLogin;
      
      setState(() {
        _likeCount = likes.length;
        final userLogin = currentUserLogin;
        _isLiked = userLogin != null && 
            likes.where((like) => like.userLogin == userLogin).isNotEmpty;
        if (userLogin != null) {
          _isOwnPost = userLogin == widget.post.userLogin;
        }
      });
    } catch (e) {
      // Lida com erros silenciosamente
    }
  }

  Future<void> _confirmDeletePost() async {
    if (_isDeletingPost) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        return AlertDialog(
          title: const Text(UIStrings.deletePostConfirmTitle),
          content: const Text(UIStrings.deletePostConfirmMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text(UIStrings.cancelButton),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: theme.colorScheme.error,
                foregroundColor: theme.colorScheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text(UIStrings.confirmDeleteButton),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await _performDeletePost();
    }
  }

  Future<void> _performDeletePost() async {
    if (_isDeletingPost) return;

    setState(() {
      _isDeletingPost = true;
    });

    try {
      await _apiService.deletePost(widget.post.id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(UIStrings.postDeletedSuccess),
          backgroundColor: Colors.green,
        ),
      );

      widget.onRefresh?.call();
      widget.onDeleted?.call();
    } catch (e) {
      if (mounted) {
        final rawMessage = e.toString().replaceFirst('Exception: ', '');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              rawMessage.isNotEmpty
                  ? ErrorMessages.withDetails(
                      ErrorMessages.deletePostError,
                      rawMessage,
                    )
                  : ErrorMessages.deletePostError,
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isDeletingPost = false;
        });
      }
    }
  }

  Widget _buildOwnerMenu(BuildContext context) {
    if (_isDeletingPost) {
      return SizedBox(
        width: 32,
        height: 32,
        child: Center(
          child: SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }

    return PopupMenuButton<String>(
      tooltip: UIStrings.deletePostButton,
      onSelected: (value) {
        if (value == _deleteAction) {
          _confirmDeletePost();
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: _deleteAction,
          child: Text(UIStrings.deletePostButton),
        ),
      ],
      icon: const Icon(Icons.more_vert),
    );
  }

  Future<void> _toggleLike() async {
    if (_isLikeLoading) return;

    setState(() {
      _isLikeLoading = true;
    });

    try {
      if (_isLiked) {
        await _apiService.unlikePost(widget.post.id);
        setState(() {
          _isLiked = false;
          _likeCount = _likeCount > 0 ? _likeCount - 1 : 0;
        });
      } else {
        await _apiService.likePost(widget.post.id);
        setState(() {
          _isLiked = true;
          _likeCount++;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(ErrorMessages.withDetails(
            ErrorMessages.likeError, 
            e.toString()
          ))),
        );
      }
    } finally {
      setState(() {
        _isLikeLoading = false;
      });
    }
  }

  String _formatDate(DateTime date) {
    return DateTimeUtils.formatTimeAgo(date);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => ProfileScreen(
                            userLogin: widget.post.userLogin,
                          ),
                        ),
                      );
                    },
                    child: CircleAvatar(
                      backgroundColor: Theme.of(context).primaryColor,
                      child: Text(
                        widget.post.userLogin[0].toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => ProfileScreen(
                              userLogin: widget.post.userLogin,
                            ),
                          ),
                        );
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '@${widget.post.userLogin}',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).primaryColor,
                            ),
                          ),
                          Text(
                            _formatDate(widget.post.createdAt),
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (widget.post.isReply)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Resposta',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  if (_isOwnPost)
                    Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: _buildOwnerMenu(context),
                    ),
                ],
              ),
              const SizedBox(height: 12),

              Text(
                widget.post.message,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  InkWell(
                    onTap: _toggleLike,
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _isLikeLoading
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : Icon(
                                  _isLiked ? Icons.favorite : Icons.favorite_border,
                                  size: 20,
                                  color: _isLiked ? Colors.red : Colors.grey[600],
                                ),
                          const SizedBox(width: 4),
                          Text(
                            _likeCount.toString(),
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),

                  InkWell(
                    onTap: widget.onTap,
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.chat_bubble_outline,
                            size: 20,
                            color: Colors.grey[600],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Responder',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
