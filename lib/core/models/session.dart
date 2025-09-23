import '../utils/utils.dart';

class Session {
  final int id;
  final String userLogin;
  final String token;
  final String ip;
  final DateTime createdAt;
  final DateTime updatedAt;

  Session({
    required this.id,
    required this.userLogin,
    required this.token,
    required this.ip,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Session.fromJson(Map<String, dynamic> json) {
    return Session(
      id: ValidationUtils.parseId(json['id']),
      userLogin: ValidationUtils.validateNonEmptyString(json['user_login']),
      token: ValidationUtils.validateNonEmptyString(json['token']),
      ip: ValidationUtils.validateNonEmptyString(json['ip']),
      createdAt: DateTimeUtils.parseDateTime(json['created_at']),
      updatedAt: DateTimeUtils.parseDateTime(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_login': userLogin,
      'token': token,
      'ip': ip,
      'created_at': DateTimeUtils.toIsoString(createdAt),
      'updated_at': DateTimeUtils.toIsoString(updatedAt),
    };
  }
}
