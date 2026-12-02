import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'tasks_view_model.dart';

class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({super.key, required this.taskId});

  final int? taskId;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TasksViewModel>();
    final task = viewModel.findTask(taskId);

    if (task == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Tarea no encontrada')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('No existe una tarea con ese identificador.'),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.go('/'),
                child: const Text('Volver al listado'),
              ),
            ],
          ),
        ),
      );
    }

    final statusColor = task.isCompleted
        ? Colors.green
        : Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(title: const Text('Detalle de tarea')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonalIcon(
                onPressed: () => context.pop(),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Volver al listado'),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: viewModel.isSaving
                    ? null
                    : () async {
                        try {
                          await context.read<TasksViewModel>().toggleCompleted(
                            task.id,
                          );
                        } catch (_) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'No se pudo actualizar el estado',
                                ),
                              ),
                            );
                          }
                        }
                      },
                child: Text(
                  task.isCompleted
                      ? 'Marcar como pendiente'
                      : 'Marcar como completada',
                ),
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: viewModel.isSaving
                  ? null
                  : () async {
                      final controller = TextEditingController(
                        text: task.title,
                      );
                      var isSaving = false;
                      final newTitle = await showDialog<String>(
                        context: context,
                        builder: (dialogContext) => StatefulBuilder(
                          builder: (dialogContext, setDialogState) => AlertDialog(
                            title: const Text('Editar título'),
                            content: TextField(
                              controller: controller,
                              decoration: const InputDecoration(
                                labelText: 'Título',
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: isSaving
                                    ? null
                                    : () => Navigator.pop(dialogContext),
                                child: const Text('Cancelar'),
                              ),
                              FilledButton(
                                onPressed: isSaving
                                    ? null
                                    : () async {
                                        final newTitle = controller.text.trim();
                                        if (newTitle.length < 3) return;
                                        setDialogState(() => isSaving = true);
                                        try {
                                          final updated = await context
                                              .read<TasksViewModel>()
                                              .updateTask(
                                                task.copyWith(title: newTitle),
                                              );
                                          if (updated &&
                                              dialogContext.mounted) {
                                            Navigator.pop(
                                              dialogContext,
                                              newTitle,
                                            );
                                          } else if (dialogContext.mounted) {
                                            setDialogState(
                                              () => isSaving = false,
                                            );
                                          }
                                        } catch (error) {
                                          debugPrint(
                                            'Error al actualizar tarea: $error',
                                          );
                                          if (dialogContext.mounted) {
                                            setDialogState(
                                              () => isSaving = false,
                                            );
                                          }
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                                  const SnackBar(
                                                    content: Text(
                                                      'No se pudo actualizar',
                                                    ),
                                                  ),
                                                );
                                          }
                                        }
                                      },
                                child: Text(
                                  isSaving ? 'Guardando...' : 'Guardar',
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                      controller.dispose();
                      if (context.mounted && newTitle != null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Tarea actualizada')),
                        );
                      }
                    },
              child: const Text('Editar título'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: viewModel.isSaving
                  ? null
                  : () async {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (dialogContext) => AlertDialog(
                          title: const Text('Eliminar tarea'),
                          content: Text('¿Eliminar ${task.title}?'),
                          actions: [
                            TextButton(
                              onPressed: () =>
                                  Navigator.pop(dialogContext, false),
                              child: const Text('Cancelar'),
                            ),
                            FilledButton(
                              onPressed: () =>
                                  Navigator.pop(dialogContext, true),
                              child: const Text('Eliminar'),
                            ),
                          ],
                        ),
                      );
                      if (confirmed != true || !context.mounted) return;
                      try {
                        final deleted = await context
                            .read<TasksViewModel>()
                            .deleteTask(task.id);
                        if (deleted && context.mounted) context.pop();
                      } catch (_) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('No se pudo eliminar la tarea'),
                            ),
                          );
                        }
                      }
                    },
              child: Text(
                viewModel.isSaving ? 'Guardando...' : 'Eliminar tarea',
              ),
            ),
            const SizedBox(height: 16),
            Text(task.title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text('Prioridad: ${task.priority}'),
            const SizedBox(height: 8),
            Text(
              task.isCompleted ? 'Estado: completada' : 'Estado: pendiente',
              style: TextStyle(color: statusColor),
            ),
            const SizedBox(height: 8),
            Text(task.description),
            const SizedBox(height: 8),
            Text('Usuario: ${task.userId}'),
          ],
        ),
      ),
    );
  }
}
