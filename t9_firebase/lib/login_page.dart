import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool isRegister = false;
  bool isLoading = false;
  bool showPassword = false;
  bool showConfirmPassword = false;

  // Validasi format email
  bool isValidEmail(String email) {
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

    return emailRegex.hasMatch(email);
  }

  // Pesan kesalahan dari Firebase
  String getErrorMessage(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'Email sudah digunakan. Gunakan email lain.';

      case 'weak-password':
        return 'Password terlalu lemah.';

      case 'invalid-email':
        return 'Format email tidak valid.';

      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau password salah.';

      case 'user-disabled':
        return 'Akun telah dinonaktifkan.';

      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi nanti.';

      case 'network-request-failed':
        return 'Koneksi internet bermasalah.';

      case 'operation-not-allowed':
        return 'Email/Password belum diaktifkan di Firebase.';

      default:
        return 'Terjadi kesalahan. Silakan coba kembali.';
    }
  }

  // Proses Login dan Register
  Future<void> submitForm() async {
    // Memeriksa semua validasi input
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      if (isRegister) {
        // Proses Register
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
      } else {
        // Proses Login
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
      }

      // Login/Register berhasil.
      // main.dart akan otomatis membuka HomePage.
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(getErrorMessage(e.code)),
          backgroundColor: Colors.red,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Terjadi kesalahan pada aplikasi.'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // Menghapus controller setelah halaman ditutup
  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],

      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),

          child: Card(
            elevation: 4,

            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),

            child: Padding(
              padding: const EdgeInsets.all(24),

              child: Form(
                key: _formKey,

                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Icon aplikasi
                    const Icon(
                      Icons.lock_person,
                      size: 70,
                      color: Colors.deepPurple,
                    ),

                    const SizedBox(height: 16),

                    // Judul
                    Text(
                      isRegister ? 'Register' : 'Login',

                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      isRegister
                          ? 'Silakan buat akun baru'
                          : 'Silakan login ke akun Anda',

                      style: const TextStyle(color: Colors.grey),
                    ),

                    const SizedBox(height: 28),

                    // INPUT EMAIL
                    TextFormField(
                      controller: _emailController,

                      keyboardType: TextInputType.emailAddress,

                      decoration: const InputDecoration(
                        labelText: 'Email',
                        hintText: 'contoh@gmail.com',
                        prefixIcon: Icon(Icons.email),
                        border: OutlineInputBorder(),
                      ),

                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Email wajib diisi';
                        }

                        if (!isValidEmail(value.trim())) {
                          return 'Masukkan format email yang valid';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 18),

                    // INPUT PASSWORD
                    TextFormField(
                      controller: _passwordController,

                      obscureText: !showPassword,

                      decoration: InputDecoration(
                        labelText: 'Password',
                        prefixIcon: const Icon(Icons.lock),

                        suffixIcon: IconButton(
                          icon: Icon(
                            showPassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),

                          onPressed: () {
                            setState(() {
                              showPassword = !showPassword;
                            });
                          },
                        ),

                        border: const OutlineInputBorder(),
                      ),

                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Password wajib diisi';
                        }

                        if (value.length < 6) {
                          return 'Password minimal 6 karakter';
                        }

                        return null;
                      },
                    ),

                    // KONFIRMASI PASSWORD
                    if (isRegister) ...[
                      const SizedBox(height: 18),

                      TextFormField(
                        controller: _confirmPasswordController,

                        obscureText: !showConfirmPassword,

                        decoration: InputDecoration(
                          labelText: 'Konfirmasi Password',
                          prefixIcon: const Icon(Icons.lock_outline),

                          suffixIcon: IconButton(
                            icon: Icon(
                              showConfirmPassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),

                            onPressed: () {
                              setState(() {
                                showConfirmPassword = !showConfirmPassword;
                              });
                            },
                          ),

                          border: const OutlineInputBorder(),
                        ),

                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Konfirmasi password wajib diisi';
                          }

                          if (value != _passwordController.text) {
                            return 'Password tidak sama';
                          }

                          return null;
                        },
                      ),
                    ],

                    const SizedBox(height: 28),

                    // TOMBOL LOGIN / REGISTER
                    SizedBox(
                      width: double.infinity,
                      height: 50,

                      child: ElevatedButton(
                        onPressed: isLoading ? null : submitForm,

                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurple,
                          foregroundColor: Colors.white,

                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),

                        child: isLoading
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                isRegister ? 'REGISTER' : 'LOGIN',

                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // PINDAH LOGIN / REGISTER
                    TextButton(
                      onPressed: isLoading
                          ? null
                          : () {
                              setState(() {
                                isRegister = !isRegister;

                                _formKey.currentState?.reset();

                                _emailController.clear();
                                _passwordController.clear();
                                _confirmPasswordController.clear();

                                showPassword = false;
                                showConfirmPassword = false;
                              });
                            },

                      child: Text(
                        isRegister
                            ? 'Sudah punya akun? Login'
                            : 'Belum punya akun? Register',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
