import 'package:flutter/foundation.dart';
import '../api/api_exception.dart';
import '../models/token_model.dart';
import '../models/user_model.dart';
import '../services/auth_api_service.dart';
import '../services/token_service.dart';

/// ===========================================================================
/// AUTH PROVIDER
/// ===========================================================================
/// Autentifikatsiya holatini boshqaruvchi ChangeNotifier.
/// UI uchun reaktiv yangilanishlarni ta'minlaydi.
/// 
/// Ishlatish:
/// ```dart
/// Consumer<AuthProvider>(
///   builder: (context, auth, child) {
///     if (auth.isLoading) return LoadingWidget();
///     if (auth.isAuthenticated) return HomeScreen();
///     return LoginScreen();
///   },
/// )
/// ```
/// ===========================================================================

/// Autentifikatsiya holatlari
enum AuthStatus {
  /// Boshlang'ich holat - hali tekshirilmagan
  initial,
  
  /// Tekshirilmoqda (loading)
  loading,
  
  /// Autentifikatsiya qilingan
  authenticated,
  
  /// Autentifikatsiya qilinmagan
  unauthenticated,
  
  /// Xatolik yuz berdi
  error,
}

class AuthProvider extends ChangeNotifier {
  // -------------------------------------------------------------------------
  // DEPENDENCIES
  // -------------------------------------------------------------------------
  
  AuthApiService? _authService;
  TokenService? _tokenService;

  // -------------------------------------------------------------------------
  // STATE
  // -------------------------------------------------------------------------
  
  /// Joriy autentifikatsiya holati
  AuthStatus _status = AuthStatus.initial;
  AuthStatus get status => _status;

  /// Joriy foydalanuvchi
  UserModel? _user;
  UserModel? get user => _user;

  /// Xatolik xabari
  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  /// Joriy token
  TokenModel? _token;
  TokenModel? get token => _token;

  // -------------------------------------------------------------------------
  // COMPUTED PROPERTIES
  // -------------------------------------------------------------------------

  /// Loading holatida bo'lsa true
  bool get isLoading => _status == AuthStatus.loading;

  /// Foydalanuvchi tizimga kirganmi
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  /// Xatolik bormi
  bool get hasError => _status == AuthStatus.error;

  // -------------------------------------------------------------------------
  // INITIALIZATION
  // -------------------------------------------------------------------------

  /// Provider'ni ishga tushirish
  /// 
  /// Ilova ochilganda chaqiriladi.
  /// Saqlangan tokenlarni tekshiradi va muvofiq holatni o'rnatadi.
  /// 
  /// ```dart
  /// void initState() {
  ///   super.initState();
  ///   context.read<AuthProvider>().initialize();
  /// }
  /// ```
  Future<void> initialize() async {
    _status = AuthStatus.loading;
    notifyListeners();

    try {
      // Servislarni yaratish
      _authService = await AuthApiService.getInstance();
      _tokenService = await TokenService.getInstance();

      // Saqlangan tokenni tekshirish
      final savedToken = await _tokenService!.getTokens();
      
      if (savedToken != null) {
        // Token mavjud - tekshirish
        if (savedToken.isExpired) {
          // Access token muddati tugagan - yangilashga urinish
          await _tryRefreshToken();
        } else {
          // Token yaroqli
          _token = savedToken;
          _user = await _authService!.getCurrentUser();
          _status = AuthStatus.authenticated;
        }
      } else {
        // Token yo'q - foydalanuvchi kirishi kerak
        _status = AuthStatus.unauthenticated;
      }
    } catch (e) {
      _status = AuthStatus.unauthenticated;
      _errorMessage = e.toString();
    }

    notifyListeners();
  }

  // -------------------------------------------------------------------------
  // LOGIN
  // -------------------------------------------------------------------------

  /// Tizimga kirish
  /// 
  /// [email] - Email manzili
  /// [password] - Parol
  /// 
  /// Muvaffaqiyatli bo'lsa true qaytaradi
  /// 
  /// ```dart
  /// final success = await auth.login(email, password);
  /// if (success) {
  ///   Navigator.pushReplacementNamed(context, '/home');
  /// } else {
  ///   showError(auth.errorMessage);
  /// }
  /// ```
  Future<bool> login(String email, String password) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      // Servislarni yaratish (agar hali yaratilmagan bo'lsa)
      _authService ??= await AuthApiService.getInstance();
      _tokenService ??= await TokenService.getInstance();

      // Login so'rovi
      final token = await _authService!.login(email, password);
      
      // Tokenni saqlash
      await _tokenService!.saveTokens(token);
      
      // Holatni yangilash
      _token = token;
      _user = await _authService!.getCurrentUser();
      _status = AuthStatus.authenticated;
      
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.message;
      notifyListeners();
      return false;
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = 'Kutilmagan xatolik yuz berdi';
      notifyListeners();
      return false;
    }
  }

  // -------------------------------------------------------------------------
  // REGISTER
  // -------------------------------------------------------------------------

  /// Ro'yxatdan o'tish
  /// 
  /// [email] - Email manzili
  /// [password] - Parol
  /// 
  /// Muvaffaqiyatli bo'lsa true qaytaradi
  Future<bool> register(String email, String password) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _authService ??= await AuthApiService.getInstance();
      _tokenService ??= await TokenService.getInstance();

      // Register so'rovi
      final token = await _authService!.register(email, password);
      
      // Tokenni saqlash
      await _tokenService!.saveTokens(token);
      
      // Holatni yangilash
      _token = token;
      _user = await _authService!.getCurrentUser();
      _status = AuthStatus.authenticated;
      
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.message;
      notifyListeners();
      return false;
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = 'Kutilmagan xatolik yuz berdi';
      notifyListeners();
      return false;
    }
  }

  // -------------------------------------------------------------------------
  // LOGOUT
  // -------------------------------------------------------------------------

  /// Tizimdan chiqish
  Future<void> logout() async {
    _status = AuthStatus.loading;
    notifyListeners();

    try {
      await _authService?.logout();
    } catch (e) {
      // Logout xatoligini e'tiborsiz qoldiramiz
      // Chunki local tokenlarni baribir o'chiramiz
    }

    // Holatni tozalash
    _token = null;
    _user = null;
    _errorMessage = null;
    _status = AuthStatus.unauthenticated;
    
    notifyListeners();
  }

  // -------------------------------------------------------------------------
  // TOKEN YANGILASH
  // -------------------------------------------------------------------------

  /// Access tokenni yangilashga urinish
  Future<void> _tryRefreshToken() async {
    try {
      // Refresh token yaroqlimi tekshirish
      final isValid = await _tokenService!.isRefreshTokenValid();
      
      if (!isValid) {
        // Refresh token ham yaroqsiz - qayta login kerak
        _status = AuthStatus.unauthenticated;
        return;
      }

      // Yangi token olish
      final newToken = await _authService!.refreshToken();
      await _tokenService!.saveTokens(newToken);
      
      _token = newToken;
      _user = await _authService!.getCurrentUser();
      _status = AuthStatus.authenticated;
    } catch (e) {
      // Yangilash muvaffaqiyatsiz - qayta login kerak
      await _tokenService!.clearTokens();
      _status = AuthStatus.unauthenticated;
    }
  }

  /// Access tokenni yangilash (public)
  /// 
  /// Token muddati tugaganda chaqiriladi
  Future<bool> refreshToken() async {
    try {
      await _tryRefreshToken();
      return _status == AuthStatus.authenticated;
    } catch (e) {
      return false;
    }
  }

  // -------------------------------------------------------------------------
  // YORDAMCHI METODLAR
  // -------------------------------------------------------------------------

  /// Xatolikni tozalash
  void clearError() {
    _errorMessage = null;
    if (_status == AuthStatus.error) {
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }
}
