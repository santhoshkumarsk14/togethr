import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/services/todo_service.dart';
import '../../core/models/todo_model.dart';

class TodoListScreen extends StatelessWidget {
  final String coupleId;
  const TodoListScreen({required this.coupleId, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shared To-Do List')),
      body: StreamBuilder<List<TodoModel>>(
        stream: TodoService().getTodos(coupleId),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: \\${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final todos = snapshot.data!;
          if (todos.isEmpty) {
            return const Center(child: Text('No to-dos yet.'));
          }
          return ListView.builder(
            itemCount: todos.length,
            itemBuilder: (context, i) {
              final todo = todos[i];
              return ListTile(
                leading: Checkbox(
                  value: todo.isCompleted,
                  onChanged: (val) async {
                    try {
                      await TodoService().updateTodo(todo.id, {'isCompleted': val});
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to update: \\${e.toString()}')),
                      );
                    }
                  },
                ),
                title: Text(todo.title, style: TextStyle(
                  decoration: todo.isCompleted ? TextDecoration.lineThrough : null,
                )),
                subtitle: Text(todo.description),
                trailing: IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () async {
                    try {
                      await TodoService().deleteTodo(todo.id);
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to delete: \\${e.toString()}')),
                      );
                    }
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          builder: (context) => AddTodoModal(coupleId: coupleId),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class AddTodoModal extends StatefulWidget {
  final String coupleId;
  const AddTodoModal({required this.coupleId, super.key});

  @override
  State<AddTodoModal> createState() => _AddTodoModalState();
}

class _AddTodoModalState extends State<AddTodoModal> {
  final _formKey = GlobalKey<FormState>();
  String _title = '';
  String _description = '';
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 16, right: 16, top: 24),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Add To-Do', style: Theme.of(context).textTheme.titleLarge),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Title'),
              onChanged: (v) => _title = v,
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
            ),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Description'),
              onChanged: (v) => _description = v,
            ),
            const SizedBox(height: 16),
            _isSubmitting
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _submit,
                    child: const Text('Add To-Do'),
                  ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);
    try {
      final todo = TodoModel(
        id: '',
        coupleId: widget.coupleId,
        title: _title,
        description: _description,
        isCompleted: false,
        createdBy: FirebaseAuth.instance.currentUser?.uid ?? 'anonymous',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      await TodoService().addTodo(todo);
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to add: \\${e.toString()}')),
      );
    } finally {
      setState(() => _isSubmitting = false);
    }
  }
} 