import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smart_study_companion/core/theme/app_colors.dart';
import 'package:smart_study_companion/models/exam_model.dart';
import 'package:smart_study_companion/viewmodels/exam_viewmodel.dart';
import 'package:smart_study_companion/widgets/custom_text_field.dart';
import 'package:smart_study_companion/widgets/primary_button.dart';

class AddEditExamScreen extends StatefulWidget {
  final ExamModel? examToEdit;

  const AddEditExamScreen({Key? key, this.examToEdit}) : super(key: key);

  @override
  State<AddEditExamScreen> createState() => _AddEditExamScreenState();
}

class _AddEditExamScreenState extends State<AddEditExamScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _subjectController;
  late final TextEditingController _targetScoreController;
  DateTime _examDate = DateTime.now().add(const Duration(days: 7));

  bool get isEditing => widget.examToEdit != null;

  @override
  void initState() {
    super.initState();
    _subjectController =
        TextEditingController(text: widget.examToEdit?.subject ?? '');
    _targetScoreController = TextEditingController(
        text: widget.examToEdit?.targetScore.toStringAsFixed(0) ?? '');
    if (widget.examToEdit != null) {
      _examDate = widget.examToEdit!.examDate;
    }
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _targetScoreController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _examDate,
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
    if (picked != null) setState(() => _examDate = picked);
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;

    final examVm = Provider.of<ExamViewModel>(context, listen: false);
    final targetScore =
        double.tryParse(_targetScoreController.text.trim()) ?? 0.0;

    final exam = ExamModel(
      id: isEditing ? widget.examToEdit!.id : '',
      subject: _subjectController.text.trim(),
      examDate: _examDate,
      targetScore: targetScore.clamp(0, 100),
    );

    bool success;
    if (isEditing) {
      success = await examVm.updateExam(exam);
    } else {
      success = await examVm.addExam(exam);
    }

    if (success && mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isEditing ? 'Exam updated' : 'Exam added'),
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
        title: Text(isEditing ? 'Edit Exam' : 'Add Exam'),
      ),
      body: Consumer<ExamViewModel>(
        builder: (context, examVm, _) {
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CustomTextField(
                      hintText: 'Subject Name',
                      prefixIcon: Icons.menu_book_outlined,
                      controller: _subjectController,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Subject is required'
                          : null,
                    ),
                    const SizedBox(height: 16),

                    // Exam Date Picker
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
                            const Icon(Icons.event_outlined,
                                color: AppColors.textSecondary),
                            const SizedBox(width: 12),
                            Text(
                              'Exam Date: ${_examDate.day}/${_examDate.month}/${_examDate.year}',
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

                    CustomTextField(
                      hintText: 'Target Score (%)',
                      prefixIcon: Icons.flag_outlined,
                      controller: _targetScoreController,
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Target score is required';
                        }
                        final n = double.tryParse(v);
                        if (n == null || n < 0 || n > 100) {
                          return 'Enter a value between 0 and 100';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 32),

                    PrimaryButton(
                      text: isEditing ? 'Update Exam' : 'Save Exam',
                      isLoading: examVm.isLoading,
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
