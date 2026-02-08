
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shoes_app/component/component_screen_app.dart';
import 'package:shoes_app/component/mikrob.dart';
import '../core/providers/auth_provider.dart';
import '../core/providers/locale_provider.dart';
import 'log_in.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) return context.read<LocaleProvider>().translate('enter_email_error');
    if (!RegExp(r"^[a-zA-Z]{3,21}@gmail\.com$").hasMatch(value)) {
      return context.read<LocaleProvider>().translate('email_format_error');
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return context.read<LocaleProvider>().translate('enter_password_error');
    if (!RegExp(r'^(?=.*[!@#$%^&*~])[A-Za-z\d!@#$%^&*~]{8,}$').hasMatch(value)) {
      return context.read<LocaleProvider>().translate('password_format_error');
    }
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) return context.read<LocaleProvider>().translate('enter_confirm_password_error');
    if (value != _passwordController.text) return context.read<LocaleProvider>().translate('passwords_not_match');
    return null;
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.read<LocaleProvider>().translate('passwords_not_match'), style: h3), backgroundColor: Colors.black),
      );
      return;
    }

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.register(
      _emailController.text.trim(),
      _passwordController.text,
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.read<LocaleProvider>().translate('register_success'), style: h3), backgroundColor: Colors.green),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authProvider.errorMessage ?? context.read<LocaleProvider>().translate('error_occurred'), style: h3),
          backgroundColor: Colors.black,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          _buildBackgroundDecoration(),
          Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
              child: _buildRegisterForm(),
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
            decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.black),
            child: Image.asset("assets/logo/logo-2.jpg", height: 100, width: 200, fit: BoxFit.cover),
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
            decoration: const BoxDecoration(color: Colors.black, shape: BoxShape.circle),
            child: Text(context.watch<LocaleProvider>().translate('register_title'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          ),
        ),
      ],
    );
  }

  Widget _buildRegisterForm() {
    return Consumer<AuthProvider>(
      builder: (context, auth, child) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Sized(height: 10),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _emailController,
                      autofocus: true,
                      cursorColor: Colors.black,
                      keyboardType: TextInputType.emailAddress,
                      enabled: !auth.isLoading,
                      decoration: InputDecoration(
                        labelText: context.watch<LocaleProvider>().translate('email_label'),
                        labelStyle: labelStyle,
                        prefixIcon: const Icon(Icons.email_outlined),
                        enabledBorder: OutlineInputBorder(borderRadius: border, borderSide: borderSide),
                        focusedBorder: OutlineInputBorder(borderRadius: border, borderSide: borderSide),
                        errorBorder: OutlineInputBorder(borderRadius: border, borderSide: const BorderSide(color: Colors.red, width: 1)),
                        focusedErrorBorder: OutlineInputBorder(borderRadius: border, borderSide: const BorderSide(color: Colors.red, width: 2)),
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
                          icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility),
                          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                        ),
                        enabledBorder: OutlineInputBorder(borderRadius: border, borderSide: borderSide),
                        focusedBorder: OutlineInputBorder(borderRadius: border, borderSide: borderSide),
                        errorBorder: OutlineInputBorder(borderRadius: border, borderSide: const BorderSide(color: Colors.red, width: 1)),
                        focusedErrorBorder: OutlineInputBorder(borderRadius: border, borderSide: const BorderSide(color: Colors.red, width: 2)),
                      ),
                      validator: _validatePassword,
                    ),
                    const Sized(height: 20),
                    TextFormField(
                      controller: _confirmPasswordController,
                      cursorColor: Colors.black,
                      obscureText: _obscureConfirmPassword,
                      enabled: !auth.isLoading,
                      decoration: InputDecoration(
                        labelText: context.watch<LocaleProvider>().translate('confirm_password_label'),
                        labelStyle: labelStyle,
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(_obscureConfirmPassword ? Icons.visibility_off : Icons.visibility),
                          onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                        ),
                        enabledBorder: OutlineInputBorder(borderRadius: border, borderSide: borderSide),
                        focusedBorder: OutlineInputBorder(borderRadius: border, borderSide: borderSide),
                        errorBorder: OutlineInputBorder(borderRadius: border, borderSide: const BorderSide(color: Colors.red, width: 1)),
                        focusedErrorBorder: OutlineInputBorder(borderRadius: border, borderSide: const BorderSide(color: Colors.red, width: 2)),
                      ),
                      validator: _validateConfirmPassword,
                    ),
                    const Sized(height: 40),
                    SizedBox(
                      width: 180,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          shape: RoundedRectangleBorder(borderRadius: border),
                        ),
                        onPressed: auth.isLoading ? null : _handleRegister,
                        child: auth.isLoading
                            ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : Text(context.watch<LocaleProvider>().translate('register_title'), style: h2),
                      ),
                    ),
                    const Sized(height: 15),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(context.watch<LocaleProvider>().translate('have_account'), style: h3),
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(
                            context.watch<LocaleProvider>().translate('login_title'),
                            style: h3.copyWith(fontWeight: FontWeight.bold, decoration: TextDecoration.underline),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
