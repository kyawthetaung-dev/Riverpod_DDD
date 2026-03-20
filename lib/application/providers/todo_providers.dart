import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/todo.dart';
import '../../domain/repositories/todo_repository.dart';
import '../../infrastructure/repositories/todo_repository_impl.dart';
import '../use_cases/todo_use_cases.dart';

/// Provider for the TodoRepository
/// Uses a factory provider that creates a new instance each time
final todoRepositoryProvider = Provider<TodoRepository>((ref) {
  return TodoRepositoryImpl();
});

/// Provider for GetAllTodosUseCase
final getAllTodosUseCaseProvider = Provider<GetAllTodosUseCase>((ref) {
  return GetAllTodosUseCase(ref.watch(todoRepositoryProvider));
});

/// Provider for GetTodoByIdUseCase
final getTodoByIdUseCaseProvider = Provider<GetTodoByIdUseCase>((ref) {
  return GetTodoByIdUseCase(ref.watch(todoRepositoryProvider));
});

/// Provider for CreateTodoUseCase
final createTodoUseCaseProvider = Provider<CreateTodoUseCase>((ref) {
  return CreateTodoUseCase(ref.watch(todoRepositoryProvider));
});

/// Provider for UpdateTodoUseCase
final updateTodoUseCaseProvider = Provider<UpdateTodoUseCase>((ref) {
  return UpdateTodoUseCase(ref.watch(todoRepositoryProvider));
});

/// Provider for DeleteTodoUseCase
final deleteTodoUseCaseProvider = Provider<DeleteTodoUseCase>((ref) {
  return DeleteTodoUseCase(ref.watch(todoRepositoryProvider));
});

/// Provider for ToggleTodoCompletionUseCase
final toggleTodoCompletionUseCaseProvider =
    Provider<ToggleTodoCompletionUseCase>((ref) {
      return ToggleTodoCompletionUseCase(ref.watch(todoRepositoryProvider));
    });

/// State notifier for managing todo list state
class TodoListNotifier extends StateNotifier<AsyncValue<List<Todo>>> {
  final GetAllTodosUseCase _getAllTodos;
  final CreateTodoUseCase _createTodo;
  final UpdateTodoUseCase _updateTodo;
  final DeleteTodoUseCase _deleteTodo;
  final ToggleTodoCompletionUseCase _toggleCompletion;

  TodoListNotifier({
    required GetAllTodosUseCase getAllTodos,
    required CreateTodoUseCase createTodo,
    required UpdateTodoUseCase updateTodo,
    required DeleteTodoUseCase deleteTodo,
    required ToggleTodoCompletionUseCase toggleCompletion,
  }) : _getAllTodos = getAllTodos,
       _createTodo = createTodo,
       _updateTodo = updateTodo,
       _deleteTodo = deleteTodo,
       _toggleCompletion = toggleCompletion,
       super(const AsyncValue.loading()) {
    loadTodos();
  }

  /// Load all todos
  Future<void> loadTodos() async {
    state = const AsyncValue.loading();
    final result = await _getAllTodos();
    result.fold(
      onSuccess: (todos) => state = AsyncValue.data(todos),
      onFailure: (failure) =>
          state = AsyncValue.error(failure, StackTrace.current),
    );
  }

  /// Create a new todo
  Future<bool> createTodo({
    required String title,
    required String description,
  }) async {
    final result = await _createTodo(title: title, description: description);

    return result.fold(
      onSuccess: (_) {
        loadTodos();
        return true;
      },
      onFailure: (_) => false,
    );
  }

  /// Update an existing todo
  Future<bool> updateTodo(Todo todo) async {
    final result = await _updateTodo(todo);

    return result.fold(
      onSuccess: (_) {
        loadTodos();
        return true;
      },
      onFailure: (_) => false,
    );
  }

  /// Delete a todo
  Future<bool> deleteTodo(String id) async {
    final result = await _deleteTodo(id);

    return result.fold(
      onSuccess: (_) {
        loadTodos();
        return true;
      },
      onFailure: (_) => false,
    );
  }

  /// Toggle todo completion
  Future<bool> toggleCompletion(String id) async {
    final result = await _toggleCompletion(id);

    return result.fold(
      onSuccess: (_) {
        loadTodos();
        return true;
      },
      onFailure: (_) => false,
    );
  }
}

/// Provider for TodoListNotifier
final todoListProvider =
    StateNotifierProvider<TodoListNotifier, AsyncValue<List<Todo>>>((ref) {
      return TodoListNotifier(
        getAllTodos: ref.watch(getAllTodosUseCaseProvider),
        createTodo: ref.watch(createTodoUseCaseProvider),
        updateTodo: ref.watch(updateTodoUseCaseProvider),
        deleteTodo: ref.watch(deleteTodoUseCaseProvider),
        toggleCompletion: ref.watch(toggleTodoCompletionUseCaseProvider),
      );
    });

/// Provider for the current todo filter
enum TodoFilter { all, active, completed }

final todoFilterProvider = StateProvider<TodoFilter>((ref) => TodoFilter.all);

/// Provider for filtered todos
final filteredTodosProvider = Provider<AsyncValue<List<Todo>>>((ref) {
  final todosAsync = ref.watch(todoListProvider);
  final filter = ref.watch(todoFilterProvider);

  return todosAsync.whenData((todos) {
    switch (filter) {
      case TodoFilter.all:
        return todos;
      case TodoFilter.active:
        return todos.where((todo) => !todo.isCompleted).toList();
      case TodoFilter.completed:
        return todos.where((todo) => todo.isCompleted).toList();
    }
  });
});

/// Provider for pending todos count
final pendingTodosCountProvider = Provider<int>((ref) {
  final todosAsync = ref.watch(todoListProvider);
  return todosAsync.maybeWhen(
    data: (todos) => todos.where((todo) => !todo.isCompleted).length,
    orElse: () => 0,
  );
});
