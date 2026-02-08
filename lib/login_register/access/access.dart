import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/providers/auth_provider.dart';

/// ===========================================================================
/// ACCESS (SPLASH SCREEN)
/// ===========================================================================
/// Ilovaning boshlang'ich ekrani.
/// Token mavjudligini tekshiradi va tegishli sahifaga yo'naltiradi.
/// 
/// Logika:
/// 1. Ilova ochilganda bu ekran ko'rsatiladi
/// 2. AuthProvider.initialize() chaqiriladi
/// 3. Agar token yaroqli bo'lsa -> /home
/// 4. Agar token yo'q/yaroqsiz bo'lsa -> /access (login/register tanlash)
/// ===========================================================================

class Access extends StatefulWidget {
  const Access({super.key});

  @override
  State<Access> createState() => _AccessState();
}

class _AccessState extends State<Access> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAuthAndNavigate();
    });
  }

  /// Autentifikatsiyani tekshirish va tegishli sahifaga o'tish
  Future<void> _checkAuthAndNavigate() async {
    final authProvider = context.read<AuthProvider>();
    
    // AuthProvider ni initialize qilish va minimum vaqt kutish (parallel)
    await Future.wait([
      authProvider.initialize(),
      Future.delayed(const Duration(seconds: 2)),
    ]);

    if (!mounted) return;

    // Auth holatiga qarab navigatsiya
    if (authProvider.isAuthenticated) {
      // Token yaroqli - to'g'ridan-to'g'ri asosiy ekranga
      context.go('/home');
    } else {
      // Token yo'q yoki yaroqsiz - login/register ekraniga
      context.go('/access');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.black,
              Colors.white,
              Colors.black,
            ],
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Nike logotipi
              Image.asset(
                "assets/logo/nike.png",
                width: 150,
                height: 150,
              ),
              const SizedBox(height: 30),
              // Loading indikatori
              const CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
