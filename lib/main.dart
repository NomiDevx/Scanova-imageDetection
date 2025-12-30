import 'package:flutter/material.dart';
import 'package:image_dectection_app/providers/history_provider.dart';
import 'package:image_dectection_app/providers/user_provider.dart';
import 'package:image_dectection_app/screens/custom_splash_screen.dart';
import 'package:image_dectection_app/screens/home_screen.dart';
import 'package:image_dectection_app/theme/theme.dart';
import 'package:provider/provider.dart';

void main() async {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => HistoryProvider()..loadHistory()),
        
         ChangeNotifierProvider(create: (_) => UserProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Image Detection',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: CustomSplashScreen(
        duration: Duration(seconds: 2),
        nextScreen: HomeScreen(),
      ),
    );
  }
}
