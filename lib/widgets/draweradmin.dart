import 'package:ecommerce_mobile_royz_admin/views/login_view.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../viewmodels/dashboard_viewmodel.dart';
import 'package:ecommerce_mobile_royz_admin/theme/app_theme.dart';

class AdminDrawer extends StatefulWidget {
  @override
  State<AdminDrawer> createState() => _AdminDrawerState();
}

class _AdminDrawerState extends State<AdminDrawer> with SingleTickerProviderStateMixin {
  bool siteSettingsOpen = false;
  late AnimationController _controller;
  late Animation<double> _avatarAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _avatarAnimation = CurvedAnimation(parent: _controller, curve: Curves.elasticOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = trWarn;
    final theme = AppTheme.lightTheme;

    return Drawer(
      child: Container(
        color: AppTheme.whiteColor,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // Header
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.whiteColor, AppTheme.primaryColor.withOpacity(0.1)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.darkColor.withOpacity(0.1),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: DrawerHeader(
                margin: EdgeInsets.zero,
                padding: EdgeInsets.zero,
                child: Row(
                  children: [
                    const SizedBox(width: 16),
                    ScaleTransition(
                      scale: _avatarAnimation,
                      child: CircleAvatar(
                        radius: 36,
                        backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                        child: Icon(Icons.admin_panel_settings, size: 40, color: AppTheme.primaryColor),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t('header.admin').toUpperCase(),
                            style: theme.textTheme.headlineMedium?.copyWith(
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            t('appTitle'),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppTheme.darkColor.withOpacity(0.7),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 8),
            _SectionHeader(title: t('admin.management')),

            _DrawerItem(icon: Icons.dashboard, label: t('admin.dashboard'), route: '/'),
            _DrawerItem(icon: Icons.shopping_bag, label: t('products'), route: '/products'),
            _DrawerItem(icon: Icons.receipt_long, label: t('admin.orders'), route: '/orders'),
            _DrawerItem(icon: Icons.people, label: t('admin.users'), route: '/users'),
            _DrawerItem(icon: Icons.store, label: t('admin.vendors'), route: '/vendors'),
            _DrawerItem(icon: Icons.category, label: t('admin.categories'), route: '/categories'),
            _DrawerItem(icon: Icons.subscriptions, label: t('admin.subscriptionPackages'), route: '/subscriptionPackages'),
            _DrawerItem(icon: Icons.delivery_dining, label: t('deliverys'), route: '/deliverys'),
            _DrawerItem(icon: Icons.track_changes, label: t('delivery.tracking'), route: '/orderTracking'),
            _DrawerItem(icon: Icons.card_giftcard, label: t('admin.couponsPromotions'), route: '/couponsPromotions'),
            _DrawerItem(icon: Icons.reviews, label: t('common.reviews'), route: '/reviews'),
            _DrawerItem(icon: Icons.notifications, label: t('admin.notifications'), route: '/notifications'),

            const SizedBox(height: 8),
            _SectionHeader(title: t('admin.settings')),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Card(
                elevation: 1,
                color: AppTheme.whiteColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ExpansionTile(
                  leading: Icon(Icons.settings, color: AppTheme.primaryColor),
                  title: Text(t('admin.settings'), style: theme.textTheme.titleLarge?.copyWith(color: AppTheme.darkColor, fontWeight: FontWeight.bold)),
                  initiallyExpanded: siteSettingsOpen,
                  onExpansionChanged: (v) => setState(() => siteSettingsOpen = v),
                  children: [
                    ListTile(
                      leading: const SizedBox(width: 24),
                      title: Text(t('banners.banners'), style: theme.textTheme.bodyLarge?.copyWith(color: AppTheme.darkColor.withOpacity(0.8))),
                      onTap: () => Navigator.of(context).pushReplacementNamed('/banners'),
                    ),
                    ListTile(
                      leading: const SizedBox(width: 24),
                      title: Text(t('admin.phoneNumbers'), style: theme.textTheme.bodyLarge?.copyWith(color: AppTheme.darkColor.withOpacity(0.8))),
                      onTap: () => Navigator.of(context).pushReplacementNamed('/phoneNumbers'),
                    ),
                  ],
                ),
              ),
            ),

            Divider(height: 32, thickness: 1, color: AppTheme.darkColor.withOpacity(0.1)),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Card(
                elevation: 1,
                color: AppTheme.whiteColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  leading: Icon(Icons.logout, color: AppTheme.errorColor),
                  title: Text(t('logout'), style: TextStyle(color: AppTheme.errorColor, fontWeight: FontWeight.bold)),
                  onTap: () async {
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.remove('token');
                    if (context.mounted) {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) => const LoginView()),
                        (route) => false,
                      );
                    }
                  },
                ),
              ),
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 0, 6),
      child: Text(
        title.toUpperCase(),
        style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
          fontWeight: FontWeight.bold,
          color: AppTheme.primaryColor,
          letterSpacing: 1.1,
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String route;

  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.route,
  });

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.lightTheme;
    final isSelected = ModalRoute.of(context)?.settings.name == route;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: isSelected ? AppTheme.primaryColor : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: AppTheme.primaryColor.withOpacity(0.3),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ]
            : [],
      ),
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListTile(
        leading: Icon(icon, color: isSelected ? AppTheme.whiteColor : AppTheme.primaryColor),
        title: Text(
          label,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
            color: isSelected ? AppTheme.whiteColor : AppTheme.darkColor,
          ),
        ),
        selected: isSelected,
        onTap: () => Navigator.of(context).pushReplacementNamed(route),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        hoverColor: AppTheme.primaryColor.withOpacity(0.1),
        splashColor: AppTheme.primaryColor.withOpacity(0.2),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      ),
    );
  }
}
