import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import '../../modules/common/widgets/offline_banner.dart';

// Placeholders for screens
import '../../modules/dashboard/dashboard_screen.dart';
import '../../modules/resume/resume_list_screen.dart';
import '../../modules/resume/resume_builder_screen.dart';
import '../../modules/applications/application_list_screen.dart';
import '../../modules/applications/add_application_screen.dart';
import '../../modules/applications/application_details_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _shellNavigatorKey = GlobalKey<NavigatorState>();

class AppRouter {
  static final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    routes: [
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) {
          // In a real app, this would be a Scaffold with a BottomNavigationBar
          // For simplicity and modularity, we use a placeholder or the actual implementation
          return AppScaffold(child: child);
        },
        routes: [
          GoRoute(
            path: '/',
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
    return Scaffold(
      body: OfflineBanner(child: child),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _calculateSelectedIndex(context),
        onDestinationSelected: (int index) => _onItemTapped(index, context),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.description_outlined), selectedIcon: Icon(Icons.description), label: 'Resumes'),
          NavigationDestination(icon: Icon(Icons.work_outline), selectedIcon: Icon(Icons.work), label: 'Applications'),
        ],
      ),
    );
  }

  static int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.path;
    if (location.startsWith('/resumes')) {
      return 1;
    }
    if (location.startsWith('/applications')) {
      return 2;
    }
    return 0; // Default to dashboard
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/');
        break;
      case 1:
        context.go('/resumes');
        break;
      case 2:
        context.go('/applications');
        break;
    }
  }
}
