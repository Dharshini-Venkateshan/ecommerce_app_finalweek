import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../presentation/providers/auth_provider.dart';
import '../../presentation/screens/auth/login_screen.dart';
import '../../presentation/screens/auth/register_screen.dart';
import '../../presentation/screens/home/home_screen.dart';
import '../../presentation/screens/products/product_detail_screen.dart';
import '../../presentation/screens/cart/cart_screen.dart';
import '../../presentation/screens/admin/admin_dashboard_screen.dart';
import '../../presentation/screens/admin/product_form_screen.dart';
import '../../presentation/screens/profiles/profile_screen.dart';
import '../../presentation/screens/orders/order_screen.dart'; // ← ADDED

final routerProvider = Provider<GoRouter>((ref) {
  final router = RouterNotifier(ref);

  return GoRouter(
    refreshListenable: router,
    initialLocation: '/login',
    redirect: (context, state) {
      final authState = ref.read(currentUserProvider);

      debugPrint('========== ROUTER REDIRECT ==========');
      debugPrint('  matchedLocation : ${state.matchedLocation}');
      debugPrint('  isLoading       : ${authState.isLoading}');
      debugPrint('  hasError        : ${authState.hasError}');
      debugPrint('  hasValue        : ${authState.hasValue}');
      debugPrint('  value           : ${authState.value}');
      if (authState.hasValue && authState.value != null) {
        debugPrint('  user.id         : ${authState.value!.id}');
        debugPrint('  user.role       : ${authState.value!.role}');
      }

      if (authState.isLoading) {
        debugPrint('  → DECISION: loading, returning null (wait)');
        return null;
      }

      if (authState.hasError) {
        debugPrint('  → DECISION: error, returning /login');
        debugPrint('  error: ${authState.error}');
        return '/login';
      }

      final isAuthenticated = authState.value != null;
      final isLoginRoute = state.matchedLocation == '/login';
      final isRegisterRoute = state.matchedLocation == '/register';

      if (!isAuthenticated && !isLoginRoute && !isRegisterRoute) {
        debugPrint('  → DECISION: not authenticated, returning /login');
        return '/login';
      }

      if (isAuthenticated && (isLoginRoute || isRegisterRoute)) {
        debugPrint('  → DECISION: authenticated on auth page, returning /');
        return '/';
      }

      debugPrint('  → DECISION: null (no redirect)');
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) {
          debugPrint('>>> BUILDING LoginScreen');
          return const LoginScreen();
        },
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) {
          debugPrint('>>> BUILDING RegisterScreen');
          return const RegisterScreen();
        },
      ),
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) {
          debugPrint('>>> BUILDING HomeScreen');
          return const HomeScreen();
        },
      ),
      GoRoute(
        path: '/product/:id',
        name: 'productDetail',
        builder: (context, state) {
          final productId = state.pathParameters['id']!;
          return ProductDetailScreen(productId: productId);
        },
      ),
      GoRoute(
        path: '/cart',
        name: 'cart',
        builder: (context, state) => const CartScreen(),
      ),
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      // ── ADDED: My Orders route ─────────────────────────────────
      GoRoute(
        path: '/orders',
        name: 'orders',
        builder: (context, state) => const OrdersScreen(),
      ),
      GoRoute(
        path: '/admin',
        name: 'admin',
        builder: (context, state) => const AdminDashboardScreen(),
      ),
      GoRoute(
        path: '/admin/product/add',
        name: 'addProduct',
        builder: (context, state) => const ProductFormScreen(),
      ),
      GoRoute(
        path: '/admin/product/edit/:id',
        name: 'editProduct',
        builder: (context, state) {
          final productId = state.pathParameters['id']!;
          return ProductFormScreen(productId: productId);
        },
      ),
    ],
  );
});

class RouterNotifier extends ChangeNotifier {
  RouterNotifier(this._ref) {
    _ref.listen(currentUserProvider, (previous, next) {
      debugPrint('========== RouterNotifier FIRED ==========');
      debugPrint('  previous: $previous');
      debugPrint('  next    : $next');
      notifyListeners();
    });
  }

  final Ref _ref;
}