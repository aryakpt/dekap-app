import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:dekap/app/shell/app_shell.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/design_system/preview/design_system_preview.dart';
import 'package:dekap/features/home/presentation/pages/home_page.dart';
import 'package:dekap/features/placeholder/presentation/pages/coming_soon_page.dart';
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
                icon: PhosphorIconsFill.chartLineUp,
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
              builder: (_, __) => ComingSoonPage(
                title: 'Catat',
                icon: PhosphorIconsFill.notePencil,
                tint: (d) => d.clay,
                emptyTitle: 'Catatan harian',
                emptyMessage:
                    'Haid, gejala, gerakan janin, menyusui, dan tidur si kecil akan dicatat di sini.',
              ),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.schedule,
              builder: (_, __) => ComingSoonPage(
                title: 'Jadwal',
                icon: PhosphorIconsFill.calendarHeart,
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
              builder: (_, __) => ComingSoonPage(
                title: 'Profil',
                icon: PhosphorIconsFill.user,
                tint: (d) => d.clay,
                emptyTitle: 'Profil & pengaturan',
                emptyMessage:
                    'Data fase, privasi, dan pengaturan aplikasi akan diatur di sini.',
              ),
            ),
          ]),
        ],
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
