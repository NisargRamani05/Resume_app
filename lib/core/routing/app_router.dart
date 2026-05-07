import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../modules/common/widgets/offline_banner.dart';
import '../theme/app_theme.dart';

// Screens
import '../../modules/splash/splash_screen.dart';
import '../../modules/dashboard/dashboard_screen.dart';
import '../../modules/resume/resume_list_screen.dart';
import '../../modules/resume/resume_builder_screen.dart';
import '../../modules/applications/application_list_screen.dart';
import '../../modules/applications/add_application_screen.dart';
import '../../modules/applications/application_details_screen.dart';
import '../../modules/profile/profile_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _shellNavigatorKey = GlobalKey<NavigatorState>();

class AppRouter {
  static final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) {
          return AppScaffold(child: child);
        },
        routes: [
          GoRoute(
            path: '/dashboard',
            name: 'dashboard',
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: '/resumes',
            name: 'resumes',
            builder: (context, state) => const ResumeListScreen(),
            routes: [
              GoRoute(
                path: 'builder',
                name: 'resume_builder',
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) {
                  final resumeId = state.extra as String?;
                  return ResumeBuilderScreen(resumeId: resumeId);
                },
              ),
            ],
          ),
          GoRoute(
            path: '/applications',
            name: 'applications',
            builder: (context, state) => const ApplicationListScreen(),
            routes: [
              GoRoute(
                path: 'add',
                name: 'add_application',
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) => const AddApplicationScreen(),
              ),
              GoRoute(
                path: 'details/:id',
                name: 'application_details',
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) {
                  final id = state.pathParameters['id']!;
                  return ApplicationDetailsScreen(applicationId: id);
                },
              ),
            ],
          ),
          GoRoute(
            path: '/profile',
            name: 'profile',
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
    ],
  );
}

class AppScaffold extends StatelessWidget {
  final Widget child;

  const AppScaffold({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final int selectedIndex = _calculateSelectedIndex(context);

    return Scaffold(
      extendBody: true, // Allows body to go behind bottom nav
      body: OfflineBanner(child: child),
      bottomNavigationBar: SafeArea(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
            border: Border.all(
              color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _NavItem(icon: Icons.dashboard_rounded, label: 'Home', index: 0, selectedIndex: selectedIndex, context: context),
              _NavItem(icon: Icons.description_rounded, label: 'Resumes', index: 1, selectedIndex: selectedIndex, context: context),
              _NavItem(icon: Icons.work_rounded, label: 'Jobs', index: 2, selectedIndex: selectedIndex, context: context),
              _NavItem(icon: Icons.person_rounded, label: 'Profile', index: 3, selectedIndex: selectedIndex, context: context),
            ],
          ),
        ).animate().slideY(begin: 1, duration: 600.ms, curve: Curves.easeOutExpo),
      ),
    );
  }

  static int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.path;
    if (location.startsWith('/resumes')) return 1;
    if (location.startsWith('/applications')) return 2;
    if (location.startsWith('/profile')) return 3;
    return 0; // dashboard
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final int index;
  final int selectedIndex;
  final BuildContext context;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.index,
    required this.selectedIndex,
    required this.context,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = index == selectedIndex;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return GestureDetector(
      onTap: () {
        if (isSelected) return;
        switch (index) {
          case 0: context.go('/dashboard'); break;
          case 1: context.go('/resumes'); break;
          case 2: context.go('/applications'); break;
          case 3: context.go('/profile'); break;
        }
      },
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutQuint,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? primaryColor.withValues(alpha: 0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? primaryColor : Colors.grey.shade500,
              size: 24,
            ).animate(target: isSelected ? 1 : 0).scaleXY(begin: 1, end: 1.1, duration: 200.ms),
            if (isSelected) ...[
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: primaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ).animate().fadeIn(duration: 200.ms).slideX(begin: -0.2),
            ]
          ],
        ),
      ),
    );
  }
}
