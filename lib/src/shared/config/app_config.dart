/// Configuración Global de la Aplicación
/// 
/// Constantes y configuraciones que se usan en toda la app

class AppConfig {
  // Firebase
  static const String firebaseProjectId = 'marketmove-app';
  
  // API
  static const String apiBaseUrl = 'https://api.marketmove.com';
  static const Duration apiTimeout = Duration(seconds: 30);
  
  // Rutas de navegación
  static const String routeLogin = '/login';
  static const String routeRegister = '/register';
  static const String routeDashboard = '/dashboard';
  static const String routeVentas = '/ventas';
  static const String routeGastos = '/gastos';
  static const String routeProductos = '/productos';
}
