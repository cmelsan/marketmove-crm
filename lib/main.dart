import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:go_router/go_router.dart';
import 'src/shared/navigation/router_config.dart';
import 'src/shared/theme/app_theme.dart';
import 'src/shared/providers/auth_providers.dart';
import 'src/shared/utils/app_logger.dart';
import 'src/features/auth/models/auth_user.dart' as auth_models;

/// Punto de entrada principal de la aplicación MarketMove
/// 
/// Responsabilidades:
/// - Cargar variables de entorno (.env)
/// - Inicializar Firebase
/// - Configurar Riverpod
/// - Configurar GoRouter con autenticación
/// - Manejar errores globales
/// - Aplicar tema y navegación
void main() async {
  // Asegurar que el binding esté inicializado
  WidgetsFlutterBinding.ensureInitialized();

  // Credenciales de Supabase
  const String supabaseUrl = 'https://pigjazqghcgrfpayhsgw.supabase.co';
  const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InBpZ2phenFnaGNncmZwYXloc2d3Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjU0NjcwMDEsImV4cCI6MjA4MTA0MzAwMX0.GOiwOEXvKmIEAs7r5qrSLN0_dd4g-q5kTawTwCKqGtQ';

  // Cargar variables de entorno desde .env (solo en mobile/desktop)
  String? envUrl;
  String? envAnonKey;
  
  try {
    await dotenv.load(fileName: '.env');
    envUrl = dotenv.maybeGet('SUPABASE_URL');
    envAnonKey = dotenv.maybeGet('SUPABASE_ANON_KEY');
    AppLogger.info('✅ Variables de entorno cargadas correctamente');
  } catch (e) {
    AppLogger.warning('⚠️ No se encontró archivo .env (normal en web): $e');
  }

  // Inicializar Supabase
  try {
    final url = envUrl ?? supabaseUrl;
    final anonKey = envAnonKey ?? supabaseAnonKey;
    
    await Supabase.initialize(
      url: url,
      anonKey: anonKey,
    );
    AppLogger.info('✅ Supabase inicializado correctamente');
  } catch (e) {
    AppLogger.error('❌ Error al inicializar Supabase: $e');
    rethrow;
  }

  // Ejecutar la aplicación con ProviderScope para Riverpod
  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

/// Widget raíz de la aplicación
/// 
/// Usa ConsumerStatefulWidget para acceder a ProviderRef
/// y manejar la verificación de autenticación con GoRouter
class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  /// Instancia del router que será creada después de verificar autenticación
  late GoRouter _router;
  bool _routerInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeRouter();
  }

  /// Inicializa el router con la función de verificación de autenticación
  void _initializeRouter() {
    _router = createRouter(
      initialRoute: '/splash',
      isUserLoggedIn: _checkAuthenticationStatus,
    );
    setState(() {
      _routerInitialized = true;
    });
  }

  /// Verifica el estado actual de autenticación
  /// 
  /// Retorna true si el usuario está autenticado, false si no
  Future<bool> _checkAuthenticationStatus() async {
    try {
      // Obtener el estado de autenticación del provider
      final authState = ref.read(userAuthStateProvider);

      // Esperar a que se resuelva el AsyncValue
      if (authState is AsyncData<auth_models.AppAuthUser?>) {
        final user = authState.value;
        return user != null;
      }
      
      // Si está cargando o error, asumir no autenticado
      return false;
    } catch (e) {
      AppLogger.error('Error al verificar autenticación: $e');
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Mostrar un loading mientras se inicializa el router
    if (!_routerInitialized) {
      return MaterialApp(
        home: Scaffold(
          body: Center(
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation<Color>(
                AppTheme.lightTheme.primaryColor,
              ),
            ),
          ),
        ),
      );
    }

    return MaterialApp.router(
      /// Configuración básica
      title: 'MarketMove',
      debugShowCheckedModeBanner: false,

      /// Temas (Light y Dark con Material 3)
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,

      /// Navegación con GoRouter
      routerConfig: _router,

      /// Localizaciones (opcional, para soporte multiidioma futuro)
      localizationsDelegates: const [
        // DefaultMaterialLocalizations.delegate,
        // DefaultWidgetsLocalizations.delegate,
      ],

      /// Configuración de respuesta a errores globales
      /// Configuración de respuesta a errores globales
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            // Opcional: forzar tamaño de texto consistente
            textScaler: TextScaler.noScaling,
          ),
          child: child ?? const SizedBox.expand(),
        );
      },
    );
  }
}
