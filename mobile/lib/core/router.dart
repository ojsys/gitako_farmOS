import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/copilot/copilot_screen.dart';
import '../features/enterprises/enterprise_detail_screen.dart';
import '../features/enterprises/enterprise_list_screen.dart';
import '../features/enterprises/livestock_hub_screen.dart';
import '../features/farm/block_design_screen.dart';
import '../features/home/home_screen.dart';
import '../features/inventory/inventory_screen.dart';
import '../features/money/money_screen.dart';
import '../features/more/more_screen.dart';
import '../features/more/parties_screen.dart';
import '../features/more/staff_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/reports/reports_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/onboarding/account_type_screen.dart';
import '../features/onboarding/all_set_screen.dart';
import '../features/onboarding/auth_choice_screen.dart';
import '../features/onboarding/email_screen.dart';
import '../features/onboarding/enterprises_screen.dart';
import '../features/onboarding/farm_location_screen.dart';
import '../features/onboarding/farm_name_screen.dart';
import '../features/onboarding/invite_staff_screen.dart';
import '../features/onboarding/kyc_screen.dart';
import '../features/onboarding/language_screen.dart';
import '../features/onboarding/otp_screen.dart';
import '../features/onboarding/phone_screen.dart';
import '../features/onboarding/splash_screen.dart';
import '../features/onboarding/welcome_screen.dart';
import '../features/plan/new_season_screen.dart';
import '../features/plan/plan_screen.dart';
import '../features/record/pick_activity_screen.dart';
import '../features/record/review_screen.dart';
import '../features/record/saved_screen.dart';
import '../features/record/speak_screen.dart';
import '../features/records/records_screen.dart';
import '../features/sync/conflict_resolver_screen.dart';
import '../features/sync/sync_status_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (_, __) => const SplashScreen()),
      // Auth + welcome
      GoRoute(path: '/onboarding/language', builder: (_, __) => const LanguageScreen()),
      GoRoute(path: '/settings/language', builder: (_, __) => const LanguageScreen(isSettings: true)),
      GoRoute(path: '/onboarding/auth-choice', builder: (_, __) => const AuthChoiceScreen()),
      GoRoute(path: '/onboarding/email', builder: (_, __) => const EmailScreen()),
      GoRoute(path: '/onboarding/phone', builder: (_, __) => const PhoneScreen()),
      GoRoute(path: '/onboarding/otp', builder: (_, __) => const OtpScreen()),
      GoRoute(path: '/onboarding/welcome', builder: (_, __) => const WelcomeScreen()),
      // Farm setup (M1)
      GoRoute(path: '/onboarding/account-type', builder: (_, __) => const AccountTypeScreen()),
      GoRoute(path: '/onboarding/farm-name', builder: (_, __) => const FarmNameScreen()),
      GoRoute(path: '/onboarding/farm-location', builder: (_, __) => const FarmLocationScreen()),
      GoRoute(path: '/onboarding/enterprises', builder: (_, __) => const EnterprisesScreen()),
      GoRoute(path: '/onboarding/kyc', builder: (_, __) => const KycScreen()),
      GoRoute(path: '/onboarding/invite-staff', builder: (_, __) => const InviteStaffScreen()),
      GoRoute(path: '/onboarding/all-set', builder: (_, __) => const AllSetScreen()),
      // App
      GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
      GoRoute(
        path: '/reports',
        builder: (_, state) =>
            ReportsScreen(initialEnterpriseId: state.uri.queryParameters['enterprise']),
      ),
      GoRoute(path: '/sync', builder: (_, __) => const SyncStatusScreen()),
      GoRoute(path: '/sync/conflicts', builder: (_, __) => const ConflictResolverScreen()),
      GoRoute(path: '/farm/blocks', builder: (_, __) => const BlockDesignScreen()),
      // Record activity (M2)
      GoRoute(path: '/record/pick', builder: (_, __) => const PickActivityScreen()),
      GoRoute(path: '/record/speak', builder: (_, __) => const SpeakScreen()),
      GoRoute(path: '/record/review', builder: (_, __) => const ReviewScreen()),
      GoRoute(path: '/record/saved', builder: (_, __) => const SavedScreen()),
      // Records list
      GoRoute(path: '/records', builder: (_, __) => const RecordsScreen()),
      // More
      GoRoute(path: '/more', builder: (_, __) => const MoreScreen()),
      GoRoute(path: '/more/parties', builder: (_, __) => const PartiesScreen()),
      GoRoute(path: '/more/staff', builder: (_, __) => const StaffScreen()),
      // Notifications inbox (M8)
      GoRoute(path: '/notifications', builder: (_, __) => const NotificationsScreen()),
      // AI Co-Pilot (M12)
      GoRoute(path: '/copilot', builder: (_, __) => const CopilotScreen()),
      // Settings & privacy
      GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
      // Inventory (M4)
      GoRoute(path: '/inventory', builder: (_, __) => const InventoryScreen()),
      // Money (M5)
      GoRoute(path: '/money', builder: (_, __) => const MoneyScreen()),
      // Plan (M2 + M3 forward view)
      GoRoute(
        path: '/plan',
        builder: (_, state) =>
            PlanScreen(initialEnterpriseId: state.uri.queryParameters['enterprise']),
      ),
      // Plan a new season (create crop enterprise + auto-generate tasks)
      GoRoute(path: '/plan/new', builder: (_, __) => const NewSeasonScreen()),
      // Enterprise list
      GoRoute(path: '/enterprises', builder: (_, __) => const EnterpriseListScreen()),
      // Livestock hub (animal-focused view across flocks, herds, ponds)
      GoRoute(path: '/livestock', builder: (_, __) => const LivestockHubScreen()),
      // Enterprise detail (metrics + activities)
      GoRoute(
        path: '/enterprises/:id',
        builder: (_, state) =>
            EnterpriseDetailScreen(enterpriseId: state.pathParameters['id']!),
      ),
    ],
  );
});
