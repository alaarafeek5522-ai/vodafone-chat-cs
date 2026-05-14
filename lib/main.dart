import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vodafone_chat_cs/theme/app_theme.dart';
import 'package:vodafone_chat_cs/providers/auth_provider.dart';
import 'package:vodafone_chat_cs/providers/chat_provider.dart';
import 'package:vodafone_chat_cs/screens/splash_screen.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
      ],
      child: MaterialApp(
        title: 'خدمة العملاء - فودافون',
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        home: SplashScreen(),
      ),
    );
  }
}
