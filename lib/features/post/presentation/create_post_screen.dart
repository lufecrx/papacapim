import 'package:flutter/material.dart';
import '../../../shared/services/api_service.dart';

class CreatePostScreen extends StatefulWidget {
  final int? replyToPostId;
  final String? replyToUser;

  const CreatePostScreen({
    super.key,
    this.replyToPostId,
    this.replyToUser,
  });

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _messageController = TextEditingController();
  final _apiService = ApiService();
  bool _isPosting = false;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _createPost() async {
    final message = _messageController.text.trim();
    if (message.isEmpty) return;

    setState(() {
      _isPosting = true;
    });

    try {
      if (widget.replyToPostId != null) {
        await _apiService.replyToPost(widget.replyToPostId!, message);
      } else {
        await _apiService.createPost(message);
      }

      if (mounted) {
        Navigator.of(context).pop(true); 
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao criar post: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isPosting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isReply = widget.replyToPostId != null;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(isReply ? 'Responder' : 'Novo Post'),
        actions: [
          TextButton(
            onPressed: _isPosting || _messageController.text.trim().isEmpty 
                ? null 
                : _createPost,
            child: _isPosting
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Postar'),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (isReply) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.reply, color: Colors.grey[600]),
                    const SizedBox(width: 8),
                    Text(
                      'Respondendo a @${widget.replyToUser}',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            Expanded(
              child: TextField(
                controller: _messageController,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                decoration: InputDecoration(
                  hintText: isReply 
                      ? 'Escreva sua resposta...' 
                      : 'O que está acontecendo?',
                  border: InputBorder.none,
                ),
                style: const TextStyle(fontSize: 18),
                onChanged: (value) {
                  setState(() {
                  });
                },
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${_messageController.text.length}/280',
                  style: TextStyle(
                    color: _messageController.text.length > 280 
                        ? Colors.red 
                        : Colors.grey[600],
                  ),
                ),
                ElevatedButton(
                  onPressed: _isPosting || 
                      _messageController.text.trim().isEmpty ||
                      _messageController.text.length > 280
                      ? null 
                      : _createPost,
                  child: _isPosting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(isReply ? 'Responder' : 'Postar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
