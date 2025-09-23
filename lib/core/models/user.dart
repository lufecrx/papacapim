import '../utils/utils.dart';

class User {
  final int id;
  final String login;
  final String name;
  final DateTime createdAt;
  final DateTime updatedAt;

  User({
    required this.id,
    required this.login,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    final id = json.containsKey('id') 
        ? ValidationUtils.parseId(json['id']) 
        : ValidationUtils.generateFallbackId(json['login']?.toString());
    
    final login = ValidationUtils.validateNonEmptyString(json['login']);
    final name = ValidationUtils.validateNonEmptyString(json['name']);
    final createdAt = DateTimeUtils.parseDateTime(json['created_at']);
    final updatedAt = DateTimeUtils.parseDateTime(json['updated_at']);
    
    return User(
      id: id,
      login: login,
      name: name,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'login': login,
      'name': name,
      'created_at': DateTimeUtils.toIsoString(createdAt),
      'updated_at': DateTimeUtils.toIsoString(updatedAt),
    };
  }
}
