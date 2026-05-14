import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vodafone_chat_cs/theme/app_theme.dart';
import 'package:vodafone_chat_cs/providers/chat_provider.dart';
import 'package:vodafone_chat_cs/providers/auth_provider.dart';
import 'package:vodafone_chat_cs/widgets/message_bubble.dart';
import 'package:google_fonts/google_fonts.dart';

class ChatScreen extends StatefulWidget {
  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ChatProvider>(context, listen: false).initializeChat();
    });
  }

  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) return;
    
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);
    chatProvider.sendMessage(_messageController.text);
    _messageController.clear();
    
    Future.delayed(Duration(milliseconds: 100), () {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final chatProvider = Provider.of<ChatProvider>(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text('خدمة العملاء'),
            if (chatProvider.isAgentConnected)
              Text(
                'متصل مع الموظف',
                style: TextStyle(fontSize: 12, color: Colors.white70),
              ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.person),
            onPressed: () {
              // عرض ملف المستخدم
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text('معلومات الحساب'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('الاسم: ${authProvider.firstName} ${authProvider.lastName}'),
                      SizedBox(height: 10),
                      Text('رقم الهاتف: ${authProvider.phoneNumber}'),
                      SizedBox(height: 10),
                      Text('النظام: ${authProvider.tariffPlan}'),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('إغلاق'),
                    ),
                  ],
                ),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () {
              chatProvider.endChat();
              authProvider.logout();
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          if (chatProvider.isAgentConnected)
            Container(
              padding: EdgeInsets.all(8),
              color: Colors.green.withOpacity(0.1),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle, color: Colors.green, size: 16),
                  SizedBox(width: 8),
                  Text(
                    'تم الانضمام إلى المحادثة',
                    style: TextStyle(color: Colors.green),
                  ),
                ],
              ),
            ),
          
          Expanded(
            child: chatProvider.messages.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.chat_bubble_outline, size: 80, color: Colors.grey[400]),
                        SizedBox(height: 20),
                        Text(
                          'لا توجد رسائل بعد',
                          style: GoogleFonts.cairo(
                            fontSize: 16,
                            color: Colors.grey[500],
                          ),
                        ),
                        if (!chatProvider.isAgentConnected)
                          TextButton(
                            onPressed: () => chatProvider.startChat(),
                            child: Text('ابدأ المحادثة'),
                          ),
                      ],
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: EdgeInsets.all(16),
                    itemCount: chatProvider.messages.length,
                    itemBuilder: (context, index) {
                      final message = chatProvider.messages[index];
                      return MessageBubble(
                        message: message.text,
                        isUser: message.isUser,
                        timestamp: message.timestamp,
                      );
                    },
                  ),
          ),
          
          if (chatProvider.isAgentConnected)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 5,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      decoration: InputDecoration(
                        hintText: 'اكتب رسالتك...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.grey[100],
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: AppTheme.primaryRed,
                    child: IconButton(
                      icon: Icon(Icons.send, color: Colors.white, size: 20),
                      onPressed: _sendMessage,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
  
  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}
