import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'home_screen.dart';
import 'clubs_screen.dart';
import 'events_screen.dart';
import 'profile_screen.dart';
import 'admin_panel_screen.dart';
import 'club_admin_panel_screen.dart';
import '../../core/theme/app_theme.dart';
import '../providers/auth_provider.dart';

class BottomNav extends ConsumerStatefulWidget {
  const BottomNav({super.key});

  @override
  ConsumerState<BottomNav> createState() => _BottomNavState();
}

class _BottomNavState extends ConsumerState<BottomNav> with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  late AnimationController _animationController;

  final List<Widget> _screens = [
    const HomeScreen(),
    const ClubsScreen(),
    const EventsScreen(),
    const ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    if (_currentIndex != index) {
      setState(() {
        _currentIndex = index;
      });
      _animationController.reset();
      _animationController.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    final userProfile = ref.watch(currentUserProvider).value;
    final isClubAdmin = userProfile?.role == 'club_admin' || userProfile?.role == 'coordinator';
    final isAdmin = userProfile?.role == 'admin';

    final List<Widget> roleBaseScreens = [
      const HomeScreen(),
      const ClubsScreen(),
      const EventsScreen(),
      if (isAdmin) ...[
        const AdminPanelScreen(),
      ] else if (isClubAdmin) ...[
        // Note: For multi-club admins this might need a selector. For now passing empty to let them pick or default first
        const ClubAdminPanelScreen(clubId: '', clubName: 'My Club'), 
      ],
      const ProfileScreen(),
    ];

    // Readjust index if it exceeds screens length due to rapid state change
    if (_currentIndex >= roleBaseScreens.length) {
      _currentIndex = roleBaseScreens.length - 1;
    }

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: roleBaseScreens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              spreadRadius: 0,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(icon: Icons.home_outlined, activeIcon: Icons.home, label: 'Home', isActive: _currentIndex == 0, onTap: () => _onTabTapped(0)),
                _NavItem(icon: Icons.group_outlined, activeIcon: Icons.group, label: 'Clubs', isActive: _currentIndex == 1, onTap: () => _onTabTapped(1)),
                _NavItem(icon: Icons.event_outlined, activeIcon: Icons.event, label: 'Events', isActive: _currentIndex == 2, onTap: () => _onTabTapped(2)),
                
                if (isAdmin) 
                  _NavItem(icon: Icons.admin_panel_settings_outlined, activeIcon: Icons.admin_panel_settings, label: 'Admin', isActive: _currentIndex == 3, onTap: () => _onTabTapped(3))
                else if (isClubAdmin)
                  _NavItem(icon: Icons.manage_accounts_outlined, activeIcon: Icons.manage_accounts, label: 'Manage', isActive: _currentIndex == 3, onTap: () => _onTabTapped(3)),
                
                _NavItem(
                  icon: Icons.person_outline, 
                  activeIcon: Icons.person, 
                  label: 'Profile', 
                  isActive: _currentIndex == (isAdmin || isClubAdmin ? 4 : 3), 
                  onTap: () => _onTabTapped(isAdmin || isClubAdmin ? 4 : 3)
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isActive ? activeIcon : icon,
                  color: isActive ? AppTheme.primaryBlue : AppTheme.textSecondary,
                  size: 24,
                ),
                const SizedBox(height: 3),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                    color: isActive ? AppTheme.primaryBlue : AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
