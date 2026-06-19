import 'package:flutter/material.dart';
import 'package:registration_app/dummy_dashboard.dart';
import 'package:registration_app/registration_page.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:async';

// ---- Modern color palette: white + light purple (matches DummyDashboard / RackDetailPage) ----
class _Palette {
  static const Color pageBg = Color(0xFFF8F6FD); // near-white lavender wash
  static const Color cardBg = Colors.white;
  static const Color primary = Color(0xFF7C5CFC); // vivid violet
  static const Color primaryDark = Color(0xFF5B3FE0); // deeper violet
  static const Color border = Color(0xFFE4DEFB); // pale purple border
  static const Color heading = Color(0xFF332B52); // deep plum for contrast text
  static const Color mutedText = Color(0xFFA79CC7);
  static const Color disabled = Color(0xFFD9D2EF);
  static const Color errorBg = Color(0xFFFDEEF1);
  static const Color errorBorder = Color(0xFFF3B9C6);
  static const Color errorText = Color(0xFFC23A5E);
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State createState() {
    return _LoginMaterialPage();
  }
}

class _LoginMaterialPage extends State<LoginPage> {
  final TextEditingController textEditingController = TextEditingController();
  final TextEditingController passwordEditingController = TextEditingController();
  bool isObscured = true;
  bool _isLockedOut = false;
  int _secondsRemaining = 0;
  Timer? _lockoutTimer;

  Future<void> sendLogInRequest(String name, String password) async {
    final url = Uri.parse('http://localhost:8000/api/login');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'password': password,
        }),
      );

      final Map<String, dynamic> responseData = jsonDecode(response.body);
      if (response.statusCode == 200) {
        String fetchname = responseData['username'];
        print('Login verified');
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => DummyDashboard(username: fetchname),
            ),
          );
        }
      } else if (response.statusCode == 403) {
        String errorMessage = responseData['detail'] ?? 'Account temporarily locked.';
        _showErrorDialog(errorMessage);
        _startCountdown(300);
      } else if (response.statusCode == 401) {
        String errorMessage = responseData['detail'] ?? 'Invalid username or password';
        _showErrorDialog(errorMessage);
      } else {
        _showErrorDialog('An unexpected server error occurred.');
      }
    } catch (e) {
      print(e);
      _showErrorDialog('Cannot reach the backend server. Is it running?');
    }
  }

  void _startCountdown(int seconds) {
    _lockoutTimer?.cancel();
    setState(() {
      _isLockedOut = true;
      _secondsRemaining = seconds;
    });
    _lockoutTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        if (_secondsRemaining > 1) {
          _secondsRemaining--;
        } else {
          _isLockedOut = false;
          _lockoutTimer?.cancel();
        }
      });
    });
  }

  void _showErrorDialog(String message) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Login Notice',
          style: TextStyle(color: _Palette.heading, fontWeight: FontWeight.w700),
        ),
        content: Text(message, style: const TextStyle(color: _Palette.heading)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK', style: TextStyle(color: _Palette.primary, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _lockoutTimer?.cancel();
    textEditingController.dispose();
    passwordEditingController.dispose();
    super.dispose();
  }

  InputDecoration _fieldDecoration({required String hintText, Widget? suffixIcon}) {
    OutlineInputBorder borderStyle(Color color, double width) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: color, width: width),
        );

    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(color: _Palette.mutedText.withOpacity(0.8)),
      filled: true,
      fillColor: _isLockedOut ? _Palette.pageBg : const Color(0xFFFBFAFE),
      enabledBorder: borderStyle(_Palette.border, 1.2),
      focusedBorder: borderStyle(_Palette.primary, 1.6),
      disabledBorder: borderStyle(_Palette.border, 1.2),
      suffixIcon: suffixIcon,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _Palette.pageBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 1,
        shadowColor: _Palette.primary.withOpacity(0.08),
        centerTitle: true,
        title: const Text(
          'Login Page',
          style: TextStyle(
            color: _Palette.heading,
            fontWeight: FontWeight.w700,
            fontSize: 18,
            letterSpacing: 0.2,
          ),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Container(
            padding: const EdgeInsets.all(32.0),
            constraints: const BoxConstraints(maxWidth: 440),
            decoration: BoxDecoration(
              color: _Palette.cardBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _Palette.border, width: 1.4),
              boxShadow: [
                BoxShadow(
                  color: _Palette.primary.withOpacity(0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Circular icon badge, matching style used on the rack detail page
                Container(
                  width: 56,
                  height: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _Palette.primary.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.lock_outline_rounded, color: _Palette.primaryDark, size: 26),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Welcome back',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _Palette.heading),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  'Sign in to manage your server racks',
                  style: TextStyle(fontSize: 13, color: _Palette.mutedText),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),

                if (_isLockedOut)
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: _Palette.errorBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _Palette.errorBorder),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.lock_clock_rounded, color: _Palette.errorText, size: 20),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            'Locked out! Cooldown: ${_secondsRemaining ~/ 60}:${(_secondsRemaining % 60).toString().padLeft(2, '0')}',
                            style: const TextStyle(
                              color: _Palette.errorText,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),

                TextField(
                  controller: textEditingController,
                  enabled: !_isLockedOut,
                  style: const TextStyle(color: _Palette.heading),
                  decoration: _fieldDecoration(hintText: 'Enter your Name'),
                ),
                const SizedBox(height: 16),

                TextField(
                  controller: passwordEditingController,
                  obscureText: isObscured,
                  enabled: !_isLockedOut,
                  style: const TextStyle(color: _Palette.heading),
                  decoration: _fieldDecoration(
                    hintText: 'Enter your Password',
                    suffixIcon: IconButton(
                      onPressed: _isLockedOut
                          ? null
                          : () {
                              setState(() {
                                isObscured = !isObscured;
                              });
                            },
                      icon: Icon(
                        isObscured ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                        color: _Palette.mutedText,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isLockedOut ? _Palette.disabled : _Palette.primary,
                      disabledBackgroundColor: _Palette.disabled,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 16.0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: _isLockedOut
                        ? null
                        : () {
                            String name = textEditingController.text.trim();
                            String password = passwordEditingController.text.trim();

                            if (name.isEmpty || password.isEmpty) {
                              _showErrorDialog('Please fill in all the details before logging in.');
                              return;
                            }
                            sendLogInRequest(name, password);
                          },
                    child: const Text(
                      'Login',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),

                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('New to this app?', style: TextStyle(color: _Palette.mutedText, fontSize: 14)),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const RegistrationPage()));
                      },
                      child: const Text(
                        'Register',
                        style: TextStyle(color: _Palette.primaryDark, fontWeight: FontWeight.w700),
                      ),
                    )
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}