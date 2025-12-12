/// Configuración de Rutas con GoRouter
/// 
/// Define todas las rutas de la aplicación con:
/// - Redirección automática según estado de autenticación
/// - Pantalla splash durante inicialización
/// - Manejo de rutas protegidas y públicas
/// - Nested routes para mejor organización

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../widgets/splash_screen.dart';
import '../../features/auth/pages/pages.dart';
import '../../features/ventas/pages/pages.dart';
import '../../features/gastos/pages/pages.dart';
import '../../features/productos/pages/pages.dart';
import '../../features/resumen/pages/pages.dart';

/// Estado inicial de la app durante bootstrap
/// Se usa para mostrar Splash Screen
const String _initialRoute = '/splash';

/// Constructor de GoRouter con redirección automática
GoRouter createRouter({
  required String? initialRoute,
  required Future<bool> Function() isUserLoggedIn,
}) {
  return GoRouter(
    initialLocation: initialRoute ?? _initialRoute,
    
    /// Redirección de rutas basada en estado de autenticación
    redirect: (BuildContext context, GoRouterState state) async {
      final String location = state.matchedLocation;
      
      // Si estamos en splash, esperar a verificar autenticación
      if (location == '/splash') {
        return null; // Mantener en splash
      }
      
      // Verificar si el usuario está autenticado
      final user = Supabase.instance.client.auth.currentUser;
      final isLoggedIn = user != null;
      
      // Rutas públicas
      if (location == '/login' || location == '/register') {
        // Si ya está logged in, ir al dashboard
        if (isLoggedIn) {
          return '/dashboard';
        }
        return null;
      }
      
      // Rutas protegidas - requieren autenticación
      if (location.startsWith('/dashboard')) {
        if (!isLoggedIn) {
          return '/login';
        }
        return null;
      }
      
      // Por defecto, si no está logged in y no es ruta pública, ir a login
      if (!isLoggedIn) {
        return '/login';
      }
      
      return null;
    },
    
    routes: [
      /// Ruta Splash - Mostrada durante inicialización
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),

      /// Rutas de Autenticación (públicas)
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterPage(),
      ),

      /// Ruta del Dashboard con subrutas
      GoRoute(
        path: '/dashboard',
        name: 'dashboard',
        builder: (context, state) => const DashboardPage(),
        routes: [
          // Subruta de Ventas
          GoRoute(
            path: 'ventas',
            name: 'ventas',
            builder: (context, state) => const VentasListPage(),
            routes: [
              GoRoute(
                path: 'nueva',
                name: 'venta_nueva',
                builder: (context, state) => const VentaFormPage(),
              ),
              GoRoute(
                path: ':id/editar',
                name: 'venta_editar',
                builder: (context, state) {
                  final ventaId = state.pathParameters['id'];
                  return VentaFormPage(ventaId: ventaId);
                },
              ),
            ],
          ),

          // Subruta de Gastos
          GoRoute(
            path: 'gastos',
            name: 'gastos',
            builder: (context, state) => const GastosListPage(),
            routes: [
              GoRoute(
                path: 'nuevo',
                name: 'gasto_nuevo',
                builder: (context, state) => const GastoFormPage(),
              ),
              GoRoute(
                path: ':id/editar',
                name: 'gasto_editar',
                builder: (context, state) {
                  final gastoId = state.pathParameters['id'];
                  return GastoFormPage(gastoId: gastoId);
                },
              ),
            ],
          ),

          // Subruta de Productos
          GoRoute(
            path: 'productos',
            name: 'productos',
            builder: (context, state) => const ProductosListPage(),
            routes: [
              GoRoute(
                path: 'nuevo',
                name: 'producto_nuevo',
                builder: (context, state) => const ProductoFormPage(),
              ),
              GoRoute(
                path: ':id/editar',
                name: 'producto_editar',
                builder: (context, state) {
                  final productoId = state.pathParameters['id'];
                  return ProductoFormPage(productoId: productoId);
                },
              ),
            ],
          ),

          // Subruta de Clientes
          GoRoute(
            path: 'clientes',
            name: 'clientes',
            builder: (context, state) => const ClientesListPage(),
            routes: [
              GoRoute(
                path: 'nuevo',
                name: 'cliente_nuevo',
                builder: (context, state) => const ClienteFormPage(),
              ),
              GoRoute(
                path: 'editar',
                name: 'cliente_editar',
                builder: (context, state) {
                  final cliente = state.extra as Map<String, dynamic>?;
                  return ClienteFormPage(cliente: cliente);
                },
              ),
            ],
          ),
        ],
      ),
    ],

    /// Manejo de rutas no encontradas
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Error')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Página no encontrada',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Ruta: ${state.matchedLocation}',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go('/dashboard'),
              child: const Text('Volver al Dashboard'),
            ),
          ],
        ),
      ),
    ),
  );
}


/// Extensión para facilitar navegación desde cualquier contexto
extension GoRouterExtension on GoRouter {
  void goToSplash() => go('/splash');
  void goToLogin() => go('/login');
  void goToRegister() => go('/register');
  void goToDashboard() => go('/dashboard');
  void goToVentas() => go('/dashboard/ventas');
  void goToGastos() => go('/dashboard/gastos');
  void goToProductos() => go('/dashboard/productos');
}

