Time Flutter App
Una aplicación Flutter que demuestra implementación de características de seguridad avanzadas, incluyendo gestión de sesiones automática, detección de inactividad y almacenamiento seguro.
🔐 Características de Seguridad
Gestión Automática de Sesiones

Timeout automático: Las sesiones expiran después de 3 minutos de inactividad
Detección en tiempo real: El sistema detecta inactividad después de 30 segundos
Indicadores visuales: Barra de estado que muestra el tiempo restante de sesión
Persistencia de sesión: Las sesiones se mantienen entre reinicios de la aplicación

Almacenamiento Seguro

Flutter Secure Storage: Utiliza encriptación nativa del dispositivo
Datos protegidos: Tokens de sesión, información de usuario y timestmaps seguros
Limpieza automática: Los datos se eliminan automáticamente al cerrar sesión

Protección de Pantalla

Prevención de capturas: Bloquea screenshots y grabación de pantalla (opcional)
Detección de lifecycle: Monitorea cuando la app pasa a segundo plano

🏗️ Arquitectura
Componentes Principales
SessionWrapper

Wrapper que envuelve las pantallas protegidas
Gestiona timers de inactividad y timeouts de sesión
Implementa WidgetsBindingObserver para detectar cambios de estado de la app
Comunica cambios de actividad a través de callbacks

HomeScreen

Pantalla principal de la aplicación
Recibe actualizaciones de estado de actividad del SessionWrapper
Muestra indicadores visuales del estado de la sesión
Implementa funcionalidad de logout manual

Flujo de Datos
SessionWrapper (Timer Management)
↓ (Callback)
HomeScreen (UI Updates)
↓ (Visual Feedback)
Usuario (Interacción)
↓ (Event Detection)
SessionWrapper (Reset Timer)
📱 Interfaz de Usuario
Indicadores de Estado

Barra de inactividad: Aparece después de 30 segundos sin interacción
Código de colores: Verde (activo), Naranja (inactivo), Rojo (crítico)
Contador en tiempo real: Muestra tiempo restante de sesión
Botón de reactivación: Permite reactivar la sesión fácilmente

Elementos Visuales

Cards deslizables: Presentación de contenido con indicadores suaves
Iconos de funcionalidad: Acceso rápido a características principales
AppBar personalizada: Muestra nombre de usuario y opciones de sesión

🛠️ Dependencias
yamldependencies:
flutter:
sdk: flutter
flutter_secure_storage: ^9.0.0
smooth_page_indicator: ^1.1.0
# screen_protector: ^1.4.0  # Opcional - para bloquear capturas
📋 Configuración
Android
La aplicación utiliza encryptedSharedPreferences para mayor seguridad en Android:
dartstatic const _storage = FlutterSecureStorage(
aOptions: AndroidOptions(
encryptedSharedPreferences: true,
),
);
Protección de Pantalla (Opcional)
Para habilitar la protección contra capturas de pantalla, descomenta las líneas en main.dart:
dartimport 'package:screen_protector/screen_protector.dart';

void main() async {
WidgetsFlutterBinding.ensureInitialized();
await ScreenProtector.preventScreenshotOn();
runApp(const MyApp());
}
⚙️ Configuración de Timeouts
Parámetros Personalizables
dart// Tiempo total antes de logout automático
static const Duration _timeoutDuration = Duration(minutes: 3);

// Tiempo antes de mostrar indicador de inactividad
static const Duration _inactivityThreshold = Duration(seconds: 30);
🔄 Estados de la Aplicación
Estados de Sesión

Activa: Usuario interactuando normalmente
Inactiva: Más de 30 segundos sin interacción
Crítica: Menos de 1 minuto para logout automático
Expirada: Sesión cerrada automáticamente

Datos Almacenados

session_token: Token único de sesión
last_activity: Timestamp de última actividad
session_timeout: Duración configurada del timeout
user_name: Nombre del usuario (si está disponible)

🚀 Instalación

Clonar el repositorio

bashgit clone [repository-url]
cd demo-seguridad

Instalar dependencias

bashflutter pub get

Ejecutar la aplicación

bashflutter run