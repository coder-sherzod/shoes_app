import 'dart:convert';
import 'dart:math';
import '../api/api_config.dart';
import '../api/api_exception.dart';
import '../models/token_model.dart';
import '../models/user_model.dart';
import 'token_service.dart';

/// ===========================================================================
/// AUTH API SERVISI
/// ===========================================================================
/// Autentifikatsiya bilan bog'liq barcha API operatsiyalarini bajaradi.
/// 
/// MUHIM: Hozir Mock API ishlatiladi (haqiqiy server yo'q).
/// Production uchun _mock metodlarni haqiqiy HTTP so'rovlarga almashtiring.
/// ===========================================================================

class AuthApiService {
  // -------------------------------------------------------------------------
  // SINGLETON PATTERN
  // -------------------------------------------------------------------------
  
  static AuthApiService? _instance;
  TokenService? _tokenService;

  AuthApiService._();

  static Future<AuthApiService> getInstance() async {
    if (_instance == null) {
      _instance = AuthApiService._();
      _instance!._tokenService = await TokenService.getInstance();
    }
    return _instance!;
  }

  // -------------------------------------------------------------------------
  // MOCK MA'LUMOTLAR BAZASI
  // -------------------------------------------------------------------------
  
  /// Ro'yxatdan o'tgan foydalanuvchilar (Mock)
  /// Production'da bu ma'lumotlar serverda saqlanadi
  static final Map<String, Map<String, dynamic>> _mockUsers = {};

  // -------------------------------------------------------------------------
  // REGISTER (RO'YXATDAN O'TISH)
  // -------------------------------------------------------------------------

  /// Yangi foydalanuvchi ro'yxatdan o'tkazish
  /// 
  /// [email] - Foydalanuvchi email manzili
  /// [password] - Parol
  /// 
  /// Muvaffaqiyatli bo'lsa TokenModel qaytaradi
  /// Xatolik bo'lsa ApiException tashlaydi
  /// 
  /// ```dart
  /// try {
  ///   final token = await authService.register(email, password);
  ///   await tokenService.saveTokens(token);
  /// } on ApiException catch (e) {
  ///   showError(e.message);
  /// }
  /// ```
  Future<TokenModel> register(String email, String password) async {
    // -----------------------------------------------------------------------
    // MOCK IMPLEMENTATSIYA
    // Production uchun haqiqiy HTTP so'rov bilan almashtiring:
    //
    // final response = await http.post(
    //   Uri.parse('${ApiConfig.baseUrl}${ApiConfig.registerEndpoint}'),
    //   headers: ApiConfig.defaultHeaders,
    //   body: jsonEncode({'email': email, 'password': password}),
    // );
    // 
    // if (response.statusCode != 201) {
    //   throw createApiException(
    //     statusCode: response.statusCode,
    //     message: jsonDecode(response.body)['message'],
    //   );
    // }
    // 
    // return TokenModel.fromJson(jsonDecode(response.body));
    // -----------------------------------------------------------------------

    // Tarmoq kechikishini simulyatsiya qilish
    await Future.delayed(const Duration(milliseconds: 800));

    // Email allaqachon ro'yxatdan o'tganmi tekshirish
    if (_mockUsers.containsKey(email)) {
      throw const ValidationException(
        message: 'Bu email allaqachon ro\'yxatdan o\'tgan',
      );
    }

    // Yangi foydalanuvchi yaratish
    final userId = _generateMockId();
    final now = DateTime.now();
    
    _mockUsers[email] = {
      'id': userId,
      'email': email,
      'password': password, // Real loyihada hash qilinadi!
      'created_at': now.toIso8601String(),
    };

    // Token yaratish
    return _generateMockTokens(userId, email);
  }

  // -------------------------------------------------------------------------
  // LOGIN (TIZIMGA KIRISH)
  // -------------------------------------------------------------------------

  /// Tizimga kirish
  /// 
  /// [email] - Foydalanuvchi email manzili
  /// [password] - Parol
  /// 
  /// Muvaffaqiyatli bo'lsa TokenModel qaytaradi
  /// 
  /// ```dart
  /// try {
  ///   final token = await authService.login(email, password);
  ///   await tokenService.saveTokens(token);
  ///   navigateToHome();
  /// } on AuthenticationException catch (e) {
  ///   showError('Email yoki parol noto\'g\'ri');
  /// }
  /// ```
  Future<TokenModel> login(String email, String password) async {
    // -----------------------------------------------------------------------
    // MOCK IMPLEMENTATSIYA
    // Production uchun haqiqiy HTTP so'rov bilan almashtiring
    // -----------------------------------------------------------------------

    await Future.delayed(const Duration(milliseconds: 800));

    // Foydalanuvchi mavjudligini tekshirish
    final user = _mockUsers[email];
    if (user == null) {
      throw const AuthenticationException(
        message: 'Bunday foydalanuvchi topilmadi',
      );
    }

    // Parolni tekshirish
    if (user['password'] != password) {
      throw const AuthenticationException(
        message: 'Parol noto\'g\'ri',
      );
    }

    // Token yaratish
    return _generateMockTokens(user['id'], email);
  }

  // -------------------------------------------------------------------------
  // REFRESH TOKEN (TOKENNI YANGILASH)
  // -------------------------------------------------------------------------

  /// Access tokenni yangilash
  /// 
  /// Refresh token orqali yangi access token olish.
  /// Bu metod avtomatik chaqiriladi access token muddati tugaganda.
  /// 
  /// ```dart
  /// if (token.isExpired) {
  ///   final newToken = await authService.refreshToken();
  ///   await tokenService.saveTokens(newToken);
  /// }
  /// ```
  Future<TokenModel> refreshToken() async {
    // -----------------------------------------------------------------------
    // MOCK IMPLEMENTATSIYA
    // -----------------------------------------------------------------------

    await Future.delayed(const Duration(milliseconds: 500));

    final currentToken = await _tokenService!.getTokens();
    if (currentToken == null) {
      throw const AuthenticationException(
        message: 'Refresh token topilmadi. Qayta kiring.',
      );
    }

    // Refresh token yaroqliligini tekshirish
    final isValid = await _tokenService!.isRefreshTokenValid();
    if (!isValid) {
      throw const AuthenticationException(
        message: 'Sessiya muddati tugagan. Qayta kiring.',
      );
    }

    // Yangi tokenlar yaratish
    // Real implementatsiyada server yangi tokenlarni qaytaradi
    return TokenModel(
      accessToken: _generateMockJwt('refreshed_user'),
      refreshToken: currentToken.refreshToken, // Refresh token o'zgarmaydi
      expiresAt: TokenService.calculateExpiryTime(),
    );
  }

  // -------------------------------------------------------------------------
  // LOGOUT (CHIQISH)
  // -------------------------------------------------------------------------

  /// Tizimdan chiqish
  /// 
  /// Serverdagi tokenni bekor qiladi va local tokenlarni o'chiradi.
  /// 
  /// ```dart
  /// await authService.logout();
  /// navigateToLogin();
  /// ```
  Future<void> logout() async {
    // -----------------------------------------------------------------------
    // MOCK IMPLEMENTATSIYA
    // Production'da server tokenni blacklist'ga qo'shadi
    //
    // final token = await _tokenService!.getAccessToken();
    // await http.post(
    //   Uri.parse('${ApiConfig.baseUrl}${ApiConfig.logoutEndpoint}'),
    //   headers: ApiConfig.authHeaders(token!),
    // );
    // -----------------------------------------------------------------------

    await Future.delayed(const Duration(milliseconds: 300));
    await _tokenService!.clearTokens();
  }

  // -------------------------------------------------------------------------
  // FOYDALANUVCHI MA'LUMOTLARI
  // -------------------------------------------------------------------------

  /// Joriy foydalanuvchi ma'lumotlarini olish
  Future<UserModel?> getCurrentUser() async {
    final token = await _tokenService!.getTokens();
    if (token == null) return null;

    // Token'dan foydalanuvchi ma'lumotlarini olish
    // Real implementatsiyada server /user/profile endpoint'idan olinadi
    try {
      final parts = token.accessToken.split('.');
      if (parts.length != 3) return null;

      final payload = _decodeBase64(parts[1]);
      final data = jsonDecode(payload);

      final email = data['email'] as String?;
      if (email == null) return null;

      final user = _mockUsers[email];
      if (user == null) {
        // Mock DB reset bo'lgan bo'lsa (Hot Restart), tokendan ma'lumotni tiklaymiz
        return UserModel(
          id: data['sub'] ?? _generateMockId(),
          email: email,
          createdAt: DateTime.now(),
        );
      }

      return UserModel.fromJson(user);
    } catch (e) {
      return null;
    }
  }

  // -------------------------------------------------------------------------
  // YORDAMCHI METODLAR (MOCK)
  // -------------------------------------------------------------------------

  /// Mock JWT token yaratish
  String _generateMockJwt(String userId) {
    // JWT header
    final header = base64Encode(utf8.encode(jsonEncode({
      'alg': 'HS256',
      'typ': 'JWT',
    })));

    // JWT payload
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final payload = base64Encode(utf8.encode(jsonEncode({
      'sub': userId,
      'iat': now,
      'exp': now + (ApiConfig.accessTokenExpiryMinutes * 60),
    })));

    // Mock signature
    final signature = base64Encode(utf8.encode('mock_signature_$userId'));

    return '$header.$payload.$signature';
  }

  /// Mock tokenlar yaratish
  TokenModel _generateMockTokens(String userId, String email) {
    // Access token uchun payload'ga email qo'shish
    final header = base64Encode(utf8.encode(jsonEncode({
      'alg': 'HS256',
      'typ': 'JWT',
    })));

    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final accessPayload = base64Encode(utf8.encode(jsonEncode({
      'sub': userId,
      'email': email,
      'iat': now,
      'exp': now + (ApiConfig.accessTokenExpiryMinutes * 60),
    })));

    final refreshPayload = base64Encode(utf8.encode(jsonEncode({
      'sub': userId,
      'iat': now,
      'exp': now + (ApiConfig.refreshTokenExpiryDays * 24 * 60 * 60),
    })));

    final signature = base64Encode(utf8.encode('mock_sig_$userId'));

    return TokenModel(
      accessToken: '$header.$accessPayload.$signature',
      refreshToken: '$header.$refreshPayload.$signature',
      expiresAt: TokenService.calculateExpiryTime(),
    );
  }

  /// Unique ID yaratish
  String _generateMockId() {
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final random = Random();
    return List.generate(24, (_) => chars[random.nextInt(chars.length)]).join();
  }

  /// Base64 decode
  String _decodeBase64(String str) {
    String normalized = str.replaceAll('-', '+').replaceAll('_', '/');
    while (normalized.length % 4 != 0) {
      normalized += '=';
    }
    return utf8.decode(base64Decode(normalized));
  }
}
