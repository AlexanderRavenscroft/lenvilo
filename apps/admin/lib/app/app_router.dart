import 'package:admin/pages/admin_shell.dart';
import 'package:go_router/go_router.dart';

GoRouter createAppRouter() {
  return GoRouter(
    routes: [
      GoRoute(
        path: '/',
        redirect: (_, _) {
          return AdminSection.orders.path;
        },
      ),
      ShellRoute(
        builder: (_, state, child) {
          return AdminShell(
            section: AdminSection.values.firstWhere((section) {
              return section.path == state.uri.path;
            }),
            child: child,
          );
        },
        routes: [
          for (final section in AdminSection.values)
            GoRoute(
              path: section.path,
              pageBuilder: (_, state) {
                return NoTransitionPage(
                  key: state.pageKey,
                  child: section.page,
                );
              },
            ),
        ],
      ),
    ],
  );
}
