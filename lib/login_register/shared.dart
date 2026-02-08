import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

/// ===========================================================================
/// SHARED PREFERENCES HELPER
/// ===========================================================================
/// Foydalanuvchi ma'lumotlarini local storage'da saqlash uchun yordamchi klass.
/// ===========================================================================

class Prefs {
  // -------------------------------------------------------------------------
  // LEGACY METODLAR (eski kod uchun)
  // -------------------------------------------------------------------------
  
  /// Ro'yxatdan o'tgan foydalanuvchini saqlash (eski usul)
  /// @deprecated Endi tokenlar ishlatiladi, lekin eski kod uchun saqlab qolindi
  static Future<void> saveRegisteredUser(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('reg_email', email);
    await prefs.setString('reg_password', password);
  }

  /// Ro'yxatdan o'tgan foydalanuvchini olish (eski usul)
  /// @deprecated
  static Future<Map<String, String>> getRegisteredUser() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      "email": prefs.getString('reg_email') ?? "",
      "password": prefs.getString('reg_password') ?? "",
    };
  }

  // -------------------------------------------------------------------------
  // TOKEN METODLARI
  // -------------------------------------------------------------------------
  
  /// Token kalitlari
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _tokenExpiresAtKey = 'token_expires_at';
  static const String _userDataKey = 'user_data';

  /// Access tokenni saqlash
  static Future<void> saveAccessToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_accessTokenKey, token);
  }

  /// Access tokenni olish
  static Future<String?> getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_accessTokenKey);
  }

  /// Refresh tokenni saqlash
  static Future<void> saveRefreshToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_refreshTokenKey, token);
  }

  /// Refresh tokenni olish
  static Future<String?> getRefreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_refreshTokenKey);
  }

  /// Token muddatini saqlash
  static Future<void> saveTokenExpiresAt(int expiresAt) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_tokenExpiresAtKey, expiresAt);
  }

  /// Token muddatini olish
  static Future<int?> getTokenExpiresAt() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_tokenExpiresAtKey);
  }

  /// Barcha tokenlarni saqlash
  static Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
    required int expiresAt,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_accessTokenKey, accessToken);
    await prefs.setString(_refreshTokenKey, refreshToken);
    await prefs.setInt(_tokenExpiresAtKey, expiresAt);
  }

  /// Barcha tokenlarni o'chirish (logout)
  static Future<void> clearTokens() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_accessTokenKey);
    await prefs.remove(_refreshTokenKey);
    await prefs.remove(_tokenExpiresAtKey);
    await prefs.remove(_userDataKey);
  }

  /// Foydalanuvchi tizimga kirganmi tekshirish
  /// 
  /// ```dart
  /// if (await Prefs.isLoggedIn()) {
  ///   // Asosiy ekranga o'tish
  /// } else {
  ///   // Login ekraniga o'tish
  /// }
  /// ```
  static Future<bool> isLoggedIn() async {
    final accessToken = await getAccessToken();
    final expiresAt = await getTokenExpiresAt();
    
    if (accessToken == null || expiresAt == null) {
      return false;
    }

    // Token muddati tugaganmi tekshirish
    final now = DateTime.now().millisecondsSinceEpoch;
    return now < expiresAt;
  }

  // -------------------------------------------------------------------------
  // FOYDALANUVCHI MA'LUMOTLARI
  // -------------------------------------------------------------------------

  /// Foydalanuvchi ma'lumotlarini saqlash
  static Future<void> saveUserData(Map<String, dynamic> userData) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userDataKey, jsonEncode(userData));
  }

  /// Foydalanuvchi ma'lumotlarini olish
  static Future<Map<String, dynamic>?> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_userDataKey);
    if (data == null) return null;
    return jsonDecode(data) as Map<String, dynamic>;
  }
}
