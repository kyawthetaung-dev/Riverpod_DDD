import '../../core/errors/failures.dart';
import '../../core/errors/result.dart';
import '../../domain/entities/todo.dart';
import '../../domain/repositories/todo_repository.dart';

/// Implementation of TodoRepository using in-memory storage
/// This is a simple implementation that stores todos in memory
/// In a real application, this would connect to a database or API
class TodoRepositoryImpl implements TodoRepository {
  // In-memory storage for todos
  final Map<String, Todo> _todos = {};

  TodoRepositoryImpl() {
    // Initialize with some sample data
    _initializeSampleData();
  }

  void _initializeSampleData() {
    final sampleTodos = [
      Todo(
        id: '1',
        title: 'Learn Flutter',
        description: 'Study Flutter framework and widgets',
        isCompleted: true,
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        completedAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      Todo(
        id: '2',
        title: 'Understand DDD',
        description: 'Learn Domain Driven Design principles',
        isCompleted: false,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      Todo(
        id: '3',
        title: 'Master Riverpod',
        description: 'Learn Riverpod state management',
        isCompleted: false,
        createdAt: DateTime.now(),
      ),
    ];

    for (final todo in sampleTodos) {
      _todos[todo.id] = todo;
    }
  }

  @override
  Future<Result<List<Todo>>> getAllTodos() async {
    try {
      // Simulate network delay
      await Future.delayed(const Duration(milliseconds: 300));
      final todos = _todos.values.toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return Result.success(todos);
    } catch (e) {
      return Result.failure(
        ServerFailure(message: 'Failed to fetch todos: $e'),
      );
    }
  }

  @override
  Future<Result<Todo>> getTodoById(String id) async {
    try {
      await Future.delayed(const Duration(milliseconds: 100));
      final todo = _todos[id];
      if (todo == null) {
        return Result.failure(
          ServerFailure(message: 'Todo not found', code: 'NOT_FOUND'),
        );
      }
      return Result.success(todo);
    } catch (e) {
      return Result.failure(ServerFailure(message: 'Failed to fetch todo: $e'));
    }
  }

  @override
  Future<Result<Todo>> createTodo({
    required String title,
    required String description,
  }) async {
    try {
      await Future.delayed(const Duration(milliseconds: 200));
      final id = DateTime.now().millisecondsSinceEpoch.toString();
      final todo = Todo.create(id: id, title: title, description: description);
      _todos[id] = todo;
      return Result.success(todo);
    } catch (e) {
      return Result.failure(
        ServerFailure(message: 'Failed to create todo: $e'),
      );
    }
  }

  @override
  Future<Result<Todo>> updateTodo(Todo todo) async {
    try {
      await Future.delayed(const Duration(milliseconds: 200));
      if (!_todos.containsKey(todo.id)) {
        return Result.failure(
          ServerFailure(message: 'Todo not found', code: 'NOT_FOUND'),
        );
      }
      _todos[todo.id] = todo;
      return Result.success(todo);
    } catch (e) {
      return Result.failure(
        ServerFailure(message: 'Failed to update todo: $e'),
      );
    }
  }

  @override
  Future<Result<void>> deleteTodo(String id) async {
    try {
      await Future.delayed(const Duration(milliseconds: 200));
      if (!_todos.containsKey(id)) {
        return Result.failure(
          ServerFailure(message: 'Todo not found', code: 'NOT_FOUND'),
        );
      }
      _todos.remove(id);
      return Result.success(null);
    } catch (e) {
      return Result.failure(
        ServerFailure(message: 'Failed to delete todo: $e'),
      );
    }
  }

  @override
  Future<Result<Todo>> toggleTodoCompletion(String id) async {
    try {
      await Future.delayed(const Duration(milliseconds: 100));
      final todo = _todos[id];
      if (todo == null) {
        return Result.failure(
          ServerFailure(message: 'Todo not found', code: 'NOT_FOUND'),
        );
      }

      final updatedTodo = todo.copyWith(
        isCompleted: !todo.isCompleted,
        completedAt: !todo.isCompleted ? DateTime.now() : null,
      );
      _todos[id] = updatedTodo;
      return Result.success(updatedTodo);
    } catch (e) {
      return Result.failure(
        ServerFailure(message: 'Failed to toggle todo: $e'),
      );
    }
  }
}
