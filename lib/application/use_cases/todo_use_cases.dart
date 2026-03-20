import '../../core/errors/failures.dart';
import '../../core/errors/result.dart';
import '../../domain/entities/todo.dart';
import '../../domain/repositories/todo_repository.dart';

/// Use case for getting all todos
class GetAllTodosUseCase {
  final TodoRepository _repository;

  GetAllTodosUseCase(this._repository);

  Future<Result<List<Todo>>> call() async {
    return await _repository.getAllTodos();
  }
}

/// Use case for getting a single todo by id
class GetTodoByIdUseCase {
  final TodoRepository _repository;

  GetTodoByIdUseCase(this._repository);

  Future<Result<Todo>> call(String id) async {
    return await _repository.getTodoById(id);
  }
}

/// Use case for creating a new todo
class CreateTodoUseCase {
  final TodoRepository _repository;

  CreateTodoUseCase(this._repository);

  Future<Result<Todo>> call({
    required String title,
    required String description,
  }) async {
    // Validate input
    if (title.trim().isEmpty) {
      return Result.failure(
        const ValidationFailure(message: 'Title cannot be empty'),
      );
    }

    return await _repository.createTodo(
      title: title.trim(),
      description: description.trim(),
    );
  }
}

/// Use case for updating a todo
class UpdateTodoUseCase {
  final TodoRepository _repository;

  UpdateTodoUseCase(this._repository);

  Future<Result<Todo>> call(Todo todo) async {
    // Validate input
    if (todo.title.trim().isEmpty) {
      return Result.failure(
        const ValidationFailure(message: 'Title cannot be empty'),
      );
    }

    return await _repository.updateTodo(todo);
  }
}

/// Use case for deleting a todo
class DeleteTodoUseCase {
  final TodoRepository _repository;

  DeleteTodoUseCase(this._repository);

  Future<Result<void>> call(String id) async {
    return await _repository.deleteTodo(id);
  }
}

/// Use case for toggling todo completion
class ToggleTodoCompletionUseCase {
  final TodoRepository _repository;

  ToggleTodoCompletionUseCase(this._repository);

  Future<Result<Todo>> call(String id) async {
    return await _repository.toggleTodoCompletion(id);
  }
}
