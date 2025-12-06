import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../task.dart';
import '../bloc/task_bloc.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final tasks = context.select((TaskBloc bloc) => bloc.state.tasks);
    DateTime today = DateTime.now();
    List<Task> todayTasks = tasks
        .where((task) =>
            task.date.day == today.day &&
            task.date.month == today.month &&
            task.date.year == today.year)
        .toList();
    return Scaffold(
      appBar: AppBar(title: Text('Task Planner')),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          Text('Задачи на сегодня',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          SizedBox(height: 16),
          ...todayTasks.map((task) {
            final idx = tasks.indexOf(task);
            return ListTile(
              leading: Checkbox(
                value: task.completed,
                onChanged: (val) {
                  context.read<TaskBloc>().add(
                        ToggleTaskCompletionEvent(index: idx, completed: val ?? false),
                      );
                },
              ),
              title: Text(task.title),
              subtitle: Text(task.description),
              onTap: () => context.push('/task/$idx'),
            );
          }),
          if (todayTasks.isEmpty) Center(child: Text('Сегодня задач нет!')),
        ],
      ),
    );
  }
}
