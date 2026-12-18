
import 'package:flutter/material.dart';

import '../data/db.dart';

const Color warnaHijauReset = Color(0xFF075B35);
const Color warnaEmasReset = Color(0xFFD6B638);

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _kode = TextEditingController();
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _konfirmasi = TextEditingController();

  bool _sembunyi = true;
  bool _loading = false;

  @override
  void dispose() {
    _kode.dispose();
    _username.dispose();
    _password.dispose();
    _konfirmasi.dispose();
    super.dispose();
  }

  Future<void> _resetAkun() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      final berhasil = await Db.instance.resetAdminAccount(
        kodePemulihan: _kode.text.trim(),
        usernameBaru: _username.text.trim(),
        passwordBaru: _password.text,
      );

      if (!mounted) return;

      setState(() => _loading = false);

      if (berhasil) {
        await showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Reset Berhasil'),
            content: const Text(
              'Username dan password berhasil diubah. '
                  'Silakan login kembali.',
            ),
            actions: [
              FilledButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  Navigator.pop(context);
                },
                child: const Text('Kembali ke Login'),
              ),
            ],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Kode pemulihan salah!'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() => _loading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mereset akun: $e')),
      );
    }
  }

  InputDecoration _dekorasi(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: warnaHijauReset),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: warnaHijauReset,
          width: 2,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F0),
      appBar: AppBar(
        title: const Text('Reset Akun Admin'),
        backgroundColor: warnaHijauReset,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.lock_reset,
                    size: 75,
                    color: warnaHijauReset,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Reset Username dan Password',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: warnaHijauReset,
                    ),
                  ),
                  const SizedBox(height: 25),

                  TextFormField(
                    controller: _kode,
                    decoration: _dekorasi(
                      'Kode Pemulihan',
                      Icons.vpn_key,
                    ),
                    validator: (v) =>
                    v == null || v.trim().isEmpty
                        ? 'Kode pemulihan wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _username,
                    decoration: _dekorasi(
                      'Username Baru',
                      Icons.person,
                    ),
                    validator: (v) {
                      if (v == null || v.trim().length < 4) {
                        return 'Username minimal 4 karakter';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _password,
                    obscureText: _sembunyi,
                    decoration: _dekorasi(
                      'Password Baru',
                      Icons.lock,
                    ).copyWith(
                      suffixIcon: IconButton(
                        icon: Icon(
                          _sembunyi
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                        onPressed: () {
                          setState(() {
                            _sembunyi = !_sembunyi;
                          });
                        },
                      ),
                    ),
                    validator: (v) {
                      if (v == null || v.length < 6) {
                        return 'Password minimal 6 karakter';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _konfirmasi,
                    obscureText: _sembunyi,
                    decoration: _dekorasi(
                      'Konfirmasi Password',
                      Icons.lock_outline,
                    ),
                    validator: (v) {
                      if (v != _password.text) {
                        return 'Password tidak sama';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 25),

                  SizedBox(
                    height: 50,
                    child: FilledButton(
                      onPressed: _loading ? null : _resetAkun,
                      style: FilledButton.styleFrom(
                        backgroundColor: warnaHijauReset,
                        foregroundColor: Colors.white,
                      ),
                      child: _loading
                          ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                          : const Text(
                        'RESET AKUN',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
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
