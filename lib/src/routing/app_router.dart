import 'package:flutter/material.dart';
import '../theme/page_transitions.dart';

import '../../l10n/app_localizations.dart';
import '../models/banner_item.dart';
import '../models/category.dart';
import '../models/customer_order.dart';
import '../models/product.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/cart/cart_screen.dart';
import '../screens/catalog/category_screen.dart';
import '../screens/catalog/product_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/menu/menu_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/orders/orders_screen.dart';
import '../screens/orders/order_details_screen.dart';
import '../screens/profile/addresses_screen.dart';
import '../screens/profile/bonuses_screen.dart';
import '../screens/profile/edit_profile_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/profile/settings_screen.dart';
import '../screens/splash/splash_screen.dart';

final class AppRoutes {
  static const splash = '/';
  static const onboarding = '/onboarding';

  static const login = '/login';
  static const register = '/register';

  static const home = '/home';
  static const menu = '/menu';
  static const category = '/category';
  static const product = '/product';
  static const cart = '/cart';
  static const orders = '/orders';
  static const orderDetails = '/order-details';
  static const profile = '/profile';
  static const editProfile = '/edit-profile';
  static const addresses = '/addresses';
  static const bonuses = '/bonuses';
  static const settings = '/settings';
}

final class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return AppPageRoute<void>(builder: (_) => const SplashScreen());
      case AppRoutes.onboarding:
        return AppPageRoute<void>(builder: (_) => const OnboardingScreen());
      case AppRoutes.login:
        return AppPageRoute<void>(builder: (_) => const LoginScreen());
      case AppRoutes.register:
        return AppPageRoute<void>(builder: (_) => const RegisterScreen());
      case AppRoutes.home:
        return AppPageRoute<void>(builder: (_) => const HomeScreen());
      case AppRoutes.menu:
        return AppPageRoute<void>(builder: (_) => const MenuScreen());
      case AppRoutes.category:
        final arguments = settings.arguments;
        return AppPageRoute<void>(
          builder: (_) => arguments is ProductCollection
              ? CategoryScreen(category: null, collection: arguments)
              : CategoryScreen(category: arguments as Category?),
        );
      case AppRoutes.product:
        final product = settings.arguments;
        return AppPageRoute<void>(
          builder: (_) => ProductScreen(product: product as Product),
        );
      case AppRoutes.cart:
        return AppPageRoute<void>(builder: (_) => const CartScreen());
      case AppRoutes.orders:
        return AppPageRoute<void>(builder: (_) => const OrdersScreen());
      case AppRoutes.orderDetails:
        final order = settings.arguments as CustomerOrder;
        return AppPageRoute<void>(
          builder: (_) => OrderDetailsScreen(order: order),
        );
      case AppRoutes.profile:
        return AppPageRoute<void>(builder: (_) => const ProfileScreen());
      case AppRoutes.editProfile:
        return AppPageRoute<void>(builder: (_) => const EditProfileScreen());
      case AppRoutes.addresses:
        return AppPageRoute<void>(builder: (_) => const AddressesScreen());
      case AppRoutes.bonuses:
        return AppPageRoute<void>(builder: (_) => const BonusesScreen());
      case AppRoutes.settings:
        return AppPageRoute<void>(builder: (_) => const SettingsScreen());
      default:
        return AppPageRoute<void>(
          builder: (_) => _UnknownRouteScreen(routeName: settings.name),
        );
    }
  }
}

class _UnknownRouteScreen extends StatelessWidget {
  const _UnknownRouteScreen({required this.routeName});

  final String? routeName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: Center(child: Text(l10n.unknownRoute(routeName ?? '(null)'))),
    );
  }
}
