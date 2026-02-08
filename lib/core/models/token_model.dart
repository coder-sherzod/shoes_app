/// ===========================================================================
/// TOKEN MODELI
/// ===========================================================================
/// JWT tokenlarni ifodalovchi model.
/// Access va Refresh tokenlarni saqlaydi.
/// ===========================================================================

class TokenModel {
  /// API so'rovlarida ishlatiladigan qisqa muddatli token
  final String accessToken;
  
  /// Yangi access token olish uchun ishlatiladigan uzoq muddatli token
  final String refreshToken;
  
  /// Access token muddati tugash vaqti (Unix timestamp millisekundlarda)
  final int expiresAt;

  const TokenModel({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
  });

  // -------------------------------------------------------------------------
  // JSON SERIALIZATION
  // -------------------------------------------------------------------------

  /// JSON dan TokenModel yaratish
  /// 
  /// API dan kelgan javobni parse qilish uchun ishlatiladi:
  /// ```dart
  /// final token = TokenModel.fromJson(response.data);
  /// ```
  factory TokenModel.fromJson(Map<String, dynamic> json) {
    return TokenModel(
      accessToken: json['access_token'] as String,
      refreshToken: json['refresh_token'] as String,
      expiresAt: json['expires_at'] as int,
    );
  }

  /// TokenModel ni JSON ga aylantirish
  /// 
  /// Tokenni saqlash uchun ishlatiladi:
  /// ```dart
  /// await prefs.setString('token', jsonEncode(token.toJson()));
  /// ```
  Map<String, dynamic> toJson() {
    return {
      'access_token': accessToken,
      'refresh_token': refreshToken,
      'expires_at': expiresAt,
    };
  }

  // -------------------------------------------------------------------------
  // YORDAMCHI METODLAR
  // -------------------------------------------------------------------------

  /// Access token muddati tugaganmi tekshirish
  /// 
  /// Token muddati tugashidan 1 daqiqa oldin true qaytaradi
  /// (network latency uchun xavfsiz chegarani ta'minlash)
  /// 
  /// ```dart
  /// if (token.isExpired) {
  ///   await refreshAccessToken();
  /// }
  /// ```
  bool get isExpired {
    // Hozirgi vaqtni millisekundlarda olish
    final now = DateTime.now().millisecondsSinceEpoch;
    
    // 1 daqiqa = 60,000 millisekund bufer vaqti
    // Token muddati tugashidan 1 daqiqa oldin yangilashni boshlash
    const bufferTime = 60 * 1000;
    
    return now >= (expiresAt - bufferTime);
  }

  /// Token muddati tugashiga qolgan vaqt (sekundlarda)
  int get expiresInSeconds {
    final now = DateTime.now().millisecondsSinceEpoch;
    final remaining = expiresAt - now;
    return remaining > 0 ? (remaining / 1000).round() : 0;
  }

  /// Debug uchun string ko'rinishi
  @override
  String toString() {
    return 'TokenModel(accessToken: ${accessToken.substring(0, 10)}..., '
           'expiresIn: ${expiresInSeconds}s)';
  }

  /// Tenglikni tekshirish
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TokenModel &&
           other.accessToken == accessToken &&
           other.refreshToken == refreshToken &&
           other.expiresAt == expiresAt;
  }

  @override
  int get hashCode => Object.hash(accessToken, refreshToken, expiresAt);
}
