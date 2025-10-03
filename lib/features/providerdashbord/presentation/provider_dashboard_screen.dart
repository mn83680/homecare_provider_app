import 'package:flutter/material.dart';

import '../../../home/widgets/footer_widget.dart';
import '../../../home/widgets/nav_bar_widget.dart';
import '../../available_requests/presentation/pages/available_requests_page.dart';
import '../../provider_settings/presentation/provider_settings_page.dart';
// ✅ استيراد صفحة الطلبات المتاحة (تأكد من تعديل المسار)

const double tabletBreakpoint = 800; // لتفادي undefined error

class ProviderDashboardScreen extends StatelessWidget {
  const ProviderDashboardScreen({super.key});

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
              // ✅ المحتوى مع Scroll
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
                          children: const [
                            SizedBox(height: 20),
                            _DashboardHeader(),
                            SizedBox(height: 30),
                            _StatsSection(),
                            SizedBox(height: 30),
                            _NavigationTabs(),
                            SizedBox(height: 30),
                            _ActionButtons(),
                            SizedBox(height: 40),
                            _ProviderProfileSection(),
                            SizedBox(height: 50),
                          ],
                        ),
                      ),
                      // ✅ FooterSection يبقى بدون padding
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
    return Column(
      children: const [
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
  const _NavigationTabs();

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
            Icons.folder_open,
            'Available Requests',
            inactiveColor,
            true,
                () {
              // ✅ الانتقال إلى صفحة الطلبات المتاحة
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AvailableRequestsPage(),
                ),
              );
            },
          ),
          _buildTabItem(
            context,
            Icons.calendar_today,
            'Schedule',
            inactiveColor,
            false,
                () {
              // TODO: استدعاء صفحة الجدول
            },
          ),
          _buildTabItem(
            context,
            Icons.person,
            'Profile',
            inactiveColor, // تغيير اللون عند النقر
            false,
                () {
              // TODO: استدعاء صفحة الملف الشخصي
            },
            isActive: true,
          ),
        ],
      ),
    );
  }

  Widget _buildTabItem(
      BuildContext context,
      IconData icon,
      String label,
      Color color,
      bool hasBadge,
      VoidCallback onTap, {
        bool isActive = false,
      }
      ) {
    const Color activeColor = Color(0xFF4C75F2);

    Widget iconWidget = Icon(icon, color: isActive ? activeColor : color, size: 20);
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
        onTap: onTap, // ✅ استخدم الدالة الممررة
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
                  borderRadius: BorderRadius.circular(10)),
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
                  borderRadius: BorderRadius.circular(10)),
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
          'Provider Profile',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: Color(0xFF333333),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'This section will allow you to manage your provider profile and qualifications.',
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