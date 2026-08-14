import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../theme/neo_brutalism.dart';
import '../widgets/neo_widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  bool _isLoginMode = true;
  bool _isLoading = false;

  Future<void> _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showMessage('Isi email dan password terlebih dahulu!');
      return;
    }

    setState(() => _isLoading = true);

    try {
      await Supabase.instance.client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/main');
    } on AuthException catch (e) {
      _showMessage(_mapSupabaseError(e.message));
    } catch (e) {
      _showMessage('Login gagal: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleRegister() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      _showMessage('Isi semua data registrasi dengan benar!');
      return;
    }

    if (password != confirmPassword) {
      _showMessage('Password dan konfirmasi password tidak cocok!');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await Supabase.instance.client.auth.signUp(
        email: email,
        password: password,
        data: {'full_name': name},
      );

      if (response.user == null) {
        _showMessage('Registrasi gagal. Silakan coba lagi.');
        return;
      }

      if (!mounted) return;
      _showMessage('Registrasi berhasil! Silakan login.');
      setState(() {
        _isLoginMode = true;
        _nameController.clear();
        _confirmPasswordController.clear();
      });
    } on AuthException catch (e) {
      _showMessage(_mapSupabaseError(e.message));
    } catch (e) {
      _showMessage('Registrasi gagal: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleGoogleLogin() async {
    setState(() => _isLoading = true);

    try {
      final GoogleSignIn googleSignIn = GoogleSignIn(
        clientId: 'YOUR_GOOGLE_CLIENT_ID.apps.googleusercontent.com',
      );

      final googleUser = await googleSignIn.signIn();
      if (googleUser == null) {
        _showMessage('Login Google dibatalkan.');
        return;
      }

      final googleAuth = await googleUser.authentication;
      final accessToken = googleAuth.accessToken;
      final idToken = googleAuth.idToken;

      if (accessToken == null || idToken == null) {
        _showMessage('Gagal mendapatkan token Google.');
        return;
      }

      await Supabase.instance.client.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: accessToken,
      );

      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/main');
    } on AuthException catch (e) {
      _showMessage(_mapSupabaseError(e.message));
    } catch (e) {
      _showMessage('Login Google gagal: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }


  String _mapSupabaseError(String message) {
    final lower = message.toLowerCase();

    if (lower.contains('invalid login credentials')) {
      return 'Email atau password salah.';
    }
    if (lower.contains('user already registered') || lower.contains('already registered')) {
      return 'Email ini sudah terdaftar.';
    }
    if (lower.contains('password')) {
      return 'Password terlalu lemah atau tidak valid.';
    }
    if (lower.contains('email')) {
      return 'Format email tidak valid.';
    }

    return message.isEmpty ? 'Terjadi kesalahan autentikasi.' : message;
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeoColors.background,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 420),
            padding: const EdgeInsets.all(28.0),
            decoration: NeoBoxDecoration(
              color: NeoColors.white,
              borderRadius: 12,
              shadowOffset: const Offset(6, 6),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Text(
                    _isLoginMode ? 'LOGIN WISHLIST' : 'REGISTRASI',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                if (!_isLoginMode) ...[
                  NeoTextField(
                    controller: _nameController,
                    label: 'Nama Lengkap',
                    hint: 'Masukkan nama Anda',
                    icon: Icons.badge_outlined,
                  ),
                  const SizedBox(height: 16),
                ],
                NeoTextField(
                  controller: _emailController,
                  label: 'Email',
                  hint: 'contoh@email.com',
                  icon: Icons.email_outlined,
                ),
                const SizedBox(height: 16),
                NeoTextField(
                  controller: _passwordController,
                  label: 'Password',
                  hint: '••••••••',
                  isPassword: true,
                  icon: Icons.lock_outline,
                ),
                if (!_isLoginMode) ...[
                  const SizedBox(height: 16),
                  NeoTextField(
                    controller: _confirmPasswordController,
                    label: 'Konfirmasi Password',
                    hint: 'Ulangi password',
                    isPassword: true,
                    icon: Icons.lock_reset_outlined,
                  ),
                ],
                const SizedBox(height: 28),
                NeoButton(
                  text: _isLoading ? (_isLoginMode ? 'MEMERIKSA...' : 'Mendaftarkan...') : (_isLoginMode ? 'MASUK' : 'DAFTAR'),
                  color: NeoColors.secondary,
                  textColor: NeoColors.white,
                  icon: Icons.arrow_forward,
                  onPressed: _isLoading ? () {} : (_isLoginMode ? _handleLogin : _handleRegister),
                ),
                const SizedBox(height: 18),
                if (_isLoginMode) ...[
                  NeoButton(
                    text: _isLoading ? 'Memproses...' : 'MASUK DENGAN GOOGLE',
                    color: NeoColors.white,
                    textColor: NeoColors.black,
                    icon: Icons.mail_outline,
                    onPressed: _isLoading ? () {} : _handleGoogleLogin,
                  ),
                  const SizedBox(height: 18),
                ],
                TextButton(
                  onPressed: _isLoading
                      ? null
                      : () {
                          setState(() {
                            _isLoginMode = !_isLoginMode;
                            _passwordController.clear();
                            _confirmPasswordController.clear();
                          });
                        },
                  child: Text(
                    _isLoginMode ? 'Belum punya akun? Daftar sekarang' : 'Sudah punya akun? Masuk',
                    style: const TextStyle(
                      color: NeoColors.black,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
