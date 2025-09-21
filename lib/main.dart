import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'views/login_view.dart';
import 'views/dashboard_view.dart';
import 'views/products_view.dart';
import 'views/orders_view.dart';
import 'views/users_view.dart';
import 'theme/app_theme.dart';

import 'package:easy_localization/easy_localization.dart';
import 'views/banners_view.dart';
import 'views/categories_view.dart';
import 'views/coupons_view.dart';
import 'views/delivery_personnel_view.dart';
import 'views/phone_numbers_view.dart';
import 'views/reviews_view.dart';
import 'views/subscription_packages_view.dart';
import 'views/vendors_view.dart';
import 'views/vendor_analytics_view.dart';
import 'views/vendor_monitoring_view.dart';
import 'views/role_management_view.dart';
import 'views/notifications_view.dart';
import 'views/order_tracking_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
 final token = prefs.getString('token');
  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'lib/l10n',
      fallbackLocale: const Locale('ar'),
      child: MyApp(isLoggedIn: token != null && token.isNotEmpty),
    ),
  );
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  const MyApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Admin Panel',
      theme: AppTheme.lightTheme,
      locale: context.locale,
      supportedLocales: context.supportedLocales,
      localizationsDelegates: context.localizationDelegates,
      initialRoute: isLoggedIn ? '/' : '/login',
      routes: {
        '/': (context) => const DashboardView(),
        '/login': (context) => const LoginView(),
        '/products': (context) => const ProductsView(),
        '/orders': (context) => const OrdersView(),
        '/users': (context) => const UsersView(),
        '/banners': (context) => BannersView(),
        '/categories': (context) => CategoriesView(),
        '/couponsPromotions': (context) => CouponsView(),
        '/deliverys': (context) => DeliveryPersonnelView(),
        '/phoneNumbers': (context) => PhoneNumbersView(),
        '/reviews': (context) => ReviewsView(),
        '/subscriptionPackages': (context) => SubscriptionPackagesView(),
        '/vendors': (context) => VendorsView(),
        '/vendorAnalytics': (context) => VendorAnalyticsView(),
        '/vendorMonitoring': (context) => VendorMonitoringView(),
        '/roleManagement': (context) => RoleManagementView(),
        '/notifications': (context) => NotificationsView(),
        '/orderTracking': (context) => OrderTrackingView(),
        // Example detail route (requires arguments):
        // '/productDetail': (context) => ProductDetailView(product: ...),
      },
      onGenerateRoute: (settings) {
        // Fallback for undefined routes
        return MaterialPageRoute(
          builder: (context) => isLoggedIn ? const DashboardView() : const LoginView(),
        );
      },
    );
  }
}
