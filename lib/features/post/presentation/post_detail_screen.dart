import 'package:flutter/material.dart';
import '../../../core/models/models.dart';
import '../../../shared/services/api_service.dart';
import '../../../shared/widgets/post_card.dart';
import 'create_post_screen.dart';

class PostDetailScreen extends StatefulWidget {
  final Post post;

  const PostDetailScreen({super.key, required this.post});

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  final ApiService _apiService = ApiService();
  List<Post> _replies = [];
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadReplies();
  }

  Future<void> _loadReplies() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final replies = await _apiService.getPostReplies(widget.post.id);
      setState(() {
        _replies = replies;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _replyToPost() async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CreatePostScreen(
          replyToPostId: widget.post.id,
          replyToUser: widget.post.userLogin,
        ),
      ),
    );

    if (result == true) {
      _loadReplies();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Post'),
        actions: [
          IconButton(
            icon: const Icon(Icons.reply),
            onPressed: _replyToPost,
          ),
        ],
      ),
      body: Column(
        children: [
          PostCard(
            post: widget.post,
            onDeleted: () {
              if (mounted) {
                Navigator.of(context).pop(true);
              }
            },
          ),
          
          Container(
            height: 8,
            color: Colors.grey[100],
          ),

          Container(
            padding: const EdgeInsets.all(16),
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey[50],
              border: Border(
                bottom: BorderSide(color: Colors.grey[200]!),
              ),
            ),
            child: Text(
              'Respostas',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),

          Expanded(
            child: _buildRepliesList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _replyToPost,
        child: const Icon(Icons.reply),
      ),
    );
  }

  Widget _buildRepliesList() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              'Erro ao carregar respostas',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadReplies,
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      );
    }

    if (_replies.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.chat_bubble_outline,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'Nenhuma resposta ainda',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            const Text('Seja o primeiro a responder!'),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _replyToPost,
              icon: const Icon(Icons.reply),
              label: const Text('Responder'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadReplies,
      child: ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: _replies.length,
        itemBuilder: (context, index) {
          final reply = _replies[index];
          return PostCard(
            post: reply,
            onTap: () async {
              final deleted = await Navigator.of(context).push<bool>(
                MaterialPageRoute(
                  builder: (context) => PostDetailScreen(post: reply),
                ),
              );

              if (deleted == true && mounted) {
                await _loadReplies();
              }
            },
            onRefresh: _loadReplies,
            onDeleted: _loadReplies,
          );
        },
      ),
    );
  }
}
