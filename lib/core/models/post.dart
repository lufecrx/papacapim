import '../utils/utils.dart';

class Post {
  final int id;
  final String userLogin;
  final int? postId; 
  final String message;
  final DateTime createdAt;
  final DateTime updatedAt;

  Post({
    required this.id,
    required this.userLogin,
    this.postId,
    required this.message,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    final id = json.containsKey('id') 
        ? ValidationUtils.parseId(json['id']) 
        : ValidationUtils.generateFallbackIdFromJson(json);
    
    final userLogin = ValidationUtils.validateNonEmptyString(json['user_login']);
    final postId = ValidationUtils.parseOptionalId(json['post_id']);
    final message = ValidationUtils.validateNonEmptyString(json['message']);
    final createdAt = DateTimeUtils.parseDateTime(json['created_at']);
    final updatedAt = DateTimeUtils.parseDateTime(json['updated_at']);
    
    return Post(
      id: id,
      userLogin: userLogin,
      postId: postId,
      message: message,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_login': userLogin,
      'post_id': postId,
      'message': message,
      'created_at': DateTimeUtils.toIsoString(createdAt),
      'updated_at': DateTimeUtils.toIsoString(updatedAt),
    };
  }

  bool get isReply => postId != null;
}
