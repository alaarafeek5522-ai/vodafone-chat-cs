import 'package:flutter/material.dart';
import 'package:vodafone_chat_cs/services/vodafone_api.dart';
import 'package:vodafone_chat_cs/models/message.dart';

class ChatProvider extends ChangeNotifier {
  List<Message> _messages = [];
  String? _chatId;
  bool _isAgentConnected = false;
  bool _isChatActive = false;
  String? _agentName;

  List<Message> get messages => _messages;
  bool get isAgentConnected => _isAgentConnected;
  bool get isChatActive => _isChatActive;
  String? get agentName => _agentName;

  Future<void> initializeChat() async {
    // بدء الاستماع للرسائل
    _startListening();
  }

  Future<void> startChat() async {
    // بدء محادثة جديدة
    _isChatActive = true;
    notifyListeners();
  }

  Future<void> sendMessage(String text) async {
    if (!_isChatActive) return;
    
    // إضافة رسالة المستخدم
    final userMessage = Message(
      text: text,
      isUser: true,
      timestamp: DateTime.now(),
    );
    _messages.add(userMessage);
    notifyListeners();
    
    // إرسال الرسالة إلى الخادم
    try {
      await VodafoneApi.sendMessage(_chatId!, text);
    } catch (e) {
      print('خطأ في إرسال الرسالة: $e');
    }
  }

  void _startListening() {
    // محاكاة الاستماع للرسائل الواردة
    Future.delayed(Duration(seconds: 3), () {
      _isAgentConnected = true;
      _agentName = 'أحمد';
      notifyListeners();
      
      // رسالة ترحيب من الموظف
      final agentMessage = Message(
        text: 'مرحباً بك في خدمة عملاء فودافون، كيف يمكنني مساعدتك؟',
        isUser: false,
        timestamp: DateTime.now(),
      );
      _messages.add(agentMessage);
      notifyListeners();
    });
  }

  void endChat() {
    _isChatActive = false;
    _isAgentConnected = false;
    _chatId = null;
    _messages.clear();
    notifyListeners();
  }
}
