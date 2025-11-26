import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/presentation/bloc/auth_bloc.dart';
import '../features/tasks/presentation/bloc/task_bloc.dart';
import '../features/tasks/presentation/bloc/task_event.dart';
import '../features/tasks/data/repositories/task_repository.dart';
import 'router/app_router.dart';

class OnaidocsApp extends StatelessWidget {
  const OnaidocsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthBloc()),
        BlocProvider(
          create: (_) => TaskBloc(
            repository: TaskRepository(),
          )..add(LoadTasksEvent()),
        ),
      ],
      child: MaterialApp.router(
        title: 'Onaidocs',
        theme: AppTheme.lightTheme,
        routerConfig: AppRouter.router,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

