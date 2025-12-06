import 'package:get_it/get_it.dart';
import 'bloc/task_bloc.dart';
import 'bloc/auth_bloc.dart';
import 'services/auth_service.dart';

final getIt = GetIt.instance;

void setupServiceLocator() {
  if (!getIt.isRegistered<TaskBloc>()) {
    getIt.registerLazySingleton<TaskBloc>(() => TaskBloc());
  }
  if (!getIt.isRegistered<AuthService>()) {
    getIt.registerLazySingleton<AuthService>(() => AuthService());
  }
  if (!getIt.isRegistered<AuthBloc>()) {
    getIt.registerFactory<AuthBloc>(() => AuthBloc(authService: getIt<AuthService>()));
  }
}
