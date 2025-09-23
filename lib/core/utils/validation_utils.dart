import '../constants/constants.dart';

/// Utilitários para validação de dados
class ValidationUtils {
  ValidationUtils._();

  /// Valida e converte um valor dinâmico em int
  static int parseId(dynamic value) {
    if (value == null) {
      throw Exception(ErrorMessages.idCannotBeNull);
    }
    
    if (value is int) {
      return value;
    }
    
    if (value is String && value.isNotEmpty) {
      final parsed = int.tryParse(value);
      if (parsed != null) return parsed;
    }
    
    throw Exception(
      '${ErrorMessages.invalidIdValue}: $value (type: ${value.runtimeType})'
    );
  }

  /// Converte um valor dinâmico opcional em int
  static int? parseOptionalId(dynamic value) {
    if (value == null) return null;
    
    try {
      return parseId(value);
    } catch (e) {
      return null;
    }
  }

  /// Gera um ID de fallback baseado em uma string
  static int generateFallbackId(String? baseString) {
    if (baseString == null || baseString.isEmpty) {
      return AppConstants.defaultFallbackId;
    }
    
    return baseString.hashCode.abs() % AppConstants.hashCodeModulo;
  }

  /// Gera um ID de fallback baseado em um mapa JSON
  static int generateFallbackIdFromJson(Map<String, dynamic> json) {
    final combinedValues = json.values
        .where((value) => value != null)
        .map((value) => value.toString())
        .join();
    
    return generateFallbackId(combinedValues);
  }

  /// Valida se uma string não está vazia
  static String validateNonEmptyString(dynamic value, [String defaultValue = '']) {
    if (value == null) return defaultValue;
    
    final stringValue = value.toString();
    return stringValue.isEmpty ? defaultValue : stringValue;
  }

  /// Valida formato de email básico
  static bool isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  /// Valida se a senha atende aos critérios mínimos
  static bool isValidPassword(String password) {
    return password.length >= 6;
  }

  /// Valida se o nome de usuário é válido
  static bool isValidUsername(String username) {
    return RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(username) && username.length >= 3;
  }
}
