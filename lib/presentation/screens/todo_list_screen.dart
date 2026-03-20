import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers/todo_providers.dart';
import '../widgets/todo_item.dart';
import '../widgets/todo_form.dart';

/// Main screen for displaying the todo list
class TodoListScreen extends ConsumerWidget {
  const TodoListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todosAsync = ref.watch(filteredTodosCountProvider);
    final filter = ref.watch(todoFilterProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tasks'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        children: [
          // Filter buttons
          _buildFilterBar(context, ref, filter),
          // Todo list
          Expanded(child: _buildTodoList(context, ref)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTodoDialog(context, ref),
        tooltip: 'Add Task',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildFilterBar(
    BuildContext context,
    WidgetRef ref,
    TodoFilter filter,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _FilterButton(
            label: 'All',
            isSelected: filter == TodoFilter.all,
            onTap: () =>
                ref.read(todoFilterProvider.notifier).state = TodoFilter.all,
          ),
          const SizedBox(width: 8),
          _FilterButton(
            label: 'Active',
            isSelected: filter == TodoFilter.active,
            onTap: () =>
                ref.read(todoFilterProvider.notifier).state = TodoFilter.active,
          ),
          const SizedBox(width: 8),
          _FilterButton(
            label: 'Completed',
            isSelected: filter == TodoFilter.completed,
            onTap: () => ref.read(todoFilterProvider.notifier).state =
                TodoFilter.completed,
          ),
        ],
      ),
    );
  }

  Widget _buildTodoList(BuildContext context, WidgetRef ref) {
    final todosAsync = ref.watch(filteredTodosProvider);

    return todosAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text('Error: $error'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => ref.read(todoListProvider.notifier).loadTodos(),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
      data: (todos) {
        if (todos.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.task_alt,
                  size: 64,
                  color: Theme.of(context).colorScheme.primary.withAlpha(128),
                ),
                const SizedBox(height: 16),
                Text(
                  'No tasks yet',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'Tap + to add a new task',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => ref.read(todoListProvider.notifier).loadTodos(),
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 80),
            itemCount: todos.length,
            itemBuilder: (context, index) {
              final todo = todos[index];
              return TodoItem(
                todo: todo,
                onToggle: () => ref
                    .read(todoListProvider.notifier)
                    .toggleCompletion(todo.id),
                onDelete: () => _confirmDelete(context, ref, todo.id),
                onEdit: () => _showEditTodoDialog(context, ref, todo),
              );
            },
          ),
        );
      },
    );
  }

  void _showAddTodoDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => TodoFormDialog(
        onSubmit: (title, description) async {
          final success = await ref
              .read(todoListProvider.notifier)
              .createTodo(title: title, description: description);
          if (success && context.mounted) {
            Navigator.of(context).pop();
          }
        },
      ),
    );
  }

  void _showEditTodoDialog(BuildContext context, WidgetRef ref, dynamic todo) {
    showDialog(
      context: context,
      builder: (context) => TodoFormDialog(
        initialTitle: todo.title,
        initialDescription: todo.description,
        isEditing: true,
        onSubmit: (title, description) async {
          final updatedTodo = todo.copyWith(
            title: title,
            description: description,
          );
          final success = await ref
              .read(todoListProvider.notifier)
              .updateTodo(updatedTodo);
          if (success && context.mounted) {
            Navigator.of(context).pop();
          }
        },
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task'),
        content: const Text('Are you sure you want to delete this task?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await ref.read(todoListProvider.notifier).deleteTodo(id);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _FilterButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? Theme.of(context).colorScheme.primary
              : Colors.grey[200],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey[700],
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

/// Provider for filtered todos count (separate for display)
final filteredTodosCountProvider = Provider<AsyncValue<int>>((ref) {
  final todosAsync = ref.watch(filteredTodosProvider);
  return todosAsync.whenData((todos) => todos.length);
});
