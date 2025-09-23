/// Constantes gerais da aplicação
class AppConstants {
  AppConstants._();

  // Informações da aplicação
  static const String appName = 'Papacapim';
  static const String appDescription = 'Rede social Papacapim';

  // URLs e endpoints
  static const String baseUrl = 'https://api.papacapim.just.pro.br';
  
  // Headers HTTP
  static const String contentTypeHeader = 'Content-Type';
  static const String applicationJsonContentType = 'application/json';
  static const String sessionTokenHeader = 'x-session-token';

  // Chaves de armazenamento local
  static const String sessionTokenKey = 'session_token';
  static const String sessionIdKey = 'session_id';
  static const String currentUserLoginKey = 'current_user_login';

  // Limites e valores padrão
  static const int defaultPostCharacterLimit = 280;
  static const int hashCodeModulo = 1000000;
  static const int defaultFallbackId = 0;

  // Duração de animações
  static const Duration splashDuration = Duration(seconds: 1);
  static const Duration debounceDelay = Duration(milliseconds: 300);
}
