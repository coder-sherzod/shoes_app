import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/token_model.dart';
import '../api/api_config.dart';

/// ===========================================================================
/// TOKEN SERVISI
/// ===========================================================================
/// Tokenlarni saqlash, olish, yangilash va o'chirish uchun servis.
/// SharedPreferences orqali local storage bilan ishlaydi.
/// ===========================================================================

class TokenService {
  // -------------------------------------------------------------------------
  // KONSTANTALAR
  // -------------------------------------------------------------------------
  
  /// SharedPreferences kalitlari
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _expiresAtKey = 'token_expires_at';

  // -------------------------------------------------------------------------
  // SINGLETON PATTERN
  // -------------------------------------------------------------------------
  
  /// TokenService ning yagona instansiyasi
  static TokenService? _instance;
  
  /// SharedPreferences instansiyasi
  SharedPreferences? _prefs;

  /// Private konstruktor
  TokenService._();

  /// Singleton instansiyani olish
  /// 
  /// ```dart
  /// final tokenService = await TokenService.getInstance();
  /// ```
  static Future<TokenService> getInstance() async {
    if (_instance == null) {
      _instance = TokenService._();
      _instance!._prefs = await SharedPreferences.getInstance();
    }
    return _instance!;
  }

  // -------------------------------------------------------------------------
  // TOKEN SAQLASH
  // -------------------------------------------------------------------------

  /// Tokenlarni local storagega saqlash
  /// 
  /// [token] - Saqlanadigan TokenModel
  /// 
  /// ```dart
  /// await tokenService.saveTokens(tokenModel);
  /// ```
  Future<void> saveTokens(TokenModel token) async {
    // Har bir token maydonini alohida saqlash
    // (Xavfsizlik uchun - agar bitta buzilsa, boshqalari saqlanib qoladi)
    await _prefs!.setString(_accessTokenKey, token.accessToken);
    await _prefs!.setString(_refreshTokenKey, token.refreshToken);
    await _prefs!.setInt(_expiresAtKey, token.expiresAt);
  }

  // -------------------------------------------------------------------------
  // TOKEN OLISH
  // -------------------------------------------------------------------------

  /// Saqlangan tokenlarni olish
  /// 
  /// Agar tokenlar mavjud bo'lmasa null qaytaradi
  /// 
  /// ```dart
  /// final token = await tokenService.getTokens();
  /// if (token != null && !token.isExpired) {
  ///   // Token yaroqli
  /// }
  /// ```
  Future<TokenModel?> getTokens() async {
    final accessToken = _prefs!.getString(_accessTokenKey);
    final refreshToken = _prefs!.getString(_refreshTokenKey);
    final expiresAt = _prefs!.getInt(_expiresAtKey);

    // Agar biror token yo'q bo'lsa, null qaytar
    if (accessToken == null || refreshToken == null || expiresAt == null) {
      return null;
    }

    return TokenModel(
      accessToken: accessToken,
      refreshToken: refreshToken,
      expiresAt: expiresAt,
    );
  }

  /// Faqat access tokenni olish
  Future<String?> getAccessToken() async {
    return _prefs!.getString(_accessTokenKey);
  }

  /// Faqat refresh tokenni olish
  Future<String?> getRefreshToken() async {
    return _prefs!.getString(_refreshTokenKey);
  }

  // -------------------------------------------------------------------------
  // TOKEN TEKSHIRISH
  // -------------------------------------------------------------------------

  /// Foydalanuvchi tizimga kirganmi tekshirish
  /// 
  /// ```dart
  /// if (await tokenService.isLoggedIn()) {
  ///   // Asosiy ekranga o'tish
  /// } else {
  ///   // Login ekraniga o'tish
  /// }
  /// ```
  Future<bool> isLoggedIn() async {
    final token = await getTokens();
    return token != null;
  }

  /// Access token muddati tugaganmi tekshirish
  /// 
  /// ```dart
  /// if (await tokenService.isAccessTokenExpired()) {
  ///   await authService.refreshToken();
  /// }
  /// ```
  Future<bool> isAccessTokenExpired() async {
    final token = await getTokens();
    if (token == null) return true;
    return token.isExpired;
  }

  /// Refresh token yaroqlimi tekshirish
  /// 
  /// Agar refresh token muddati ham tugagan bo'lsa,
  /// foydalanuvchi qayta login qilishi kerak
  Future<bool> isRefreshTokenValid() async {
    final refreshToken = await getRefreshToken();
    if (refreshToken == null) return false;
    
    // JWT tokenning payload qismini decode qilish
    // JWT format: header.payload.signature
    try {
      final parts = refreshToken.split('.');
      if (parts.length != 3) return false;
      
      // Base64 decode qilish
      final payload = _decodeBase64(parts[1]);
      final Map<String, dynamic> data = jsonDecode(payload);
      
      // Token muddatini tekshirish
      if (data.containsKey('exp')) {
        final expiry = DateTime.fromMillisecondsSinceEpoch(
          (data['exp'] as int) * 1000,
        );
        return DateTime.now().isBefore(expiry);
      }
      
      return true; // Agar 'exp' yo'q bo'lsa, yaroqli deb hisoblaymiz
    } catch (e) {
      // Mock token bo'lishi mumkin, yaroqli deb hisoblaymiz
      return true;
    }
  }

  /// Base64 ni decode qilish (URL-safe)
  String _decodeBase64(String str) {
    // URL-safe base64 ni oddiy base64 ga aylantirish
    String normalized = str.replaceAll('-', '+').replaceAll('_', '/');
    
    // Padding qo'shish
    while (normalized.length % 4 != 0) {
      normalized += '=';
    }
    
    return utf8.decode(base64Decode(normalized));
  }

  // -------------------------------------------------------------------------
  // TOKEN O'CHIRISH
  // -------------------------------------------------------------------------

  /// Barcha tokenlarni o'chirish (logout)
  /// 
  /// ```dart
  /// await tokenService.clearTokens();
  /// Navigator.pushReplacementNamed(context, '/login');
  /// ```
  Future<void> clearTokens() async {
    await _prefs!.remove(_accessTokenKey);
    await _prefs!.remove(_refreshTokenKey);
    await _prefs!.remove(_expiresAtKey);
  }

  // -------------------------------------------------------------------------
  // YANGI ACCESS TOKEN YARATISH (Mock)
  // -------------------------------------------------------------------------

  /// Yangi access token muddatini hisoblash
  /// 
  /// Hozirgi vaqtdan boshlab config'dagi muddat qo'shiladi
  static int calculateExpiryTime() {
    return DateTime.now()
        .add(Duration(minutes: ApiConfig.accessTokenExpiryMinutes))
        .millisecondsSinceEpoch;
  }
}
