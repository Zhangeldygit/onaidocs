import 'package:go_router/go_router.dart';
import '../../core/storage/storage_service.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/home/presentation/pages/main_screen.dart';
import '../../features/tasks/presentation/pages/task_detail_page.dart';
import '../../features/tasks/presentation/pages/task_form_page.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: StorageService.isLoggedIn ? '/home' : '/login',
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
      GoRoute(path: '/home', builder: (context, state) => const MainScreen()),
      GoRoute(path: '/tasks', redirect: (context, state) => '/home'),
      // Specific routes must come before parameterized routes
      GoRoute(
        path: '/tasks/new',
        builder: (context, state) => const TaskFormPage(),
      ),
      GoRoute(
        path: '/tasks/:id/edit',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return TaskFormPage(taskId: id);
        },
      ),
      GoRoute(
        path: '/tasks/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return TaskDetailPage(taskId: id);
        },
      ),
    ],
  );
}
