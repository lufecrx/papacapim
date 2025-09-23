import '../utils/utils.dart';

class Follower {
  final int id;
  final String followerLogin;
  final String followedLogin;
  final DateTime createdAt;
  final DateTime updatedAt;

  Follower({
    required this.id,
    required this.followerLogin,
    required this.followedLogin,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Follower.fromJson(Map<String, dynamic> json) {
    final id = json.containsKey('id') 
        ? ValidationUtils.parseId(json['id']) 
        : ValidationUtils.generateFallbackIdFromJson(json);
    
    final followerLogin = ValidationUtils.validateNonEmptyString(json['follower_login']);
    final followedLogin = ValidationUtils.validateNonEmptyString(json['followed_login']);
    final createdAt = DateTimeUtils.parseDateTime(json['created_at']);
    final updatedAt = DateTimeUtils.parseDateTime(json['updated_at']);
    
    return Follower(
      id: id,
      followerLogin: followerLogin,
      followedLogin: followedLogin,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'follower_login': followerLogin,
      'followed_login': followedLogin,
      'created_at': DateTimeUtils.toIsoString(createdAt),
      'updated_at': DateTimeUtils.toIsoString(updatedAt),
    };
  }
}
