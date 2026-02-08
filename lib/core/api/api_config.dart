/// ===========================================================================
/// API KONFIGURATSIYASI
/// ===========================================================================
/// Bu fayl barcha API sozlamalarini markazlashtirilgan holda saqlaydi.
/// Production muhitida BASE_URL ni haqiqiy server manzili bilan almashtiring.
/// ===========================================================================

class ApiConfig {
  // -------------------------------------------------------------------------
  // ASOSIY SOZLAMALAR
  // -------------------------------------------------------------------------
  
  /// API ning asosiy manzili
  /// TODO: Production uchun haqiqiy server URL bilan almashtiring
  static const String baseUrl = 'https://api.example.com/v1';
  
  /// So'rov vaqti tugashi (sekundlarda)
  static const int connectionTimeout = 30;
  static const int receiveTimeout = 30;

  // -------------------------------------------------------------------------
  // ENDPOINT YO'LLARI
  // -------------------------------------------------------------------------
  
  /// Autentifikatsiya endpointlari
  static const String loginEndpoint = '/auth/login';
  static const String registerEndpoint = '/auth/register';
  static const String refreshTokenEndpoint = '/auth/refresh';
  static const String logoutEndpoint = '/auth/logout';
  
  /// Foydalanuvchi endpointlari
  static const String userProfileEndpoint = '/user/profile';

  // -------------------------------------------------------------------------
  // TOKEN SOZLAMALARI
  // -------------------------------------------------------------------------
  
  /// Access token muddati (daqiqalarda)
  /// Odatda 15-30 daqiqa bo'ladi
  static const int accessTokenExpiryMinutes = 15;
  
  /// Refresh token muddati (kunlarda)
  /// Odatda 7-30 kun bo'ladi
  static const int refreshTokenExpiryDays = 7;

  // -------------------------------------------------------------------------
  // HTTP HEADERLAR
  // -------------------------------------------------------------------------
  
  /// Standart HTTP headerlari
  static Map<String, String> get defaultHeaders => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
  
  /// Autentifikatsiya headeri yaratish
  /// [token] - Bearer token
  static Map<String, String> authHeaders(String token) => {
    ...defaultHeaders,
    'Authorization': 'Bearer $token',
  };
}
