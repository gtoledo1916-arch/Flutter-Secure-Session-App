import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:async';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final String correctUser = 'admin';
  final String correctPassword = '1234';

  String errorMessage = '';
  bool isLoading = false;

  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
  );

  @override
  void initState() {
    super.initState();
    _checkExistingSession();
  }

  void _checkExistingSession() async {
    try {
      final token = await _storage.read(key: 'session_token');
      final lastActivityString = await _storage.read(key: 'last_activity');

      if (token != null && lastActivityString != null) {
        final lastActivity = DateTime.fromMillisecondsSinceEpoch(
            int.parse(lastActivityString)
        );

        final timeDifference = DateTime.now().difference(lastActivity);
        const timeoutDuration = Duration(minutes: 3);

        if (timeDifference < timeoutDuration) {
          // Sesión válida, redirigir al home
          if (mounted) {
            Navigator.pushReplacementNamed(context, '/home');
          }
        } else {
          // Sesión expirada, limpiar datos
          await _clearSessionData();
        }
      }
    } catch (e) {
      print('Error checking existing session: $e');
    }
  }

  void _login() async {
    if (isLoading) return;

    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    // Simular delay de autenticación
    await Future.delayed(const Duration(milliseconds: 500));

    String user = emailController.text.trim();
    String pass = passwordController.text;

    if (user == correctUser && pass == correctPassword) {
      try {
        // Guardar datos de sesión encriptados
        await _saveSessionData();

        if (mounted) {
          Navigator.pushReplacementNamed(context, '/home');
        }
      } catch (e) {
        setState(() {
          errorMessage = 'Error al iniciar sesión';
          isLoading = false;
        });
      }
    } else {
      setState(() {
        errorMessage = 'Usuario o contraseña incorrectos';
        isLoading = false;
      });
    }
  }

  Future<void> _saveSessionData() async {
    try {
      final now = DateTime.now();

      // Generar token de sesión único
      final sessionToken = 'session_${now.millisecondsSinceEpoch}_${emailController.text.trim().hashCode}';

      await _storage.write(key: 'session_token', value: sessionToken);
      await _storage.write(
        key: 'last_activity',
        value: now.millisecondsSinceEpoch.toString(),
      );
      await _storage.write(
        key: 'session_timeout',
        value: const Duration(minutes: 3).inMilliseconds.toString(),
      );
      await _storage.write(key: 'user_name', value: emailController.text.trim());

      print('Session data saved successfully');
    } catch (e) {
      print('Error saving session data: $e');
      throw e;
    }
  }

  Future<void> _clearSessionData() async {
    try {
      await _storage.delete(key: 'session_token');
      await _storage.delete(key: 'last_activity');
      await _storage.delete(key: 'session_timeout');
      await _storage.delete(key: 'user_name');
    } catch (e) {
      print('Error clearing session data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color.fromARGB(149, 59, 59, 59),
              Color.fromARGB(195, 99, 102, 247),
              Color.fromARGB(216, 99, 102, 247),
              Color.fromARGB(94, 121, 18, 255),
            ],
            begin: Alignment.centerLeft,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Bienvenido',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Color.fromARGB(255, 255, 243, 243),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Inicia sesión para continuar',
                        style: TextStyle(fontSize: 16, color: Colors.white70),
                      ),
                    ),
                    const SizedBox(height: 40),
                    TextField(
                      controller: emailController,
                      enabled: !isLoading,
                      decoration: InputDecoration(
                        hintText: 'Usuario',
                        prefixIcon: const Icon(Icons.person),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: passwordController,
                      enabled: !isLoading,
                      obscureText: true,
                      onSubmitted: (_) => _login(),
                      decoration: InputDecoration(
                        hintText: 'Contraseña',
                        prefixIcon: const Icon(Icons.lock),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: 200,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : _login,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(255, 250, 142, 1),
                          foregroundColor: const Color.fromARGB(255, 255, 255, 255),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: isLoading
                            ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                            : const Text(
                          'Iniciar sesión',
                          style: TextStyle(fontSize: 14),
                        ),
                      ),
                    ),
                    if (errorMessage.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          errorMessage,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.black26,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Sesión automática: 3 min de inactividad',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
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