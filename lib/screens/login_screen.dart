
import 'package:flutter/material.dart';

import '../data/db.dart';
import '../utils.dart';
import 'home_screen.dart';
import 'reset_password_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _user = TextEditingController();
  final _pass = TextEditingController();

  bool _sembunyi = true;
  bool _proses = false;
  String? _error;

  static const Color hijau = Color(0xFF075B35);
  static const Color emas = Color(0xFFD6B638);

  @override
  void dispose() {
    _user.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _masuk() async {
    if (_proses || !_form.currentState!.validate()) {
      return;
    }

    setState(() {
      _proses = true;
      _error = null;
    });

    try {
      final berhasil = await Db.instance.login(
        _user.text.trim(),
        _pass.text,
      );

      if (!mounted) return;

      if (berhasil) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const HomeScreen(),
          ),
        );
      } else {
        setState(() {
          _proses = false;
          _error = 'Username atau password salah';
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _proses = false;
        _error = 'Terjadi kesalahan. Silakan coba lagi.';
      });
    }
  }

  void _bukaResetPassword() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ResetPasswordScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F0),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 28,
              vertical: 24,
            ),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 12),

                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: emas,
                          width: 2,
                        ),
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/logo_maarif.jpg',
                          width: 145,
                          height: 145,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return const SizedBox(
                              width: 145,
                              height: 145,
                              child: Icon(
                                Icons.menu_book_rounded,
                                size: 75,
                                color: hijau,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  const Text(
                    'SIMAHFAL',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                      color: hijau,
                    ),
                  ),

                  const Text(
                    "AL MA'ARIF",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 3,
                      color: hijau,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Container(
                    width: 100,
                    height: 3,
                    margin: const EdgeInsets.symmetric(horizontal: 95),
                    color: emas,
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Sistem Informasi Hafalan Santri',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.black87,
                    ),
                  ),

                  const SizedBox(height: 38),

                  const Text(
                    'Selamat Datang',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: hijau,
                    ),
                  ),

                  const SizedBox(height: 6),

                  const Text(
                    'Silakan masuk untuk melanjutkan',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.black54,
                    ),
                  ),

                  const SizedBox(height: 25),

                  TextFormField(
                    controller: _user,
                    decoration: InputDecoration(
                      labelText: 'Username',
                      prefixIcon: const Icon(
                        Icons.person_outline,
                        color: hijau,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: hijau,
                          width: 2,
                        ),
                      ),
                    ),
                    textInputAction: TextInputAction.next,
                    autocorrect: false,
                    validator: (v) => wajib(v, 'Username'),
                  ),

                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _pass,
                    obscureText: _sembunyi,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(
                        Icons.lock_outline,
                        color: hijau,
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _sembunyi
                              ? Icons.visibility
                              : Icons.visibility_off,
                          color: hijau,
                        ),
                        onPressed: () {
                          setState(() {
                            _sembunyi = !_sembunyi;
                          });
                        },
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: hijau,
                          width: 2,
                        ),
                      ),
                    ),
                    onFieldSubmitted: (_) => _masuk(),
                    validator: (v) => wajib(v, 'Password'),
                  ),

                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ],

                  const SizedBox(height: 25),

                  SizedBox(
                    height: 52,
                    child: FilledButton(
                      onPressed: _proses ? null : _masuk,
                      style: FilledButton.styleFrom(
                        backgroundColor: hijau,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: const BorderSide(
                            color: emas,
                            width: 1.5,
                          ),
                        ),
                      ),
                      child: _proses
                          ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                          : const Text(
                        'MASUK',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  TextButton(
                    onPressed: _proses ? null : _bukaResetPassword,
                    child: const Text(
                      'Lupa Username/Password?',
                      style: TextStyle(
                        color: hijau,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  const Text(
                    'PONDOK PESANTREN AL-MA’ARIF JAMBI',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1,
                      color: hijau,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
