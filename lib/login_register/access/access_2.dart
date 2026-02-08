import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shoes_app/component/mikrob.dart';
import 'package:shoes_app/core/providers/locale_provider.dart';
import 'package:provider/provider.dart';

class Access2 extends StatefulWidget {
  const Access2({super.key});

  @override
  State<Access2> createState() => _Access2State();
}

class _Access2State extends State<Access2> {
  @override
  Widget build(BuildContext context) {
    final sizeH = MediaQuery.of(context).size.height;
    // final sizeW = MediaQuery.of(context).size.width; 

    return Scaffold(
      body: Stack(
        children: [
          // Background - oddiy oq rang yoki qora gradient
          Container(
            height: double.infinity,
            width: double.infinity,
            color: Colors.white,
          ),
          
          Column(
            children: [
              SizedBox(height: sizeH * 0.1),
              // Nike Logo
              Image.asset(
                "assets/logo/logo-nike.png",
                height: 100,
              ),
              
              // Rasm olib tashlandi
              const Spacer(),
              
              // Text va Tugmalar
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
                decoration: const BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      context.read<LocaleProvider>().translate('welcome_title'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      context.read<LocaleProvider>().translate('welcome_desc'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 30),
                    
                    // Login Button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: border,
                          ),
                        ),
                        onPressed: () {
                          context.push('/login');
                        },
                        child: Text(context.read<LocaleProvider>().translate('login_title'), style: h1),
                      ),
                    ),
                    const SizedBox(height: 15),
                    
                    // Register Button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.white),
                          shape: RoundedRectangleBorder(
                            borderRadius: border,
                          ),
                        ),
                        onPressed: () {
                          context.push('/register');
                        },
                        child: Text(context.read<LocaleProvider>().translate('register_title'), style: h2),
                      ),
                    ),
                    const SizedBox(height: 10),
                    
                    // Skip tugmasi (Guest mode)
                    TextButton(
                      onPressed: () {
                        // Mehmon sifatida kirish - /home ga yo'naltirish
                        // Lekin AuthProvider da guest logic yo'q, shunchaki o'tkazib yuboramiz
                        context.go('/home');
                      }, 
                      child: Text(
                        context.read<LocaleProvider>().translate('guest_login'),
                        style: const TextStyle(color: Colors.white54),
                      )
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
