import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/security/concealment_controller.dart';
import '../features/calculator/calculator_screen.dart';
import '../features/chat/enatbot_screen.dart';
import '../features/home/home_screen.dart';
import '../features/learn/learn_prevent_screen.dart';
import '../features/more/more_screen.dart';
import '../features/staff/staff_portal_screen.dart';
import '../features/report/all_set_screen.dart';
import '../features/report/report_gbv_screen.dart';
import '../features/services/support_services_screen.dart';
import '../features/sos/emergency_sos_screen.dart';
import '../features/welcome/welcome_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final controller = ref.read(concealmentProvider.notifier);

  final router = GoRouter(
    initialLocation: '/calculator',
    redirect: (context, state) {
      final path = state.uri.path;
      // Calculator, SOS Emergency, and Staff/Provider/Dispatch portals are accessible without survivor PIN.
      if (path == '/calculator' ||
          path == '/sos' ||
          path == '/provider' ||
          path == '/dispatch' ||
          path == '/staff') {
        return null;
      }
      final unlocked = ref.read(concealmentProvider).isUnlocked;
      if (!unlocked) {
        return '/calculator';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/calculator',
        builder: (_, __) => const CalculatorScreen(),
      ),
      GoRoute(
        path: '/welcome',
        builder: (_, __) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (_, __) => const HomeScreen(),
      ),
      GoRoute(
        path: '/chat',
        builder: (_, __) => const EnatBotScreen(),
      ),
      GoRoute(
        path: '/sos',
        builder: (_, __) => const EmergencySosScreen(),
      ),
      GoRoute(
        path: '/services',
        builder: (_, state) => SupportServicesScreen(
          initialType: state.uri.queryParameters['type'],
        ),
      ),
      GoRoute(
        path: '/report',
        builder: (_, state) => ReportGbvScreen(
          serviceId: state.uri.queryParameters['serviceId'],
        ),
      ),
      GoRoute(
        path: '/all-set',
        builder: (_, state) => AllSetScreen(
          code: state.uri.queryParameters['code'] ?? 'K7M-4XQ',
        ),
      ),
      GoRoute(
        path: '/learn',
        builder: (_, state) => LearnPreventScreen(
          initialTopicId: state.uri.queryParameters['topic'],
        ),
      ),
      GoRoute(
        path: '/more',
        builder: (_, __) => const MoreScreen(),
      ),
      GoRoute(
        path: '/staff',
        builder: (_, state) => StaffPortalScreen(
          initialTab: state.uri.queryParameters['tab'],
        ),
      ),
      GoRoute(
        path: '/provider',
        builder: (_, __) => const StaffPortalScreen(initialTab: 'provider'),
      ),
      GoRoute(
        path: '/dispatch',
        builder: (_, __) => const StaffPortalScreen(initialTab: 'dispatch'),
      ),
    ],
  );

  controller.onQuickExitNavigate = () {
    router.go('/calculator');
  };

  return router;
});

