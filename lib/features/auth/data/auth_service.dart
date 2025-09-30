import '../../../shared/services/api_service.dart';
import '../../../core/models/models.dart';
import '../../../core/constants/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final ApiService _apiService = ApiService();

  String? _currentUserLogin;
  String? get currentUserLogin => _currentUserLogin;

  Future<void> initialize() async {
    await _apiService.initializeSession();
    final prefs = await SharedPreferences.getInstance();
    _currentUserLogin = prefs.getString(AppConstants.currentUserLoginKey);
  }

  bool get isAuthenticated => _apiService.isAuthenticated;

  Future<Session> login(String login, String password) async {
    try {
      final session = await _apiService.createSession(login, password);
      _currentUserLogin = session.userLogin;
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.currentUserLoginKey, session.userLogin);
      
      return session;
    } catch (e) {
      throw Exception(ErrorMessages.withDetails(
        ErrorMessages.loginFailed, 
        e.toString()
      ));
    }
  }

  Future<User> register({
    required String login,
    required String name,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      if (password != passwordConfirmation) {
        throw Exception(ErrorMessages.passwordsDoNotMatch);
      }

      final user = await _apiService.createUser(
        login: login,
        name: name,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );

      return user;
    } catch (e) {
      throw Exception(ErrorMessages.withDetails(
        ErrorMessages.registrationFailed, 
        e.toString()
      ));
    }
  }

  Future<void> logout() async {
    try {
      await _apiService.deleteSession();
      _currentUserLogin = null;
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppConstants.currentUserLoginKey);
    } catch (e) {
      await _apiService.clearSession();
      _currentUserLogin = null;
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppConstants.currentUserLoginKey);
    }
  }

  Future<User?> getCurrentUser() async {
    if (!isAuthenticated || _currentUserLogin == null) return null;
    
    try {
      return await _apiService.getUser(_currentUserLogin!);
    } catch (e) {
      return null;
    }
  }

  Future<User> updateCurrentUser({
    String? login,
    String? name,
    String? password,
    String? passwordConfirmation,
  }) async {
    if (!isAuthenticated) {
      throw Exception(ErrorMessages.userNotAuthenticated);
    }

    if (password != null && password != passwordConfirmation) {
      throw Exception(ErrorMessages.passwordsDoNotMatch);
    }

    try {
      final updatedUser = await _apiService.updateUser(
        login: login,
        name: name,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );

      if (login != null) {
        _currentUserLogin = login;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.currentUserLoginKey, login);
      }

      return updatedUser;
    } catch (e) {
      throw Exception(ErrorMessages.withDetails(
        ErrorMessages.updateFailed, 
        e.toString()
      ));
    }
  }

  Future<void> deleteAccount(String password) async {
    final login = _currentUserLogin;
    if (!isAuthenticated || login == null) {
      throw Exception(ErrorMessages.userNotAuthenticated);
    }

    try {
      await _apiService.createSession(login, password);
      await _apiService.deleteCurrentUser();
      _currentUserLogin = null;
      await _apiService.clearSession();
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppConstants.currentUserLoginKey);
    } catch (e) {
      throw Exception(ErrorMessages.withDetails(
        ErrorMessages.deleteAccountError,
        e.toString(),
      ));
    }
  }
}
