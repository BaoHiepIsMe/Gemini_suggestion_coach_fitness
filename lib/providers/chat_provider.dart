import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class ChatMessage {
  final String role; // 'user' or 'assistant'
  final String content;
  final File? image;
  ChatMessage({required this.role, required this.content, this.image});
}

class ChatProvider extends ChangeNotifier {
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;
  String? _error;

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get isLoading => _isLoading;
  String? get error => _error;

  final String _apiKey = 'Thay api';
  late GenerativeModel _model;

  late ChatSession _chatSession; // 🧠 giữ lại session giữa các lần nhắn

  ChatProvider() {
    _model = GenerativeModel(model: 'gemini-2.5-flash', apiKey: _apiKey);

    // Tạo session 1 lần duy nhất khi khởi động
    _chatSession = _model.startChat(history: [
      Content.text(
        'Bạn là một huấn luyện viên thể hình (PT Gym) chuyên nghiệp. '
        'Chỉ trả lời các câu hỏi liên quan đến tập luyện, dinh dưỡng, thể hình, hoặc sức khỏe. '
        'Nếu người dùng hỏi về chủ đề khác, hãy từ chối lịch sự và nhắc rằng bạn chỉ hỗ trợ về GYM.',
      ),
    ]);
  }

  void addUserMessage(String text, {File? image}) {
    _messages.add(ChatMessage(role: 'user', content: text, image: image));
    notifyListeners();
    sendToGemini(text, image: image);
  }

  Future<void> sendToGemini(String userMessage, {File? image}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // 👇 gửi tin vào cùng session, không khởi tạo lại
      final content = image != null
          ? Content.multi([
              TextPart(userMessage),
              DataPart('image/jpeg', await image.readAsBytes()),
            ])
          : Content.text(userMessage);

      final response = await _chatSession.sendMessage(content);

      final aiContent = response.text ?? '(Không có phản hồi)';
      _messages.add(ChatMessage(role: 'assistant', content: aiContent.trim()));
    } catch (e) {
      _error = 'Lỗi khi gọi Gemini: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
