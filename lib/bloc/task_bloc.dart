import 'package:flutter_bloc/flutter_bloc.dart';
import '../task.dart';

sealed class TaskEvent {}

class AddTaskEvent extends TaskEvent {
  final Task task;
  AddTaskEvent(this.task);
}

class UpdateTaskEvent extends TaskEvent {
  final int index;
  final Task task;
  UpdateTaskEvent({required this.index, required this.task});
}

class ToggleTaskCompletionEvent extends TaskEvent {
  final int index;
  final bool completed;
  ToggleTaskCompletionEvent({required this.index, required this.completed});
}

class TaskState {
  final List<Task> tasks;

  const TaskState({this.tasks = const []});

  TaskState copyWith({List<Task>? tasks}) => TaskState(tasks: tasks ?? this.tasks);
}

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  TaskBloc() : super(const TaskState()) {
    on<AddTaskEvent>(_onAddTask);
    on<UpdateTaskEvent>(_onUpdateTask);
    on<ToggleTaskCompletionEvent>(_onToggleCompletion);
  }

  Task? taskAt(int index) => _isIndexValid(index) ? state.tasks[index] : null;

  void _onAddTask(AddTaskEvent event, Emitter<TaskState> emit) {
    emit(state.copyWith(tasks: [...state.tasks, event.task]));
  }

  void _onUpdateTask(UpdateTaskEvent event, Emitter<TaskState> emit) {
    if (!_isIndexValid(event.index)) return;
    final updatedTasks = [...state.tasks]..[event.index] = event.task;
    emit(state.copyWith(tasks: updatedTasks));
  }

  void _onToggleCompletion(ToggleTaskCompletionEvent event, Emitter<TaskState> emit) {
    if (!_isIndexValid(event.index)) return;
    final task = state.tasks[event.index];
    final updatedTasks = [...state.tasks]..[event.index] = task.copyWith(completed: event.completed);
    emit(state.copyWith(tasks: updatedTasks));
  }

  bool _isIndexValid(int index) => index >= 0 && index < state.tasks.length;
}
