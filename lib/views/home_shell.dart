import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../controllers/auth_controller.dart';
import '../controllers/union_controller.dart';
import '../services/supabase_service.dart';
import '../widgets/app_media.dart';
import '../widgets/app_svg.dart';
import 'announcements_screen.dart';
import 'bike_catalog_screen.dart';
import 'disputes_screen.dart';
import 'executive_analytics_screen.dart';
import 'payment_gateway_screen.dart';
import 'rider_home_dashboard.dart';
import 'rider_ledger_screen.dart';
import 'rider_profile_screen.dart';
import 'safety_inspection_screen.dart';
import 'stations_screen.dart';

/// Primary Navigation Shell with a clean 5-tab bar, single top AppBar on Home,
/// real user photo in the drawer, and SVG navigation icons.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final supa = SupabaseService();
      if (supa.lastSyncAt == null) {
        context.read<UnionController>().syncFromSupabase();
      }
    });
  }

  final List<Widget> _pages = const [
    RiderHomeDashboard(),
    RiderLedgerScreen(),
    SafetyInspectionScreen(),
    StationsScreen(),
    ExecutiveAnalyticsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final auth = context.watch<AuthController>();
    final union = context.watch<UnionController>();
    final unreadNotifs = union.notifications.where((n) => !n.isRead).length;
    final profile = auth.currentProfile;
    final rider = auth.currentRider;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0B1120) : const Color(0xFFF8FAFC),
      // Only show the shell AppBar on Home tab; tabs 1..4 manage their own AppBar cleanly
      appBar: _currentIndex == 0
          ? AppBar(
              titleSpacing: 4,
              title: Row(
                children: [
                  UserAvatar(
                    imageUrl: profile?.avatarUrl ?? rider?.avatarUrl,
                    radius: 17,
                    borderColor: AppTheme.primaryGreen,
                    borderWidth: 1.5,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          profile?.fullName ?? rider?.fullName ?? 'TransitFlow SL',
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          rider?.zoneName ?? 'Freetown Union',
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              actions: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    IconButton(
                      icon: const AppSvg(AppSvgIcon.bell, size: 20),
                      tooltip: 'Alerts',
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const AnnouncementsScreen()),
                        );
                      },
                    ),
                    if (unreadNotifs > 0)
                      Positioned(
                        top: 11,
                        right: 11,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppTheme.statusFlagged,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
                IconButton(
                  icon: const AppSvg(
                    AppSvgIcon.wallet,
                    size: 20,
                    color: AppTheme.primaryGreen,
                  ),
                  tooltip: 'Pay Union Dues',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const PaymentGatewayScreen()),
                    );
                  },
                ),
                const SizedBox(width: 4),
              ],
            )
          : null,
      drawer: _buildDrawer(context, auth, isDark),
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: AppSvg(AppSvgIcon.home, size: 20),
            selectedIcon: AppSvg(AppSvgIcon.homeFilled, size: 20, color: AppTheme.primaryGreen),
            label: 'Home',
          ),
          NavigationDestination(
            icon: AppSvg(AppSvgIcon.receipt, size: 20),
            selectedIcon:
                AppSvg(AppSvgIcon.receiptFilled, size: 20, color: AppTheme.primaryGreen),
            label: 'Ledger',
          ),
          NavigationDestination(
            icon: AppSvg(AppSvgIcon.shieldOutline, size: 20),
            selectedIcon: AppSvg(AppSvgIcon.shieldCheck, size: 20, color: AppTheme.primaryGreen),
            label: 'Safety',
          ),
          NavigationDestination(
            icon: AppSvg(AppSvgIcon.mapPin, size: 20),
            selectedIcon:
                AppSvg(AppSvgIcon.mapPinFilled, size: 20, color: AppTheme.primaryGreen),
            label: 'Terminals',
          ),
          NavigationDestination(
            icon: AppSvg(AppSvgIcon.barChart, size: 20),
            selectedIcon:
                AppSvg(AppSvgIcon.barChartFilled, size: 20, color: AppTheme.primaryGreen),
            label: 'Audit',
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer(BuildContext context, AuthController auth, bool isDark) {
    final profile = auth.currentProfile;
    final rider = auth.currentRider;

    return Drawer(
      backgroundColor: isDark ? const Color(0xFF0B1120) : Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              color: isDark ? const Color(0xFF161E2E) : const Color(0xFFF8FAFC),
              child: Row(
                children: [
                  UserAvatar(
                    imageUrl: profile?.avatarUrl ?? rider?.avatarUrl,
                    radius: 26,
                    borderColor: AppTheme.primaryGreen,
                    borderWidth: 2,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile?.fullName ?? rider?.fullName ?? 'Alhaji Bah',
                          style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${profile?.roleDisplay ?? "Okada Rider"} • ${rider?.riderCode ?? "R001"}',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  _drawerItem(
                    icon: AppSvgIcon.home,
                    title: 'Home Dashboard',
                    onTap: () {
                      Navigator.pop(context);
                      setState(() => _currentIndex = 0);
                    },
                  ),
                  _drawerItem(
                    icon: AppSvgIcon.motorcycle,
                    title: 'Motorcycle Types & Fleet',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const BikeCatalogScreen()),
                      );
                    },
                  ),
                  _drawerItem(
                    icon: AppSvgIcon.badge,
                    title: 'Rider Licence & Profile',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => RiderProfileScreen(rider: rider)),
                      );
                    },
                  ),
                  _drawerItem(
                    icon: AppSvgIcon.wallet,
                    title: 'Pay Union Dues',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const PaymentGatewayScreen()),
                      );
                    },
                  ),
                  _drawerItem(
                    icon: AppSvgIcon.receipt,
                    title: 'Payment Ledger',
                    onTap: () {
                      Navigator.pop(context);
                      setState(() => _currentIndex = 1);
                    },
                  ),
                  _drawerItem(
                    icon: AppSvgIcon.shieldCheck,
                    title: 'Safety Inspections',
                    onTap: () {
                      Navigator.pop(context);
                      setState(() => _currentIndex = 2);
                    },
                  ),
                  _drawerItem(
                    icon: AppSvgIcon.mapPin,
                    title: 'Station Terminals',
                    onTap: () {
                      Navigator.pop(context);
                      setState(() => _currentIndex = 3);
                    },
                  ),
                  _drawerItem(
                    icon: AppSvgIcon.gavel,
                    title: 'Disputes & Appeals',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const DisputesScreen()),
                      );
                    },
                  ),
                  _drawerItem(
                    icon: AppSvgIcon.megaphone,
                    title: 'Announcements & Alerts',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AnnouncementsScreen()),
                      );
                    },
                  ),
                  _drawerItem(
                    icon: AppSvgIcon.globe,
                    title: SupabaseService().isInitialized
                        ? 'Sync Live Supabase'
                        : 'Connect Live Supabase',
                    onTap: () async {
                      Navigator.pop(context);
                      final ok = await context.read<UnionController>().syncFromSupabase();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            ok
                                ? 'Synced live data from Supabase PostgreSQL.'
                                : 'Could not reach Supabase; using local mirror.',
                          ),
                          backgroundColor: ok ? AppTheme.primaryGreen : AppTheme.statusPending,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _showRoleSwitchDialog(context, auth);
                      },
                      icon: const AppSvg(AppSvgIcon.switchHorizontal, size: 16),
                      label: const Text('Switch Role'),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton(
                    icon: const AppSvg(
                      AppSvgIcon.logout,
                      size: 20,
                      color: AppTheme.statusFlagged,
                    ),
                    tooltip: 'Sign Out',
                    onPressed: () {
                      Navigator.pop(context);
                      auth.signOut();
                      Navigator.pushReplacementNamed(context, '/auth');
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _drawerItem({
    required AppSvgIcon icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: AppSvg(icon, color: AppTheme.primaryGreen, size: 20),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
      onTap: onTap,
      dense: true,
    );
  }

  void _showRoleSwitchDialog(BuildContext context, AuthController auth) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Switch Account Role'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _roleTile(
                title: 'Alhaji Bah (R001)',
                subtitle: 'Commercial Rider • Lumley Junction',
                roleKey: 'rider',
                currentRole: auth.activeRole,
                onTap: () {
                  auth.switchRole('rider');
                  Navigator.pop(ctx);
                },
              ),
              _roleTile(
                title: 'Officer Alpha Sesay',
                subtitle: 'Safety Inspector',
                roleKey: 'inspector',
                currentRole: auth.activeRole,
                onTap: () {
                  auth.switchRole('inspector');
                  Navigator.pop(ctx);
                },
              ),
              _roleTile(
                title: 'Chief Mohamed Mansaray',
                subtitle: 'Union Executive',
                roleKey: 'executive',
                currentRole: auth.activeRole,
                onTap: () {
                  auth.switchRole('executive');
                  Navigator.pop(ctx);
                },
              ),
              _roleTile(
                title: 'Alhaji Osman Bah',
                subtitle: 'Central Administrator',
                roleKey: 'admin',
                currentRole: auth.activeRole,
                onTap: () {
                  auth.switchRole('admin');
                  Navigator.pop(ctx);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _roleTile({
    required String title,
    required String subtitle,
    required String roleKey,
    required String currentRole,
    required VoidCallback onTap,
  }) {
    final isSelected = currentRole == roleKey;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 11.5)),
      trailing: isSelected
          ? const AppSvg(AppSvgIcon.checkCircle, size: 18, color: AppTheme.primaryGreen)
          : null,
      onTap: onTap,
    );
  }
}
