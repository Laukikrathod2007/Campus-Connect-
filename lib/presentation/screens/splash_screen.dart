import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/utils/animations.dart';
import '../../core/theme/app_theme.dart';
import '../providers/auth_provider.dart';
import 'login_screen.dart';
import 'bottom_nav.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleNavigation(AsyncValue<dynamic> authState) async {
    // Wait for at least the animation duration
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    authState.when(
      data: (user) async {
        debugPrint('Splash: Auth state received. User: ${user?.id}');
        if (user != null) {
          try {
            await ref.read(currentUserProvider.future).timeout(const Duration(seconds: 5));
            if (mounted) {
              Navigator.of(context).pushReplacement(
                PageTransitions.createFadeRoute(const BottomNav()),
              );
            }
          } catch (e) {
            debugPrint('Splash: Profile load timeout/error: $e');
            if (mounted) {
              Navigator.of(context).pushReplacement(
                PageTransitions.createFadeRoute(const BottomNav()),
              );
            }
          }
        } else {
          debugPrint('Splash: No user found, moving to Login');
          if (mounted) {
            Navigator.of(context).pushReplacement(
              PageTransitions.createFadeRoute(const LoginScreen()),
            );
          }
        }
      },
      loading: () => debugPrint('Splash: Auth state is still loading...'),
      error: (e, stack) {
        debugPrint('Splash: Auth error: $e');
        if (mounted) {
          Navigator.of(context).pushReplacement(
            PageTransitions.createFadeRoute(const LoginScreen()),
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Reactively listen to auth state
    ref.listen<AsyncValue<dynamic>>(authStateProvider, (previous, next) {
      _handleNavigation(next);
    });

    // Also handle initial state if it's already available
    final initialAuthState = ref.read(authStateProvider);
    if (initialAuthState.hasValue || initialAuthState.hasError) {
      Future.microtask(() => _handleNavigation(initialAuthState));
    }

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo with scale animation
                Transform.scale(
                  scale: _scaleAnimation.value,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryBlue.withOpacity(0.2),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.auto_awesome,
                      size: 60,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                // App name with fade animation
                Opacity(
                  opacity: _fadeAnimation.value,
                  child: Column(
                    children: [
                      Text(
                        'Campus Connect',
                        style: Theme.of(context).textTheme.displayLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Connect. Collaborate. Campus.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                               color: AppTheme.textSecondary,
                            ),
                      ),
                      const SizedBox(height: 40),
                      // Progress indicator
                      const SizedBox(
                        width: 200,
                        child: LinearProgressIndicator(
                          backgroundColor: AppTheme.dividerColor,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppTheme.primaryBlue,
                          ),
                          minHeight: 2,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'v1.0 Production',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.textLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
