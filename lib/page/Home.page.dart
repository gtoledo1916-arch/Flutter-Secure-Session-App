import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:async';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required Null Function(dynamic isActive) onActivityStatusChanged});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController _controller = PageController();
  final List<String> cardTexts = [
    'Card 1: Bienvenido',
    'Card 2: Explora funcionalidades',
    'Card 3: Seguridad mejorada',
  ];

  String userName = '';
  Timer? _sessionInfoTimer;
  Duration _remainingTime = const Duration(minutes: 3);
  bool _isUserActive = true;
  bool _showInactivityBar = false;

  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
  );

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _startSessionTimer();
  }

  @override
  void dispose() {
    _sessionInfoTimer?.cancel();
    super.dispose();
  }

  // Public method to be called by SessionWrapper
  void updateActivityStatus(bool isActive) {
    if (mounted) {
      setState(() {
        _isUserActive = isActive;
        _showInactivityBar = !isActive;
      });
    }
  }

  void _loadUserData() async {
    try {
      final name = await _storage.read(key: 'user_name');
      if (name != null && mounted) {
        setState(() {
          userName = name;
        });
      }
    } catch (e) {
      print('Error loading user data: $e');
    }
  }

  void _startSessionTimer() {
    _sessionInfoTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      try {
        final lastActivityString = await _storage.read(key: 'last_activity');
        if (lastActivityString != null) {
          final lastActivity = DateTime.fromMillisecondsSinceEpoch(
              int.parse(lastActivityString)
          );

          final elapsed = DateTime.now().difference(lastActivity);
          final remaining = const Duration(minutes: 3) - elapsed;

          // Determinar si mostrar la barra de inactividad
          final timeSinceLastActivity = DateTime.now().difference(lastActivity);
          final shouldShowBar = timeSinceLastActivity >= const Duration(seconds: 30);

          if (mounted) {
            setState(() {
              _remainingTime = remaining.isNegative ? Duration.zero : remaining;
              _showInactivityBar = shouldShowBar;
              _isUserActive = !shouldShowBar;
            });
          }

          if (remaining.inSeconds <= 0) {
            timer.cancel();
          }
        }
      } catch (e) {
        print('Error updating session timer: $e');
      }
    });
  }

  void _logout() async {
    try {
      await _storage.delete(key: 'session_token');
      await _storage.delete(key: 'last_activity');
      await _storage.delete(key: 'session_timeout');
      await _storage.delete(key: 'user_name');

      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          '/Login',
              (route) => false,
        );
      }
    } catch (e) {
      print('Error during logout: $e');
    }
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "$twoDigitMinutes:$twoDigitSeconds";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text(
              'Inicio',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 22,
              ),
            ),
            if (userName.isNotEmpty) ...[
              const Spacer(),
              Text(
                'Hola, $userName',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.normal,
                ),
              ),
            ],
          ],
        ),
        backgroundColor: const Color.fromARGB(255, 46, 46, 46),
        foregroundColor: const Color.fromARGB(255, 199, 198, 198),
        actions: [
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar sesión',
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Indicador de tiempo de sesión - solo visible cuando está inactivo
          if (_showInactivityBar) ...[
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: _remainingTime.inMinutes < 1
                      ? [Colors.red.shade400, Colors.red.shade600]
                      : [Colors.orange.shade400, Colors.orange.shade600],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _remainingTime.inMinutes < 1 ? Icons.warning : Icons.access_time,
                    size: 18,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _remainingTime.inMinutes < 1
                        ? '⚠️ Sesión expira en: ${_formatDuration(_remainingTime)}'
                        : '⏱️ Tiempo restante: ${_formatDuration(_remainingTime)}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () {
                      // Tocar cualquier parte reactivará la sesión automáticamente
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Toca para reactivar',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 30),
          SizedBox(
            height: 200,
            child: PageView.builder(
              controller: _controller,
              itemCount: cardTexts.length,
              itemBuilder: (context, index) {
                return Center(
                  child: SizedBox(
                    width: MediaQuery.of(context).size.width * 0.8,
                    child: Card(
                      elevation: 6,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Center(
                          child: Text(
                            cardTexts[index],
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          SmoothPageIndicator(
            controller: _controller,
            count: cardTexts.length,
            effect: const WormEffect(
              dotHeight: 10,
              dotWidth: 15,
              type: WormType.normal,
              activeDotColor: Color.fromARGB(255, 103, 103, 104),
              dotColor: Color.fromARGB(255, 192, 192, 192),
            ),
          ),
          const SizedBox(height: 32),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 55),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                InkWell(
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('No disponible'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                  child: _buildIconCard(Icons.favorite, 'Cardio'),
                ),
                InkWell(
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('No disponible'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                  child: _buildIconCard(Icons.directions_walk, 'Caminar'),
                ),
                InkWell(
                  onTap: () => Navigator.pushNamed(context, '/Historial'),
                  child: _buildIconCard(Icons.history, 'Historial'),
                ),
              ],
            ),
          ),

          const Spacer(),

          // Información de seguridad - ajustada según el estado
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _isUserActive ? Colors.green.shade50 : Colors.orange.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: _isUserActive ? Colors.green.shade300 : Colors.orange.shade300,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  _isUserActive ? Icons.security : Icons.schedule,
                  color: _isUserActive ? Colors.green.shade600 : Colors.orange.shade600,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _isUserActive
                        ? '🔒 Sesión activa y segura'
                        : '⏰ Usuario inactivo - Auto-logout en ${_formatDuration(_remainingTime)}',
                    style: TextStyle(
                      fontSize: 11,
                      color: _isUserActive ? Colors.green.shade700 : Colors.orange.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIconCard(IconData icon, String label) {
    return Container(
      width: 60,
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 0),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 1),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 20),
              const SizedBox(height: 2),
              Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 10,
                  )
              ),
            ],
          ),
        ),
      ),
    );
  }
}