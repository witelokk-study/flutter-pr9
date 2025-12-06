import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'screen/home.dart';
import 'screen/tasks.dart';
import 'screen/calendar.dart';
import 'screen/task_detail.dart';
import 'screen/stats.dart';
import 'screen/auth_screen.dart';
import 'service_locator.dart';
import 'bloc/task_bloc.dart';
import 'bloc/auth_bloc.dart';
import 'bloc/auth_event.dart';

void main() {
  setupServiceLocator();
  runApp(TaskPlannerApp());
}

class TaskPlannerApp extends StatelessWidget {
  TaskPlannerApp({super.key});
  TaskBloc get taskBloc => getIt<TaskBloc>();
  AuthBloc get authBloc => getIt<AuthBloc>()..add(const CheckAccount());
  late final GoRouter _router = GoRouter(
    initialLocation: '/auth',
    routes: [
      GoRoute(
        path: '/auth',
        name: 'auth',
        builder: (context, state) => const AuthScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) {
          final loc = state.location;
          int selected = 0;
          if (loc.startsWith('/tasks')) selected = 1;
          else if (loc.startsWith('/calendar')) selected = 2;
          else if (loc.startsWith('/stats')) selected = 3;

          final paths = ['/', '/tasks', '/calendar', '/stats'];

          return Scaffold(
            body: child,
            bottomNavigationBar: BottomNavigationBar(
              currentIndex: selected,
              onTap: (i) {
                final path = (i >= 0 && i < paths.length) ? paths[i] : '/';
                context.go(path);
              },
              type: BottomNavigationBarType.fixed,
              items: const [
                BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Главная'),
                BottomNavigationBarItem(icon: Icon(Icons.list), label: 'Задачи'),
                BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: 'Календарь'),
                BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Статистика'),
              ],
            ),
          );
        },
        routes: [
          GoRoute(
            path: '/',
            name: 'home',
            pageBuilder: (context, state) => NoTransitionPage(child: HomeScreen()),
          ),
          GoRoute(
            path: '/tasks',
            name: 'tasks',
            pageBuilder: (context, state) => NoTransitionPage(child: TasksScreen()),
          ),
          GoRoute(
            path: '/calendar',
            name: 'calendar',
            pageBuilder: (context, state) => NoTransitionPage(child: CalendarScreen()),
          ),
          GoRoute(
            path: '/stats',
            name: 'stats',
            pageBuilder: (context, state) => NoTransitionPage(child: StatsScreen()),
          ),
          GoRoute(
            path: '/task/:taskIndex',
            name: 'taskDetail',
            builder: (context, state) {
              final idx = int.tryParse(state.pathParameters['taskIndex'] ?? '-1') ?? -1;
              return TaskDetailScreen(taskIndex: idx);
            },
          ),
        ],
      ),
      
    ],
  );

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: taskBloc),
        BlocProvider.value(value: authBloc),
      ],
      child: MaterialApp.router(
        title: 'Task Planner',
        theme: ThemeData(primarySwatch: Colors.blue),
        routerConfig: _router,
      ),
    );
  }
}
