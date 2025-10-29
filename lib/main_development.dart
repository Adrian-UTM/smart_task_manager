import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_task_manager/app/app.dart';
import 'package:smart_task_manager/bootstrap.dart';
import 'package:smart_task_manager/features/tasks/presentation/pages/task_list_page.dart';

void main() {
  bootstrap(() => const ProviderScope(child: App(home: TaskListPage())));
}