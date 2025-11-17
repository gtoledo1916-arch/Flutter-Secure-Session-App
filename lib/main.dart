import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:async';
//import 'package:screen_protector/screen_protector.dart';
import 'page/Home.page.dart';
import 'page/Login.page.dart';
//import 'page/Historial.page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Bloquea captura de pantalla
  //await ScreenProtector.preventScreenshotOn();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'demo-seguridad',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      initialRoute: '/Login',
      routes: {
        '/home': (context) => const SessionWrapper(),
        '/Login': (context) => const LoginScreen(),
        // '/Historial': (context) => const HistorialPage(),
      },
    );
  }
}

class SessionWrapper extends StatefulWidget {
  const SessionWrapper({super.key});

  @override
  State<SessionWrapper> createState() => _SessionWrapperState();
}

class _SessionWrapperState extends State<SessionWrapper> with WidgetsBindingObserver {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
  );

  Timer? _inactivityTimer;
  Timer? _inactivityDetectionTimer;
  DateTime? _lastActivity;
  bool _isUserActive = true;
  static const Duration _timeoutDuration = Duration(minutes: 3);
  static const Duration _inactivityThreshold = Duration(seconds: 30);

  // Callback to update HomeScreen activity status
  void Function(bool)? _updateHomeScreenActivity;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _resetInactivityTimer();
    _loadLastActivity();
    _startInactivityDetection();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _inactivityTimer?.cancel();
    _inactivityDetectionTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        _saveSessionData();
        break;
      case AppLifecycleState.resumed:
        _checkSessionTimeout();
        break;
      default:
        break;
    }
  }

  void _startInactivityDetection() {
    _inactivityDetectionTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_lastActivity != null) {
        final timeSinceLastActivity = DateTime.now().difference(_lastActivity!);
        final wasActive = _isUserActive;

        // Usuario se considera inactivo después de 30 segundos sin interacción
        _isUserActive = timeSinceLastActivity < _inactivityThreshold;

        // Si cambió el estado de actividad, notificar al widget hijo
        if (wasActive != _isUserActive) {
          _updateHomeScreenActivity?.call(_isUserActive);
        }
      }
    });
  }

  void _loadLastActivity() async {
    try {
      final lastActivityString = await _storage.read(key: 'last_activity');
      if (lastActivityString != null) {
        _lastActivity = DateTime.fromMillisecondsSinceEpoch(
            int.parse(lastActivityString)
        );
        _checkSessionTimeout();
      }
    } catch (e) {
      print('Error loading last activity: $e');
    }
  }

  void _checkSessionTimeout() {
    if (_lastActivity != null) {
      final timeDifference = DateTime.now().difference(_lastActivity!);
      if (timeDifference >= _timeoutDuration) {
        _logout();
        return;
      }
    }
    _resetInactivityTimer();
  }

  void _resetInactivityTimer() {
    _inactivityTimer?.cancel();
    _lastActivity = DateTime.now();
    _isUserActive = true;
    _updateHomeScreenActivity?.call(_isUserActive);

    _inactivityTimer = Timer(_timeoutDuration, () {
      _logout();
    });
  }

  void _saveSessionData() async {
    try {
      await _storage.write(
        key: 'last_activity',
        value: DateTime.now().millisecondsSinceEpoch.toString(),
      );

      // Simular token de sesión
      await _storage.write(
        key: 'session_token',
        value: 'user_session_${DateTime.now().millisecondsSinceEpoch}',
      );

      await _storage.write(
        key: 'session_timeout',
        value: _timeoutDuration.inMilliseconds.toString(),
      );
    } catch (e) {
      print('Error saving session data: $e');
    }
  }

  void _logout() async {
    try {
      // Limpiar datos de sesión
      await _storage.delete(key: 'session_token');
      await _storage.delete(key: 'last_activity');
      await _storage.delete(key: 'session_timeout');

      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          '/Login',
              (route) => false,
        );

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sesión cerrada por inactividad'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      print('Error during logout: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _resetInactivityTimer,
      onPanDown: (_) => _resetInactivityTimer(),
      onScaleStart: (_) => _resetInactivityTimer(),
      behavior: HitTestBehavior.translucent,
      child: Listener(
        onPointerDown: (_) => _resetInactivityTimer(),
        onPointerMove: (_) => _resetInactivityTimer(),
        onPointerUp: (_) => _resetInactivityTimer(),
        child: HomeScreen(
          onActivityStatusChanged: (isActive) {
            _updateHomeScreenActivity = (bool status) {
              // This callback will be called from _resetInactivityTimer and _startInactivityDetection
            };
          },
        ),
      ),
    );
  }
}