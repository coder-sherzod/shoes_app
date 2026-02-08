/// ===========================================================================
/// API XATOLIKLARI (EXCEPTIONS)
/// ===========================================================================
/// Bu fayl API so'rovlarida yuzaga keladigan xatoliklarni boshqarish uchun
/// custom exception klasslarini o'z ichiga oladi.
/// ===========================================================================

/// Asosiy API xatolik klassi
/// Barcha API xatoliklari bu klassdan meros oladi
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic data;

  const ApiException({
    required this.message,
    this.statusCode,
    this.data,
  });

  @override
  String toString() => 'ApiException: $message (Status: $statusCode)';
}

// ---------------------------------------------------------------------------
// XATOLIK TURLARI
// ---------------------------------------------------------------------------

/// Tarmoq xatoligi - internet yo'q yoki server javob bermayapti
class NetworkException extends ApiException {
  const NetworkException({
    super.message = 'Internet aloqasi yo\'q. Iltimos, tarmoqni tekshiring.',
    super.statusCode,
  });
}

/// Autentifikatsiya xatoligi - noto'g'ri login/parol yoki token muddati tugagan
class AuthenticationException extends ApiException {
  const AuthenticationException({
    super.message = 'Autentifikatsiya xatoligi. Qayta kiring.',
    super.statusCode = 401,
  });
}

/// Ruxsat yo'q xatoligi - foydalanuvchida kerakli huquqlar yo'q
class ForbiddenException extends ApiException {
  const ForbiddenException({
    super.message = 'Bu amalni bajarishga ruxsat yo\'q.',
    super.statusCode = 403,
  });
}

/// Resurs topilmadi xatoligi
class NotFoundException extends ApiException {
  const NotFoundException({
    super.message = 'So\'ralgan ma\'lumot topilmadi.',
    super.statusCode = 404,
  });
}

/// Validatsiya xatoligi - noto'g'ri ma'lumotlar yuborilgan
class ValidationException extends ApiException {
  final Map<String, List<String>>? errors;

  const ValidationException({
    super.message = 'Kiritilgan ma\'lumotlar noto\'g\'ri.',
    super.statusCode = 422,
    this.errors,
  });
}

/// Server xatoligi - serverda kutilmagan xatolik
class ServerException extends ApiException {
  const ServerException({
    super.message = 'Server xatoligi. Keyinroq urinib ko\'ring.',
    super.statusCode = 500,
  });
}

/// Timeout xatoligi - so'rov vaqti tugadi
class TimeoutException extends ApiException {
  const TimeoutException({
    super.message = 'So\'rov vaqti tugadi. Qayta urinib ko\'ring.',
    super.statusCode,
  });
}

// ---------------------------------------------------------------------------
// YORDAMCHI FUNKSIYA
// ---------------------------------------------------------------------------

/// HTTP status kodidan tegishli exception yaratish
/// 
/// [statusCode] - HTTP javob kodi
/// [message] - Xatolik xabari (ixtiyoriy)
/// [data] - Qo'shimcha ma'lumotlar (ixtiyoriy)
ApiException createApiException({
  required int statusCode,
  String? message,
  dynamic data,
}) {
  switch (statusCode) {
    case 401:
      return AuthenticationException(
        message: message ?? 'Autentifikatsiya xatoligi. Qayta kiring.',
      );
    case 403:
      return ForbiddenException(
        message: message ?? 'Bu amalni bajarishga ruxsat yo\'q.',
      );
    case 404:
      return NotFoundException(
        message: message ?? 'So\'ralgan ma\'lumot topilmadi.',
      );
    case 422:
      return ValidationException(
        message: message ?? 'Kiritilgan ma\'lumotlar noto\'g\'ri.',
        errors: data is Map<String, List<String>> ? data : null,
      );
    case >= 500:
      return ServerException(
        message: message ?? 'Server xatoligi. Keyinroq urinib ko\'ring.',
        statusCode: statusCode,
      );
    default:
      return ApiException(
        message: message ?? 'Noma\'lum xatolik yuz berdi.',
        statusCode: statusCode,
        data: data,
      );
  }
}
