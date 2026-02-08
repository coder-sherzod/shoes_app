import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart'; // GoRouter qo'shish
import 'package:provider/provider.dart';
import 'package:shoes_app/component/component_screen_app.dart';
import '../core/providers/auth_provider.dart';
import 'package:shoes_app/component/mikrob.dart';
import 'package:shoes_app/core/providers/locale_provider.dart';
// import '../screen_page/screen_page.dart'; // Eski importni o'chirish

/// ===========================================================================
/// LOGIN SAHIFASI
/// ===========================================================================

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // -------------------------------------------------------------------------
  // CONTROLLERS & FORM
  // -------------------------------------------------------------------------
  
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  
  /// Parolni ko'rsatish/yashirish
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // -------------------------------------------------------------------------
  // VALIDATSIYA
  // -------------------------------------------------------------------------

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return context.read<LocaleProvider>().translate('enter_email_error');
    }
    if (!RegExp(r"^[a-zA-Z]{3,21}@gmail\.com$").hasMatch(value)) {
      return context.read<LocaleProvider>().translate('email_format_error');
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return context.read<LocaleProvider>().translate('enter_password_error');
    }
    if (!RegExp(r'^(?=.*[!@#$%^&*~])[A-Za-z\d!@#$%^&*~]{8,}$').hasMatch(value)) {
      return context.read<LocaleProvider>().translate('password_format_error');
    }
    return null;
  }

  // -------------------------------------------------------------------------
  // LOGIN LOGIKASI
  // -------------------------------------------------------------------------

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    final localeProvider = context.read<LocaleProvider>();
    final success = await authProvider.login(
      _emailController.text.trim(),
      _passwordController.text,
    );

    if (!mounted) return;

    if (success) {
      // GoRouter orqali o'tish
      context.go('/home');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            authProvider.errorMessage ?? localeProvider.translate('error_occurred'),
            style: h3,
          ),
          backgroundColor: Colors.black,
        ),
      );
    }
  }

  // -------------------------------------------------------------------------
  // UI BUILD
  // -------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false, // Klaviatura chiqqanda o'lcham o'zgarmasin (background buzilmasligi uchun)
      body: Stack(
        children: [
          _buildBackgroundDecoration(),
           // Scroll qo'shamiz inputlar uchun
          Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
              child: _buildLoginForm(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackgroundDecoration() {
    return Stack(
      children: [
        Positioned(
          top: -190,
          right: -180,
          child: Container(
            alignment: const Alignment(-0.4, 0.4),
            height: 450,
            width: 450,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.black,
            ),
            child: Image.asset(
              "assets/logo/logo-2.jpg",
              height: 100,
              width: 200,
              fit: BoxFit.cover,
            ),
          ),
        ),
        Positioned(
          bottom: -150,
          left: -100,
          child: Container(
            margin: const EdgeInsets.all(10),
            alignment: const Alignment(0.2, -0.5),
            height: 250,
            width: 250,
            decoration: const BoxDecoration(
              color: Colors.black,
              shape: BoxShape.circle,
            ),
            child: Text(
              context.watch<LocaleProvider>().translate('login_title'),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoginForm() {
    return Consumer<AuthProvider>(
      builder: (context, auth, child) {
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _emailController,
                      cursorColor: Colors.black,
                      autofocus: true,
                      keyboardType: TextInputType.emailAddress,
                      enabled: !auth.isLoading,
                      decoration: InputDecoration(
                        labelText: context.watch<LocaleProvider>().translate('email_label'),
                        labelStyle: labelStyle,
                        prefixIcon: const Icon(Icons.email_outlined),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: border,
                          borderSide: borderSide,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: border,
                          borderSide: borderSide,
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: border,
                          borderSide: const BorderSide(color: Colors.red, width: 1),
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderRadius: border,
                          borderSide: const BorderSide(color: Colors.red, width: 2),
                        ),
                      ),
                      validator: _validateEmail,
                    ),
                    const Sized(height: 20),
                    TextFormField(
                      controller: _passwordController,
                      cursorColor: Colors.black,
                      obscureText: _obscurePassword,
                      enabled: !auth.isLoading,
                      decoration: InputDecoration(
                        labelText: context.watch<LocaleProvider>().translate('password_label'),
                        labelStyle: labelStyle,
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: border,
                          borderSide: borderSide,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: border,
                          borderSide: borderSide,
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: border,
                          borderSide: const BorderSide(color: Colors.red, width: 1),
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderRadius: border,
                          borderSide: const BorderSide(color: Colors.red, width: 2),
                        ),
                      ),
                      validator: _validatePassword,
                    ),
                    const Sized(height: 40),
                    SizedBox(
                      width: 180,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: border,
                          ),
                        ),
                        onPressed: auth.isLoading ? null : _handleLogin,
                        child: auth.isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(context.watch<LocaleProvider>().translate('login_title'), style: h2),
                      ),
                    ),
                    const Sized(height: 15),
                    
                    // Register & Guest Login Buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(context.watch<LocaleProvider>().translate('no_account'), style: h3),
                        TextButton(
                          onPressed: () => context.push('/register'),
                          child: Text(
                            context.watch<LocaleProvider>().translate('register_title'),
                            style: h3.copyWith(fontWeight: FontWeight.bold, decoration: TextDecoration.underline),
                          ),
                        ),
                      ],
                    ),
                    TextButton(
                      onPressed: () => context.go('/home'),
                      child: Text(
                        context.watch<LocaleProvider>().translate('guest_login'),
                        style: h3.copyWith(color: Colors.grey),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
