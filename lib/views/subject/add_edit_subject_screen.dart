import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smart_study_companion/core/theme/app_colors.dart';
import 'package:smart_study_companion/models/subject_model.dart';
import 'package:smart_study_companion/viewmodels/gamification_viewmodel.dart';
import 'package:smart_study_companion/viewmodels/subject_viewmodel.dart';
import 'package:smart_study_companion/widgets/custom_text_field.dart';
import 'package:smart_study_companion/widgets/primary_button.dart';

class AddEditSubjectScreen extends StatefulWidget {
  final SubjectModel? subjectToEdit;

  const AddEditSubjectScreen({Key? key, this.subjectToEdit}) : super(key: key);

  @override
  State<AddEditSubjectScreen> createState() => _AddEditSubjectScreenState();
}

class _AddEditSubjectScreenState extends State<AddEditSubjectScreen> {
  final _formKey = GlobalKey<FormState>();
  
  late final TextEditingController _subjectNameController;
  late final TextEditingController _teacherNameController;
  late final TextEditingController _currentScoreController;
  late final TextEditingController _targetScoreController;

  bool get isEditing => widget.subjectToEdit != null;

  @override
  void initState() {
    super.initState();
    _subjectNameController = TextEditingController(text: widget.subjectToEdit?.subjectName ?? '');
    _teacherNameController = TextEditingController(text: widget.subjectToEdit?.teacherName ?? '');
    _currentScoreController = TextEditingController(text: widget.subjectToEdit?.currentScore.toString() ?? '');
    _targetScoreController = TextEditingController(text: widget.subjectToEdit?.targetScore.toString() ?? '');
  }

  @override
  void dispose() {
    _subjectNameController.dispose();
    _teacherNameController.dispose();
    _currentScoreController.dispose();
    _targetScoreController.dispose();
    super.dispose();
  }

  void _saveSubject() async {
    if (_formKey.currentState!.validate()) {
      final subjectViewModel = Provider.of<SubjectViewModel>(context, listen: false);
      
      final currentScore = double.tryParse(_currentScoreController.text.trim()) ?? 0.0;
      final targetScore = double.tryParse(_targetScoreController.text.trim()) ?? 0.0;
      
      final subject = SubjectModel(
        id: isEditing ? widget.subjectToEdit!.id : '',
        subjectName: _subjectNameController.text.trim(),
        teacherName: _teacherNameController.text.trim(),
        currentScore: currentScore,
        targetScore: targetScore,
        createdAt: isEditing ? widget.subjectToEdit!.createdAt : DateTime.now(),
      );

      bool success;
      if (isEditing) {
        success = await subjectViewModel.updateSubject(subject);
        if (success && mounted) {
          // Refresh goal after score update
          Provider.of<GamificationViewModel>(context, listen: false).refreshGoal();
        }
      } else {
        success = await subjectViewModel.addSubject(subject);
        if (success && mounted) {
          // Award XP for new subject + refresh goal
          final gamVm = Provider.of<GamificationViewModel>(context, listen: false);
          await gamVm.awardSubjectAdded();
          gamVm.refreshGoal();
        }
      }

      if (success && mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(isEditing ? 'Subject updated' : 'Subject added')),
        );
      } else if (!success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(subjectViewModel.errorMessage ?? 'Failed to save subject'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  String? _validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  String? _validateScore(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Score is required';
    }
    final number = double.tryParse(value);
    if (number == null || number < 0) {
      return 'Please enter a valid positive number';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Subject' : 'Add Subject'),
      ),
      body: Consumer<SubjectViewModel>(
        builder: (context, subjectViewModel, child) {
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CustomTextField(
                      hintText: 'Subject Name',
                      prefixIcon: Icons.book_outlined,
                      controller: _subjectNameController,
                      validator: (v) => _validateRequired(v, 'Subject Name'),
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      hintText: 'Teacher Name',
                      prefixIcon: Icons.person_outline,
                      controller: _teacherNameController,
                      validator: (v) => _validateRequired(v, 'Teacher Name'),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            hintText: 'Current Score',
                            prefixIcon: Icons.analytics_outlined,
                            controller: _currentScoreController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            validator: _validateScore,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: CustomTextField(
                            hintText: 'Target Score',
                            prefixIcon: Icons.flag_outlined,
                            controller: _targetScoreController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            validator: _validateScore,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    PrimaryButton(
                      text: isEditing ? 'Update Subject' : 'Save Subject',
                      isLoading: subjectViewModel.isLoading,
                      onPressed: _saveSubject,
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
