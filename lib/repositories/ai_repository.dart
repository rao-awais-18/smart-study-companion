import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:smart_study_companion/config/api_keys.dart';
import 'package:smart_study_companion/config/ai_config.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;

class AiRepository {
  late final GenerativeModel _model;
  late final ChatSession _chat;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  AiRepository() {
    _model = GenerativeModel(
      model: AIConfig.modelName,
      apiKey: ApiKeys.geminiApiKey,
    );
    _chat = _model.startChat();
  }

  Future<String> sendMessage(String message) async {
    try {
      final response = await _chat.sendMessage(Content.text(message));
      return response.text ?? "No response from Gemini.";
    } catch (e) {
      if (e.toString().contains('not found') || e.toString().contains('unsupported')) {
        throw Exception("The selected AI model is currently unavailable or unsupported.");
      }
      throw Exception("Error communicating with AI: $e");
    }
  }

  Future<String> uploadFile(File file, String userId) async {
    final fileName = p.basename(file.path);
    final ref = _storage.ref().child('ai_uploads/$userId/${DateTime.now().millisecondsSinceEpoch}_$fileName');
    await ref.putFile(file);
    return await ref.getDownloadURL();
  }

  Future<String> extractTextFromFile(File file) async {
    final extension = p.extension(file.path).toLowerCase();
    try {
      if (extension == '.txt') {
        return await file.readAsString();
      } else if (extension == '.pdf') {
        final PdfDocument document = PdfDocument(inputBytes: await file.readAsBytes());
        String text = PdfTextExtractor(document).extractText();
        document.dispose();
        return text;
      } else if (extension == '.docx') {
        final bytes = await file.readAsBytes();
        final archive = ZipDecoder().decodeBytes(bytes);
        for (final archiveFile in archive) {
          if (archiveFile.name == 'word/document.xml') {
            final content = archiveFile.content as List<int>;
            final xmlString = String.fromCharCodes(content);
            final exp = RegExp(r'<w:t[^>]*>([^<]*)</w:t>');
            final matches = exp.allMatches(xmlString);
            return matches.map((m) => m.group(1)).join(' ');
          }
        }
        return "Could not extract text from DOCX.";
      }
      return "Unsupported file type.";
    } catch (e) {
      return "Error extracting text: $e";
    }
  }
}
