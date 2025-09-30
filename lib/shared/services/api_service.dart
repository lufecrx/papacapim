import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/models/models.dart';
import '../../core/constants/constants.dart';

class ApiService {
  String? _sessionToken;
  int? _sessionId;

  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  Future<void> initializeSession() async {
    final prefs = await SharedPreferences.getInstance();
    _sessionToken = prefs.getString(AppConstants.sessionTokenKey);
    _sessionId = prefs.getInt(AppConstants.sessionIdKey);
  }

  Future<void> _saveSession(String token, int id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.sessionTokenKey, token);
    await prefs.setInt(AppConstants.sessionIdKey, id);
    _sessionToken = token;
    _sessionId = id;
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.sessionTokenKey);
    await prefs.remove(AppConstants.sessionIdKey);
    await prefs.remove(AppConstants.currentUserLoginKey);
    _sessionToken = null;
    _sessionId = null;
  }

  bool get isAuthenticated => _sessionToken != null;

  int? get currentSessionId => _sessionId;

  Map<String, String> get _headers {
    final headers = {
      AppConstants.contentTypeHeader: AppConstants.applicationJsonContentType,
      if (_sessionToken != null) AppConstants.sessionTokenHeader: _sessionToken!,
    };

    return headers;
  }

  T _handleResponse<T>(
    http.Response response,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      try {
        final Map<String, dynamic> data = json.decode(response.body);
        return fromJson(data);
      } catch (e) {
        throw Exception(ErrorMessages.withDetails(
          ErrorMessages.serverDataProcessingError, 
          e.toString()
        ));
      }
    } else {
      String errorMessage;
      try {
        final errorData = json.decode(response.body);
        if (errorData is Map<String, dynamic>) {
          if (errorData.containsKey('errors')) {
            final errors = errorData['errors'];
            if (errors is Map<String, dynamic>) {
              final errorMessages = <String>[];
              errors.forEach((key, value) {
                if (value is List) {
                  errorMessages.addAll(
                    value.map((e) => '$key: $e').cast<String>(),
                  );
                } else {
                  errorMessages.add('$key: $value');
                }
              });
              errorMessage = errorMessages.join(', ');
            } else {
              errorMessage = errors.toString();
            }
          } else if (errorData.containsKey('error')) {
            errorMessage = errorData['error'].toString();
          } else {
            errorMessage = ErrorMessages.unknownError;
          }
        } else {
          errorMessage = response.body;
        }
      } catch (e) {
        errorMessage = ErrorMessages.withStatusCode(
          ErrorMessages.serverResponseProcessingError, 
          response.statusCode
        );
      }

      throw Exception(errorMessage);
    }
  }

  List<T> _handleListResponse<T>(
    http.Response response,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      try {
        final List<dynamic> data = json.decode(response.body);
        return data.map((item) {
          if (item is Map<String, dynamic>) {
            return fromJson(item);
          } else {
            throw Exception(ErrorMessages.withDetails(
              ErrorMessages.invalidListItem, 
              item.toString()
            ));
          }
        }).toList();
      } catch (e) {
        throw Exception(ErrorMessages.withDetails(
          ErrorMessages.serverListProcessingError, 
          e.toString()
        ));
      }
    } else {
      String errorMessage;
      try {
        final errorData = json.decode(response.body);
        if (errorData is Map<String, dynamic> &&
            errorData.containsKey('error')) {
          errorMessage = errorData['error'].toString();
        } else {
          errorMessage = response.body;
        }
      } catch (e) {
        errorMessage =
            'Erro ao processar resposta do servidor (Status: ${response.statusCode})';
      }

      throw Exception(errorMessage);
    }
  }

  Future<Session> createSession(String login, String password) async {
    final response = await http.post(
      Uri.parse('${AppConstants.baseUrl}/sessions'),
      headers: {AppConstants.contentTypeHeader: AppConstants.applicationJsonContentType},
      body: json.encode({'login': login, 'password': password}),
    );

    final session = _handleResponse(response, Session.fromJson);
    await _saveSession(session.token, session.id);
    await _saveCurrentUserLogin(session.userLogin);
    return session;
  }

  Future<void> deleteSession() async {
    if (_sessionId == null) return;

    await http.delete(
      Uri.parse('${AppConstants.baseUrl}/sessions/$_sessionId'),
      headers: _headers,
    );

    await clearSession();
  }

  Future<User> createUser({
    required String login,
    required String name,
    required String password,
    required String passwordConfirmation,
  }) async {
    final response = await http.post(
      Uri.parse('${AppConstants.baseUrl}/users'),
      headers: {
        AppConstants.contentTypeHeader: AppConstants.applicationJsonContentType,
      }, 
      body: json.encode({
        'user': {
          'login': login,
          'name': name,
          'password': password,
          'password_confirmation': passwordConfirmation,
        },
      }),
    );

    return _handleResponse(response, User.fromJson);
  }

  Future<User> updateUser({
    String? login,
    String? name,
    String? password,
    String? passwordConfirmation,
  }) async {
    final currentLogin = await _getCurrentUserLogin();
    if (currentLogin == null) {
      throw Exception(ErrorMessages.userNotAuthenticated);
    }

    final user = await getUser(currentLogin);

    final Map<String, dynamic> userData = {};
    if (login != null) userData['login'] = login;
    if (name != null) userData['name'] = name;
    if (password != null) userData['password'] = password;
    if (passwordConfirmation != null) {
      userData['password_confirmation'] = passwordConfirmation;
    }

    final response = await http.patch(
      Uri.parse('${AppConstants.baseUrl}/users/${user.id}'), 
      headers: _headers,
      body: json.encode({'user': userData}),
    );

    final updatedUser = _handleResponse(response, User.fromJson);
    await _saveCurrentUserLogin(updatedUser.login);
    return updatedUser;
  }

  Future<List<User>> getUsers({int? page, String? search}) async {
    final Map<String, String> queryParams = {};
    if (page != null) queryParams['page'] = page.toString();
    if (search != null) queryParams['search'] = search;

    final uri = Uri.parse(
      '${AppConstants.baseUrl}/users',
    ).replace(queryParameters: queryParams);
    final response = await http.get(uri, headers: _headers);

    return _handleListResponse(response, User.fromJson);
  }

  Future<User> getUser(String login) async {
    final response = await http.get(
      Uri.parse('${AppConstants.baseUrl}/users/$login'),
      headers: _headers,
    );

    return _handleResponse(response, User.fromJson);
  }

  Future<void> deleteCurrentUser() async {
    final currentLogin = await _getCurrentUserLogin();
    if (currentLogin == null) {
      throw Exception(ErrorMessages.userNotAuthenticated);
    }

    final user = await getUser(currentLogin);

    final response = await http.delete(
      Uri.parse('${AppConstants.baseUrl}/users/${user.id}'),
      headers: _headers,
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    }

    String errorMessage;
    try {
      final errorData = json.decode(response.body);
      if (errorData is Map<String, dynamic> && errorData.containsKey('error')) {
        errorMessage = errorData['error'].toString();
      } else {
        errorMessage = response.body;
      }
    } catch (e) {
      errorMessage = ErrorMessages.withStatusCode(
        ErrorMessages.serverResponseProcessingError,
        response.statusCode,
      );
    }

    throw Exception(errorMessage);
  }


  Future<Follower> followUser(String login) async {
    final response = await http.post(
      Uri.parse('${AppConstants.baseUrl}/users/$login/followers'),
      headers: _headers,
    );

    return _handleResponse(response, Follower.fromJson);
  }

  Future<List<User>> getFollowers(String login) async {
    final response = await http.get(
      Uri.parse('${AppConstants.baseUrl}/users/$login/followers'),
      headers: _headers,
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      try {
        final List<dynamic> data = json.decode(response.body);

        final List<User> followers = [];

        for (final item in data) {
          if (item is Map<String, dynamic>) {
            final followerUser = User(
              id: item['follower_id'] ?? 0,
              login: item['follower_login'] ?? '',
              name: item['follower_login'] ?? '', 
              createdAt:
                  DateTime.tryParse(item['created_at'] ?? '') ?? DateTime.now(),
              updatedAt:
                  DateTime.tryParse(item['updated_at'] ?? '') ?? DateTime.now(),
            );

            if (followerUser.login.isNotEmpty) {
              followers.add(followerUser);
            }
          }
        }

        return followers;
      } catch (e) {
        throw Exception('Erro ao processar lista de seguidores: $e');
      }
    } else {
      String errorMessage;
      try {
        final errorData = json.decode(response.body);
        if (errorData is Map<String, dynamic> &&
            errorData.containsKey('error')) {
          errorMessage = errorData['error'].toString();
        } else {
          errorMessage = response.body;
        }
      } catch (e) {
        errorMessage =
            'Erro ao processar resposta do servidor (Status: ${response.statusCode})';
      }

      throw Exception(errorMessage);
    }
  }

  Future<bool> isFollowing(String login) async {
    try {
      final currentUserLogin = await _getCurrentUserLogin();

      if (currentUserLogin == null) {
        return false;
      }

      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}/users/$login/followers'),
        headers: _headers,
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final List<dynamic> data = json.decode(response.body);

        final isFollowing = data.any((item) {
          if (item is Map<String, dynamic>) {
            return item['follower_login'] == currentUserLogin;
          }
          return false;
        });

        return isFollowing;
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  Future<void> unfollowUser(String login) async {
    final response = await http.delete(
      Uri.parse('${AppConstants.baseUrl}/users/$login/followers/1'),
      headers: _headers,
    );

    if (response.statusCode == 204) {
      return;
    }

    String errorMessage;
    try {
      final errorData = json.decode(response.body);
      if (errorData is Map<String, dynamic> && errorData.containsKey('error')) {
        errorMessage = errorData['error'].toString();
      } else {
        errorMessage = 'Erro desconhecido ao desfazer seguimento';
      }
    } catch (e) {
      errorMessage =
          'Erro ao processar resposta do servidor (Status: ${response.statusCode})';
    }

    throw Exception(errorMessage);
  } 

  Future<String?> _getCurrentUserLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final currentLogin = prefs.getString(AppConstants.currentUserLoginKey);

    return currentLogin;
  }

  Future<void> _saveCurrentUserLogin(String login) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.currentUserLoginKey, login);
  }

  Future<Post> createPost(String message) async {
    final response = await http.post(
      Uri.parse('${AppConstants.baseUrl}/posts'),
      headers: _headers,
      body: json.encode({
        'post': {'message': message},
      }),
    );

    return _handleResponse(response, Post.fromJson);
  }

  Future<Post> replyToPost(int postId, String message) async {
    final response = await http.post(
      Uri.parse('${AppConstants.baseUrl}/posts/$postId/replies'),
      headers: _headers,
      body: json.encode({
        'reply': {'message': message},
      }),
    );

    return _handleResponse(response, Post.fromJson);
  }

  Future<List<Post>> getPosts({
    int? page,
    bool feed = false,
    String? search,
  }) async {
    final Map<String, String> queryParams = {};
    if (page != null) queryParams['page'] = page.toString();
    if (feed) queryParams['feed'] = '1';
    if (search != null) queryParams['search'] = search;

    final uri = Uri.parse(
      '${AppConstants.baseUrl}/posts',
    ).replace(queryParameters: queryParams);
    final response = await http.get(uri, headers: _headers);

    return _handleListResponse(response, Post.fromJson);
  }

  Future<List<Post>> getUserPosts(String login, {int? page}) async {
    final Map<String, String> queryParams = {};
    if (page != null) queryParams['page'] = page.toString();

    final uri = Uri.parse(
      '${AppConstants.baseUrl}/users/$login/posts',
    ).replace(queryParameters: queryParams);
    final response = await http.get(uri, headers: _headers);

    return _handleListResponse(response, Post.fromJson);
  }

  Future<List<Post>> getPostReplies(int postId, {int? page}) async {
    final Map<String, String> queryParams = {};
    if (page != null) queryParams['page'] = page.toString();

    final uri = Uri.parse(
      '${AppConstants.baseUrl}/posts/$postId/replies',
    ).replace(queryParameters: queryParams);
    final response = await http.get(uri, headers: _headers);

    return _handleListResponse(response, Post.fromJson);
  }

  Future<void> deletePost(int postId) async {
    await http.delete(Uri.parse('${AppConstants.baseUrl}/posts/$postId'), headers: _headers);
  }

  Future<Like> likePost(int postId) async {
    final response = await http.post(
      Uri.parse('${AppConstants.baseUrl}/posts/$postId/likes'),
      headers: _headers,
    );

    return _handleResponse(response, Like.fromJson);
  }

  Future<List<Like>> getPostLikes(int postId) async {
    final response = await http.get(
      Uri.parse('${AppConstants.baseUrl}/posts/$postId/likes'),
      headers: _headers,
    );

    return _handleListResponse(response, Like.fromJson);
  }

  Future<void> unlikePost(int postId) async {
    final likes = await getPostLikes(postId);
    final currentUserLogin = await _getCurrentUserLogin();

    if (currentUserLogin != null) {
      final userLike = likes.firstWhere(
        (like) => like.userLogin == currentUserLogin,
        orElse: () => throw Exception('Like not found'),
      );

      await http.delete(
        Uri.parse('${AppConstants.baseUrl}/posts/$postId/likes/${userLike.id}'),
        headers: _headers,
      );
    }
  }
}
