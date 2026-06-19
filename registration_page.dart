import 'package:flutter/material.dart';
import 'package:registration_app/login_page.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

// ---- Modern color palette: white + light purple (matches the rest of the app) ----
class _Palette {
  static const Color pageBg = Color(0xFFF8F6FD); // near-white lavender wash
  static const Color cardBg = Colors.white;
  static const Color primary = Color(0xFF7C5CFC); // vivid violet
  static const Color primaryDark = Color(0xFF5B3FE0); // deeper violet
  static const Color border = Color(0xFFE4DEFB); // pale purple border
  static const Color heading = Color(0xFF332B52); // deep plum for contrast text
  static const Color mutedText = Color(0xFFA79CC7);
}

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({super.key});
  @override
  State createState() {
    return _RegistrationMaterialPage();
  }
}

class _RegistrationMaterialPage extends State<RegistrationPage> {
  final TextEditingController textEditingController = TextEditingController();
  final TextEditingController passwordEditingController = TextEditingController();
  bool isObscured = true;

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Registration Failed',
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

  InputDecoration _fieldDecoration({required String hintText, Widget? suffixIcon}) {
    OutlineInputBorder borderStyle(Color color, double width) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: color, width: width),
        );

    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(color: _Palette.mutedText.withOpacity(0.8)),
      filled: true,
      fillColor: const Color(0xFFFBFAFE),
      enabledBorder: borderStyle(_Palette.border, 1.2),
      focusedBorder: borderStyle(_Palette.primary, 1.6),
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
          'Registration Form',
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
                // Circular icon badge, matching style used on the login/rack detail pages
                Container(
                  width: 56,
                  height: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _Palette.primary.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.person_add_alt_1_rounded, color: _Palette.primaryDark, size: 26),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Create your account',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _Palette.heading),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  'Sign up to start managing your server racks',
                  style: TextStyle(fontSize: 13, color: _Palette.mutedText),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),

                TextField(
                  controller: textEditingController,
                  style: const TextStyle(color: _Palette.heading),
                  decoration: _fieldDecoration(hintText: 'Please enter your full name'),
                ),
                const SizedBox(height: 16),

                TextField(
                  obscureText: isObscured,
                  controller: passwordEditingController,
                  style: const TextStyle(color: _Palette.heading),
                  decoration: _fieldDecoration(
                    hintText: 'Enter your password',
                    suffixIcon: IconButton(
                      onPressed: () {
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
                      backgroundColor: _Palette.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 16.0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () async {
                      String name = textEditingController.text;
                      String password = passwordEditingController.text;
                      if (name.isEmpty || password.isEmpty) {
                        _showErrorDialog('Fill all the details');
                        return;
                      }

                      bool isSuccess = await sendDatatoFastAPI(name, password);

                      if (isSuccess && context.mounted) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const LoginPage(),
                          ),
                        );
                      }
                    },
                    child: const Text(
                      'Register',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),

                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Already have an account?', style: TextStyle(color: _Palette.mutedText, fontSize: 14)),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const LoginPage(),
                          ),
                        );
                      },
                      child: const Text(
                        'Login',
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

  Future<bool> sendDatatoFastAPI(String name, String password) async {
    final url = Uri.parse('http://localhost:8000/api/register');
    try {
      final response = await http.post(
        url,
        headers: {'Content-type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'password': password,
        }),
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return true;
      } else if (response.statusCode == 409) {
        String serverMessage = responseData['detail'] ?? 'Username already exists.';
        _showErrorDialog(serverMessage);
        return false;
      } else {
        _showErrorDialog('An unexpected registration error occurred.');
        return false;
      }
    } catch (e) {
      _showErrorDialog('Cannot connect to server.');
      return false;
    }
  }
}