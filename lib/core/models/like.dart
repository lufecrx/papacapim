import '../utils/utils.dart';

class Like {
  final int id;
  final String userLogin;
  final int postId;
  final DateTime createdAt;
  final DateTime updatedAt;

  Like({
    required this.id,
    required this.userLogin,
    required this.postId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Like.fromJson(Map<String, dynamic> json) {
    final id = json.containsKey('id') 
        ? ValidationUtils.parseId(json['id']) 
        : ValidationUtils.generateFallbackIdFromJson(json);
    
    final userLogin = ValidationUtils.validateNonEmptyString(json['user_login']);
    final postId = ValidationUtils.parseId(json['post_id']);
    final createdAt = DateTimeUtils.parseDateTime(json['created_at']);
    final updatedAt = DateTimeUtils.parseDateTime(json['updated_at']);
    
    return Like(
      id: id,
      userLogin: userLogin,
      postId: postId,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_login': userLogin,
      'post_id': postId,
      'created_at': DateTimeUtils.toIsoString(createdAt),
      'updated_at': DateTimeUtils.toIsoString(updatedAt),
    };
  }
}
