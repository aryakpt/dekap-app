import 'package:dekap/design_system/design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:dekap/app/shell/app_shell.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/design_system/preview/design_system_preview.dart';
import 'package:dekap/features/cycle/presentation/pages/cycle_page.dart';
import 'package:dekap/features/cycle/presentation/pages/period_form_page.dart';
import 'package:dekap/features/home/presentation/pages/home_page.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/placeholder/presentation/pages/coming_soon_page.dart';
import 'package:dekap/features/profile/presentation/pages/choose_phase_page.dart';
import 'package:dekap/features/profile/presentation/pages/edit_phase_page.dart';
import 'package:dekap/features/profile/presentation/pages/profile_page.dart';
import 'package:dekap/features/profile/presentation/pages/switch_phase_page.dart';
import 'package:dekap/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:dekap/features/onboarding/presentation/pages/consent_page.dart';
import 'package:dekap/features/onboarding/presentation/pages/phase_data_page.dart';
import 'package:dekap/features/onboarding/presentation/pages/phase_page.dart';
import 'package:dekap/features/onboarding/presentation/pages/premature_info_page.dart';
import 'package:dekap/features/onboarding/presentation/pages/welcome_page.dart';
import 'package:dekap/app/routes.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: Routes.home,
    redirect: (context, state) {
      final loc = state.matchedLocation;
      if (loc == Routes.designSystem) return null;
      final done = ref.read(savedProfileProvider) != null;
      final inOnboarding =
          loc == Routes.welcome || loc.startsWith('/onboarding');
      if (!done && !inOnboarding) return Routes.welcome;
      if (done && inOnboarding) return Routes.home;
      return null;
    },
    routes: [
      GoRoute(path: Routes.welcome, builder: (_, __) => const WelcomePage()),
      GoRoute(path: Routes.consent, builder: (_, __) => const ConsentPage()),
      GoRoute(path: Routes.phase, builder: (_, __) => const PhasePage()),
      GoRoute(
          path: Routes.phaseData, builder: (_, __) => const PhaseDataPage()),
      GoRoute(
          path: Routes.premature,
          builder: (_, __) => const PrematureInfoPage()),
      StatefulShellRoute.indexedStack(
        builder: (_, __, shell) => AppShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.home, builder: (_, __) => const HomePage()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.charts,
              builder: (_, __) => ComingSoonPage(
                title: 'Grafik',
                icon: DekapIcons.chartLineUpFill,
                tint: (d) => d.sage,
                emptyTitle: 'Grafik pertumbuhan',
                emptyMessage:
                    'Pola siklus dan kurva tumbuh kembang akan muncul setelah ada catatan.',
              ),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.log,
              builder: (_, __) => Consumer(
                builder: (_, ref, __) =>
                    ref.watch(savedProfileProvider)?.phase == Phase.promil
                        ? const CyclePage()
                        : ComingSoonPage(
                            title: 'Catat',
                            icon: DekapIcons.notePencilFill,
                            tint: (d) => d.clay,
                            emptyTitle: 'Catatan harian',
                            emptyMessage:
                                'Gerakan janin, menyusui, dan tidur si kecil akan dicatat di sini.',
                          ),
              ),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.schedule,
              builder: (_, __) => ComingSoonPage(
                title: 'Jadwal',
                icon: DekapIcons.calendarHeartFill,
                tint: (d) => d.peach,
                emptyTitle: 'Jadwal & pengingat',
                emptyMessage:
                    'Kontrol kehamilan, imunisasi, dan pengingat lainnya akan tampil di sini.',
              ),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.profile,
              builder: (_, __) => const ProfilePage(),
            ),
          ]),
        ],
      ),
      GoRoute(
        path: Routes.periodForm,
        redirect: (_, __) =>
            ref.read(savedProfileProvider)?.phase == Phase.promil
                ? null
                : Routes.home,
        builder: (_, state) => PeriodFormPage(
            args: state.extra as PeriodFormArgs? ?? const PeriodFormArgs()),
      ),
      GoRoute(
          path: Routes.editPhase, builder: (_, __) => const EditPhasePage()),
      GoRoute(
          path: Routes.switchPhase,
          builder: (_, __) => const ChoosePhasePage()),
      GoRoute(
        path: Routes.switchPhaseData(':phase'),
        redirect: (_, state) =>
            Phase.values.asNameMap().containsKey(state.pathParameters['phase'])
                ? null
                : Routes.switchPhase,
        builder: (_, state) => SwitchPhasePage(
            target: Phase.values.byName(state.pathParameters['phase']!)),
      ),
      GoRoute(
        path: Routes.designSystem,
        builder: (_, __) => Consumer(
          builder: (context, ref, _) => DesignSystemPreview(
            themeMode: ref.watch(themeModeProvider),
            onThemeModeChanged: ref.read(themeModeProvider.notifier).set,
          ),
        ),
      ),
    ],
  );
});
