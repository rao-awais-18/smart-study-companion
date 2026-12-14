class AiMessageModel {
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final String? fileUrl;
  final String? fileName;

  AiMessageModel({
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.fileUrl,
    this.fileName,
  });
}
