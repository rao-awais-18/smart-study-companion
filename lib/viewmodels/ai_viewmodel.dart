import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:smart_study_companion/models/ai_message_model.dart';
import 'package:smart_study_companion/repositories/ai_repository.dart';

class AiViewModel extends ChangeNotifier {
  final AiRepository _repository = AiRepository();
  final List<AiMessageModel> _messages = [];
  bool _isLoading = false;

  List<AiMessageModel> get messages => _messages;
  bool get isLoading => _isLoading;

  Future<void> sendMessage(String text, {BuildContext? context}) async {
    if (text.trim().isEmpty) return;

    _messages.insert(0, AiMessageModel(
      text: text,
      isUser: true,
      timestamp: DateTime.now(),
    ));
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _repository.sendMessage(text);

      _messages.insert(0, AiMessageModel(
        text: response,
        isUser: false,
        timestamp: DateTime.now(),
      ));
    } catch (e) {
      if (context != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        _messages.insert(0, AiMessageModel(
          text: e.toString().replaceAll('Exception: ', ''),
          isUser: false,
          timestamp: DateTime.now(),
        ));
      }
    }
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> uploadAndProcessFile({BuildContext? context}) async {
    try {
      FilePickerResult? result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'docx', 'txt'],
      );

      if (result != null && result.files.single.path != null) {
        _isLoading = true;
        notifyListeners();

        File file = File(result.files.single.path!);
        String fileName = result.files.single.name;
        
        _messages.insert(0, AiMessageModel(
          text: "Uploaded file: $fileName",
          isUser: true,
          timestamp: DateTime.now(),
          fileName: fileName,
        ));
        notifyListeners();

        String extractedText = await _repository.extractTextFromFile(file);
        
        final user = FirebaseAuth.instance.currentUser;
        if (user != null) {
          _repository.uploadFile(file, user.uid).then((url) {}).catchError((e) {
            debugPrint("File upload failed: $e");
          });
        }

        String prompt = "I have uploaded a document named $fileName. Here is the text content:\n\n$extractedText\n\nPlease acknowledge receipt and ask me what I'd like to do with it (e.g., summarize, generate quiz, generate study notes).";
        try {
          final response = await _repository.sendMessage(prompt);

          _messages.insert(0, AiMessageModel(
            text: response,
            isUser: false,
            timestamp: DateTime.now(),
          ));
        } catch (e) {
          if (context != null && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(e.toString().replaceAll('Exception: ', '')),
                backgroundColor: Colors.red,
                behavior: SnackBarBehavior.floating,
              ),
            );
          } else {
            _messages.insert(0, AiMessageModel(
              text: e.toString().replaceAll('Exception: ', ''),
              isUser: false,
              timestamp: DateTime.now(),
            ));
          }
        }
      }
    } catch (e) {
      _messages.insert(0, AiMessageModel(
        text: "Error processing file: $e",
        isUser: false,
        timestamp: DateTime.now(),
      ));
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> quickAction(String action, {BuildContext? context}) async {
    String prompt = "";
    if (action == "Summarize") {
      prompt = "Please summarize the last uploaded document.";
    } else if (action == "Quiz") {
      prompt = "Generate a multiple choice quiz based on the last uploaded document.";
    } else if (action == "Notes") {
      prompt = "Generate concise study notes from the last uploaded document.";
    }

    if (prompt.isNotEmpty) {
      await sendMessage(prompt, context: context);
    }
  }
}
