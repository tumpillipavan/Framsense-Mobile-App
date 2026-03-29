import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../theme/app_theme.dart';
import '../../routes/app_router.dart';
import '../../features/auth/domain/auth_notifier.dart';
import '../providers/localization_providers.dart';

class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final currentRoute = GoRouterState.of(context).matchedLocation;
    final tr = ref.watch(translatorProvider);

    return Drawer(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF8FAFC), Colors.white],
          ),
        ),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // Branded Header (Desktop Style)
            _buildBrandedHeader(context, user, tr),
            
            const SizedBox(height: 8),
             _DrawerItem(
              icon: Icons.dashboard_outlined,
              activeIcon: Icons.dashboard,
              title: tr.t('nav.dashboard'),
              route: RoutePaths.dashboard,
              currentRoute: currentRoute,
            ),
            
            _SectionHeader(title: tr.t('nav.farmManagement')),
            _DrawerItem(
              icon: Icons.pets_outlined,
              activeIcon: Icons.pets,
              title: tr.t('nav.livestock'),
              route: RoutePaths.livestock,
              currentRoute: currentRoute,
            ),
            _DrawerItem(
              icon: Icons.agriculture_outlined,
              activeIcon: Icons.agriculture,
              title: tr.t('nav.feed'),
              route: RoutePaths.feed,
              currentRoute: currentRoute,
            ),
            _DrawerItem(
              icon: Icons.assessment_outlined,
              activeIcon: Icons.assessment,
              title: tr.t('nav.yield'),
              route: RoutePaths.yield,
              currentRoute: currentRoute,
            ),
            _DrawerItem(
              icon: Icons.local_hospital_outlined,
              activeIcon: Icons.local_hospital,
              title: tr.t('nav.health'),
              route: RoutePaths.healthRecords,
              currentRoute: currentRoute,
            ),
            _DrawerItem(
              icon: Icons.health_and_safety_outlined,
              activeIcon: Icons.health_and_safety,
              title: tr.t('nav.amu'),
              route: RoutePaths.amuMonitoring,
              currentRoute: currentRoute,
            ),
            
            _SectionHeader(title: tr.t('nav.catalogs')),
             _DrawerItem(
              icon: Icons.medication_outlined,
              activeIcon: Icons.medication,
              title: tr.t('nav.drugs'),
              route: RoutePaths.drugs,
              currentRoute: currentRoute,
            ),
             _DrawerItem(
              icon: Icons.grass_outlined,
              activeIcon: Icons.grass,
              title: tr.t('nav.feeds'),
              route: RoutePaths.feeds,
              currentRoute: currentRoute,
            ),
            _SectionHeader(title: tr.t('nav.insights')),
             _DrawerItem(
              icon: Icons.show_chart,
              activeIcon: Icons.show_chart,
              title: tr.t('nav.yieldInsights'),
              route: RoutePaths.yieldInsights,
              currentRoute: currentRoute,
            ),
             _DrawerItem(
              icon: Icons.pie_chart_outline,
              activeIcon: Icons.pie_chart,
              title: tr.t('nav.feedInsights'),
              route: RoutePaths.feedInsights,
              currentRoute: currentRoute,
            ),
             _DrawerItem(
              icon: Icons.bar_chart,
              activeIcon: Icons.bar_chart,
              title: tr.t('nav.amuInsights'),
              route: RoutePaths.amuInsights,
              currentRoute: currentRoute,
            ),
            _SectionHeader(title: tr.t('nav.tools')),
            _DrawerItem(
              icon: Icons.mic_none,
              activeIcon: Icons.mic,
              title: tr.t('nav.voiceInput'),
              route: RoutePaths.voiceDemo,
              currentRoute: currentRoute,
            ),
            
            const Divider(indent: 16, endIndent: 16, height: 32),
             _DrawerItem(
              icon: Icons.person_outline,
              activeIcon: Icons.person,
              title: tr.t('nav.myProfile'),
              route: RoutePaths.profile,
              currentRoute: currentRoute,
            ),
            
            _DrawerItem(
              icon: Icons.logout,
              activeIcon: Icons.logout,
              title: tr.t('nav.logout'),
              route: 'logout',
              currentRoute: currentRoute,
              isError: true,
              onTap: () async {
                Navigator.pop(context);
                await ref.read(authProvider.notifier).logout();
              },
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildBrandedHeader(BuildContext context, dynamic user, Translator tr) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 60, 24, 24),
      decoration: BoxDecoration(
        color: const Color(0xFF10B981).withOpacity(0.08),
        border: const Border(
          bottom: BorderSide(color: Color(0xFF10B981), width: 0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF10B981).withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [Color(0xFF10B981), Color(0xFF059669)],
              ).createShader(bounds),
              child: const Text(
                '🌾 FarmSense',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: -0.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            tr.t('nav.tagline'),
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          if (user != null) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: const Color(0xFF10B981).withOpacity(0.2),
                  child: Text(
                    user.username.substring(0, 1).toUpperCase(),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF059669),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    user.username,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1E293B),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ],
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
      padding: const EdgeInsets.fromLTRB(28, 24, 16, 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          color: Color(0xFF94A3B8),
          fontWeight: FontWeight.w800,
          fontSize: 11,
          letterSpacing: 1.5,
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String title;
  final String route;
  final String currentRoute;
  final bool isError;
  final VoidCallback? onTap;

  const _DrawerItem({
    required this.icon,
    required this.activeIcon,
    required this.title,
    required this.route,
    required this.currentRoute,
    this.isError = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isActive = currentRoute == route;
    final Color activeColor = isError ? FarmColors.error : const Color(0xFF10B981);
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: InkWell(
        onTap: onTap ?? () {
          Navigator.pop(context);
          context.go(route);
        },
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isActive ? activeColor.withOpacity(0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isActive ? activeColor.withOpacity(0.2) : Colors.transparent,
            ),
          ),
          child: Row(
            children: [
              Icon(
                isActive ? activeIcon : icon,
                color: isActive ? activeColor : (isError ? FarmColors.error : const Color(0xFF64748B)),
                size: 22,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: isActive ? activeColor : (isError ? FarmColors.error : const Color(0xFF1E293B)),
                    fontWeight: isActive ? FontWeight.bold : FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
              if (isActive)
                Container(
                  width: 4,
                  height: 4,
                  decoration: BoxDecoration(
                    color: activeColor,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

