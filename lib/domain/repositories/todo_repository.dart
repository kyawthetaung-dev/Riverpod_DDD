import '../../core/errors/result.dart';
import '../entities/todo.dart';

/// Repository interface for Todo operations
/// This defines the contract that the infrastructure layer must implement
/// Following DDD, the domain layer defines the interface, not the implementation
abstract class TodoRepository {
  /// Get all todos
  Future<Result<List<Todo>>> getAllTodos();

  /// Get a single todo by id
  Future<Result<Todo>> getTodoById(String id);

  /// Create a new todo
  Future<Result<Todo>> createTodo({
    required String title,
    required String description,
  });

  /// Update an existing todo
  Future<Result<Todo>> updateTodo(Todo todo);

  /// Delete a todo by id
  Future<Result<void>> deleteTodo(String id);

  /// Toggle todo completion status
  Future<Result<Todo>> toggleTodoCompletion(String id);
}
