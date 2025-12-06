import 'package:get_it/get_it.dart';
import 'bloc/task_bloc.dart';

final getIt = GetIt.instance;

void setupServiceLocator() {
  if (!getIt.isRegistered<TaskBloc>()) {
    getIt.registerLazySingleton<TaskBloc>(() => TaskBloc());
  }
}
