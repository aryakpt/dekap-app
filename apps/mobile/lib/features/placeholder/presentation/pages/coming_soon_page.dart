import 'package:dekap/app/routes.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class ComingSoonPage extends StatelessWidget {
  const ComingSoonPage(
      {super.key,
      required this.title,
      required this.icon,
      required this.tint,
      required this.emptyTitle,
      required this.emptyMessage});

  final String title;
  final IconData icon;
  final DekapTint Function(DekapDecor decor) tint;
  final String emptyTitle;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    return Scaffold(
      body: DekapBackdrop(
        intensity: 0.6,
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    DekapSpace.s5, DekapSpace.s4, DekapSpace.s5, 0),
                child: Text(title,
                    style: DekapType.h1.copyWith(color: c.foreground)),
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.only(
                        bottom: MediaQuery.paddingOf(context).bottom),
                    child: EmptyState(
                      icon: icon,
                      tint: tint(context.dekapDecor),
                      title: emptyTitle,
                      message: emptyMessage,
                      action: OutlinedButton(
                          onPressed: () => context.go(Routes.log),
                          child: const Text('Buka tab Catat')),
                    ),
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
