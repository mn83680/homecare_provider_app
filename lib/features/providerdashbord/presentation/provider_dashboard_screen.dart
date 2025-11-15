import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:homeprovider/core/local_storage_service.dart';

import '../../../home/widgets/footer_widget.dart';
import '../../../home/widgets/nav_bar_widget.dart';
import '../../available_requests/presentation/pages/available_requests_page.dart';
import '../../provider_rating/presentation/pages/provider_rating_page.dart';
import '../../provider_settings/presentation/provider_settings_page.dart';

const double tabletBreakpoint = 800;

/// شاشة لوحة تحكم المزود
class ProviderDashboardScreen extends StatefulWidget {
  const ProviderDashboardScreen({super.key});

  @override
  State<ProviderDashboardScreen> createState() =>
      _ProviderDashboardScreenState();
}

class _ProviderDashboardScreenState extends State<ProviderDashboardScreen> {
  int? _providerId;

  @override
  void initState() {
    super.initState();
    _loadProviderId();
  }

  Future<void> _loadProviderId() async {
    try {
      final storage = context.read<LocalStorageService>();
      final userIdStr = await storage.getUserId();

      final id = userIdStr != null ? int.tryParse(userIdStr) : null;

      if (!mounted) return;
      setState(() {
        _providerId = id;
      });
    } catch (e) {
      // لو حصل أي خطأ في القراءة من التخزين
      debugPrint('Error loading providerId from LocalStorage: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTabletView = MediaQuery.of(context).size.width >= tabletBreakpoint;

    return Scaffold(
      body: ColoredBox(
        color: Colors.white,
        child: SafeArea(
          child: Column(
            children: [
              NavBar(isTablet: isTabletView),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // باقي المحتوى مع padding
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 20),
                            const _DashboardHeader(),
                            const SizedBox(height: 30),
                            const _StatsSection(),
                            const SizedBox(height: 30),
                            // ✅ الآن نمرر _providerId (اللي تم تحميله من LocalStorage)
                            _NavigationTabs(providerId: _providerId),
                            const SizedBox(height: 30),
                            const _ActionButtons(),
                            const SizedBox(height: 40),
                            const _ProviderProfileSection(),
                            const SizedBox(height: 50),
                          ],
                        ),
                      ),
                      const FooterSection(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- 1. Dashboard Header ---
class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Provider Dashboard',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: 5),
        Text(
          'Welcome back, Provider!',
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }
}

// --- 2. Reusable Stat Card ---
class _StatCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? icon;

  const _StatCard({
    required this.title,
    required this.subtitle,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF333333),
                ),
              ),
              if (icon != null) const SizedBox(width: 5),
              if (icon != null) icon!,
            ],
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}

// --- 3. Stats Section ---
class _StatsSection extends StatelessWidget {
  const _StatsSection();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        _StatCard(
          title: r'$1250',
          subtitle: 'Earned this month',
        ),
        _StatCard(
          title: '12',
          subtitle: 'Completed services',
        ),
        _StatCard(
          title: '4',
          subtitle: 'Active offers',
        ),
        _StatCard(
          title: '4.8',
          subtitle: 'Rating (15 reviews)',
          icon: Icon(Icons.star, color: Colors.amber, size: 20),
        ),
      ],
    );
  }
}

// --- 4. Navigation Tabs ---
class _NavigationTabs extends StatelessWidget {
  final int? providerId; // ✅ يأتي من LocalStorage عبر الـ Dashboard

  const _NavigationTabs({required this.providerId});

  @override
  Widget build(BuildContext context) {
    const Color activeColor = Color(0xFF4C75F2);
    const Color inactiveColor = Colors.grey;

    return Container(
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: Color(0xFFE0E0E0), width: 1.0),
          bottom: BorderSide(color: Color(0xFFE0E0E0), width: 1.0),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildTabItem(
            context,
            icon: Icons.folder_open,
            label: 'Available Requests',
            color: inactiveColor,
            hasBadge: true,
            isActive: true,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AvailableRequestsPage(),
                ),
              );
            },
          ),
          _buildTabItem(
            context,
            icon: Icons.star,
            label: 'Rating',
            color: inactiveColor,
            hasBadge: true,
            isActive: true,
            onTap: () {
              if (providerId == null) {
                // ⛔ هذا يظهر فقط لو ما قدرنا نقرأ الـ user_id من التخزين
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Provider ID is not available yet.'),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProviderRatingPage(
                    providerId: providerId!,
                  ),
                ),
              );
            },
          ),
          _buildTabItem(
            context,
            icon: Icons.person,
            label: 'Profile',
            color: inactiveColor,
            hasBadge: false,
            isActive: true,
            onTap: () {
              // TODO: صفحة الملف الشخصي
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTabItem(
      BuildContext context, {
        required IconData icon,
        required String label,
        required Color color,
        required bool hasBadge,
        required VoidCallback onTap,
        bool isActive = false,
      }) {
    const Color activeColor = Color(0xFF4C75F2);

    Widget iconWidget =
    Icon(icon, color: isActive ? activeColor : color, size: 20);

    if (hasBadge) {
      iconWidget = Stack(
        clipBehavior: Clip.none,
        children: [
          iconWidget,
          Positioned(
            right: -8,
            top: -5,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      );
    }

    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: isActive
              ? const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: activeColor, width: 2.5),
            ),
          )
              : null,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              iconWidget,
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: isActive ? activeColor : color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- 5. Action Buttons ---
class _ActionButtons extends StatelessWidget {
  const _ActionButtons();

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFF4C75F2);
    const Color borderColor = Color(0xFFE0E0E0);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ProviderSettingsPage(),
                ),
              );
            },
            icon: const Icon(Icons.settings, color: primaryColor),
            label: const Text(
              'Settings',
              style: TextStyle(color: primaryColor),
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 15),
              side: const BorderSide(color: borderColor, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () {
              // TODO: تنفيذ عملية النقر على الرسائل
            },
            icon: const Icon(Icons.message, color: primaryColor),
            label: const Text(
              'Messages',
              style: TextStyle(color: primaryColor),
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 15),
              side: const BorderSide(color: borderColor, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// --- 6. Provider Profile Section ---
class _ProviderProfileSection extends StatelessWidget {
  const _ProviderProfileSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [

        const Text(
          'HomeCare',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.indigoAccent,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'This section will allow you to manage your provider profile',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 15,
            color: Colors.grey[700],
          ),
        ),
      ],
    );
  }
}
