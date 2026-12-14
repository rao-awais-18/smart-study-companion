import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smart_study_companion/core/theme/app_colors.dart';
import 'package:smart_study_companion/models/task_model.dart';
import 'package:smart_study_companion/viewmodels/task_viewmodel.dart';
import 'package:smart_study_companion/widgets/custom_text_field.dart';
import 'package:smart_study_companion/widgets/primary_button.dart';

class AddEditTaskScreen extends StatefulWidget {
  final TaskModel? taskToEdit;

  const AddEditTaskScreen({Key? key, this.taskToEdit}) : super(key: key);

  @override
  State<AddEditTaskScreen> createState() => _AddEditTaskScreenState();
}

class _AddEditTaskScreenState extends State<AddEditTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  // XP reward is fixed at 15 — no user-editable controller needed
  static const int _fixedXp = 15;
  DateTime _dueDate = DateTime.now().add(const Duration(days: 1));

  bool get isEditing => widget.taskToEdit != null;

  @override
  void initState() {
    super.initState();
    _titleController =
        TextEditingController(text: widget.taskToEdit?.title ?? '');
    _descController =
        TextEditingController(text: widget.taskToEdit?.description ?? '');
    if (widget.taskToEdit != null) {
      _dueDate = widget.taskToEdit!.dueDate;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;

    final taskVm = Provider.of<TaskViewModel>(context, listen: false);

    final task = TaskModel(
      id: isEditing ? widget.taskToEdit!.id : '',
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      dueDate: _dueDate,
      isCompleted: isEditing ? widget.taskToEdit!.isCompleted : false,
      xpReward: _fixedXp, // always 15, never user-supplied
      isXpAwarded: isEditing ? widget.taskToEdit!.isXpAwarded : false,
    );

    bool success;
    if (isEditing) {
      success = await taskVm.updateTask(task);
    } else {
      success = await taskVm.addTask(task);
    }

    if (success && mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isEditing ? 'Task updated' : 'Task added'),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Task' : 'Add Task'),
      ),
      body: Consumer<TaskViewModel>(
        builder: (context, taskVm, _) {
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CustomTextField(
                      hintText: 'Task Title',
                      prefixIcon: Icons.title,
                      controller: _titleController,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Title is required'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      hintText: 'Description (optional)',
                      prefixIcon: Icons.notes_outlined,
                      controller: _descController,
                    ),
                    const SizedBox(height: 16),

                    // Due Date Picker
                    GestureDetector(
                      onTap: _pickDate,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today_outlined,
                                color: AppColors.textSecondary),
                            const SizedBox(width: 12),
                            Text(
                              'Due: ${_dueDate.day}/${_dueDate.month}/${_dueDate.year}',
                              style: const TextStyle(
                                  fontSize: 15,
                                  color: AppColors.textPrimary),
                            ),
                            const Spacer(),
                            const Icon(Icons.arrow_drop_down,
                                color: AppColors.textSecondary),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // XP Reward — read-only display, never editable
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.emoji_events_outlined,
                              color: AppColors.textSecondary),
                          const SizedBox(width: 12),
                          const Text(
                            'XP Reward: 15 XP',
                            style: TextStyle(
                              fontSize: 15,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Fixed',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),

                    PrimaryButton(
                      text: isEditing ? 'Update Task' : 'Save Task',
                      isLoading: taskVm.isLoading,
                      onPressed: _save,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
