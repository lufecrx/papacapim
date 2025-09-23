import '../constants/constants.dart';

/// Utilitários para formatação de data e tempo
class DateTimeUtils {
  DateTimeUtils._();

  /// Formata uma diferença de tempo em formato amigável
  static String formatTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return '${difference.inDays}${UIStrings.daysAgo}';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}${UIStrings.hoursAgo}';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}${UIStrings.minutesAgo}';
    } else {
      return UIStrings.justNow;
    }
  }

  /// Valida e converte um valor dinâmico em DateTime
  static DateTime parseDateTime(dynamic value) {
    if (value == null) {
      throw Exception(ErrorMessages.dateTimeCannotBeNull);
    }
    
    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (e) {
        throw Exception('${ErrorMessages.invalidDateTimeValue}: $value');
      }
    }
    
    throw Exception('${ErrorMessages.invalidDateTimeValue}: $value');
  }

  /// Converte DateTime para string ISO 8601
  static String toIsoString(DateTime dateTime) {
    return dateTime.toIso8601String();
  }
}
