/// ===========================================================================
/// FOYDALANUVCHI MODELI
/// ===========================================================================
/// Foydalanuvchi ma'lumotlarini saqlash uchun model.
/// ===========================================================================

class UserModel {
  /// Foydalanuvchining noyob identifikatori
  final String id;
  
  /// Email manzili
  final String email;
  
  /// To'liq ism (ixtiyoriy)
  final String? fullName;
  
  /// Profil rasmi URL (ixtiyoriy)
  final String? avatarUrl;
  
  /// Ro'yxatdan o'tgan sana
  final DateTime createdAt;

  const UserModel({
    required this.id,
    required this.email,
    this.fullName,
    this.avatarUrl,
    required this.createdAt,
  });

  // -------------------------------------------------------------------------
  // JSON SERIALIZATION
  // -------------------------------------------------------------------------

  /// JSON dan UserModel yaratish
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String,
      fullName: json['full_name'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  /// UserModel ni JSON ga aylantirish
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'full_name': fullName,
      'avatar_url': avatarUrl,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // -------------------------------------------------------------------------
  // YORDAMCHI METODLAR
  // -------------------------------------------------------------------------

  /// Foydalanuvchi nomini olish (fullName yoki email)
  String get displayName => fullName ?? email.split('@').first;

  /// Foydalanuvchi initsiallarini olish (avatar yo'q bo'lsa)
  String get initials {
    if (fullName != null && fullName!.isNotEmpty) {
      final words = fullName!.split(' ');
      if (words.length >= 2) {
        return '${words[0][0]}${words[1][0]}'.toUpperCase();
      }
      return fullName![0].toUpperCase();
    }
    return email[0].toUpperCase();
  }

  /// Yangi ma'lumotlar bilan nusxa yaratish
  UserModel copyWith({
    String? id,
    String? email,
    String? fullName,
    String? avatarUrl,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() => 'UserModel(id: $id, email: $email)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
