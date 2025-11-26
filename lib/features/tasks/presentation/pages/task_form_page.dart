import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../bloc/task_bloc.dart';
import '../bloc/task_event.dart';
import '../bloc/task_state.dart';
import '../../data/models/task_model.dart';
import '../../../../core/constants/app_constants.dart';

class TaskFormPage extends StatefulWidget {
  final String? taskId;

  const TaskFormPage({super.key, this.taskId});

  @override
  State<TaskFormPage> createState() => _TaskFormPageState();
}

class _TaskFormPageState extends State<TaskFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  TaskPriority _selectedPriority = TaskPriority.medium;
  bool _isLoading = false;
  TaskModel? _existingTask;
  bool _isInitialized = false;

  bool get isNewTask {
    final id = widget.taskId;
    return id == null || id.isEmpty;
  }

  @override
  void initState() {
    super.initState();
    // For new task, we're ready immediately - no loading needed
    if (isNewTask) {
      _isInitialized = true;
      return;
    }

    // For editing, load task data asynchronously
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !isNewTask) {
        _loadTask();
      }
    });
  }

  Future<void> _loadTask() async {
    if (!mounted || widget.taskId == null) return;

    final bloc = context.read<TaskBloc>();
    var state = bloc.state;

    // If tasks are not loaded yet, wait for them
    int attempts = 0;
    while (state is! TaskLoaded && attempts < 10 && mounted) {
      await Future.delayed(const Duration(milliseconds: 100));
      if (!mounted) return;
      state = bloc.state;
      attempts++;
    }

    if (state is TaskLoaded && mounted) {
      try {
        _existingTask = state.tasks.firstWhere((t) => t.id == widget.taskId);
        if (mounted) {
          _titleController.text = _existingTask!.title;
          _descriptionController.text = _existingTask!.description;
          _selectedPriority = _existingTask!.priority;
        }
      } catch (e) {
        // Task not found - continue anyway
      }
    }

    if (mounted) {
      setState(() => _isInitialized = true);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _handleSave() {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final now = DateTime.now();
      final task =
          _existingTask?.copyWith(
            title: _titleController.text.trim(),
            description: _descriptionController.text.trim(),
            priority: _selectedPriority,
            updatedAt: now,
          ) ??
          TaskModel(
            id: const Uuid().v4(),
            title: _titleController.text.trim(),
            description: _descriptionController.text.trim(),
            priority: _selectedPriority,
            createdAt: now,
            updatedAt: now,
          );

      if (_existingTask != null) {
        context.read<TaskBloc>().add(UpdateTaskEvent(task));
      } else {
        context.read<TaskBloc>().add(AddTaskEvent(task));
      }

      if (mounted) {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/home');
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // For new task, always show form immediately (no loading needed)
    if (isNewTask) {
      return _buildForm(context, 'Новая задача');
    }

    // For editing, show loader if task is not loaded yet
    if (!_isInitialized) {
      return Scaffold(
        appBar: AppBar(title: const Text('Редактировать')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return _buildForm(context, 'Редактировать');
  }

  Widget _buildForm(BuildContext context, String title) {
    final isNew = isNewTask;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
        ),
        title: Text(isNew ? 'Создание задачи' : 'Редактирование задачи'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Данные задачи',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              // Приоритет
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Приоритет*',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildPrioritySelector(),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Наименование
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: TextFormField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    labelText: 'Наименование*',
                    suffixIcon: _titleController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close, size: 20),
                            onPressed: () {
                              setState(() {
                                _titleController.clear();
                              });
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    filled: true,
                    fillColor: Colors.grey[50],
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Наименование обязательно';
                    }
                    return null;
                  },
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(height: 24),
              // Содержание
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _descriptionController,
                      decoration: InputDecoration(
                        labelText: 'Содержание*',
                        alignLabelWithHint: true,
                        suffixIcon: _descriptionController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.close, size: 20),
                                onPressed: () {
                                  setState(() {
                                    _descriptionController.clear();
                                  });
                                },
                              )
                            : null,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        filled: true,
                        fillColor: Colors.grey[50],
                      ),
                      maxLines: 5,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Содержание обязательно';
                        }
                        if (value.trim().length <
                            AppConstants.minDescriptionLength) {
                          return 'Содержание должно содержать минимум ${AppConstants.minDescriptionLength} символов';
                        }
                        return null;
                      },
                      onChanged: (_) => setState(() {}),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              // Кнопка создания
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: SizedBox(
                  height: 40,
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleSave,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1677FF),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(isNew ? 'Создать' : 'Сохранить'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPrioritySelector() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildPriorityButton(
              TaskPriority.low,
              _selectedPriority == TaskPriority.low,
            ),
          ),
          Expanded(
            child: _buildPriorityButton(
              TaskPriority.medium,
              _selectedPriority == TaskPriority.medium,
            ),
          ),
          Expanded(
            child: _buildPriorityButton(
              TaskPriority.high,
              _selectedPriority == TaskPriority.high,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriorityButton(TaskPriority priority, bool isSelected) {
    return InkWell(
      onTap: () {
        setState(() {
          _selectedPriority = priority;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF1677FF) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          priority.displayName,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey[700],
            fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
