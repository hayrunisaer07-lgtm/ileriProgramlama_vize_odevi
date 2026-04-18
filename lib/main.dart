import 'package:diary_note/screens/login_page.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'models/diary_model.dart';
import 'providers/diary_provider.dart';

void main() async {
  // Flutter ın motorunu çalıştır
  WidgetsFlutterBinding.ensureInitialized();
  
  // Hive ı başlatıyoruz ve flutterle aralarında eşleştiriyoruz
  await Hive.initFlutter();
  Hive.registerAdapter(DiaryAdapter());
  
  runApp(
    // Provider ı tüm uygulamaya en üstten bağlıyoruz
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => DiaryProvider()),
      ],
      child: const MyApp(),
    ),
  );
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Secret Diary',
      theme: ThemeData(
        brightness: Brightness.dark, 
        primarySwatch: Colors.deepPurple,
        useMaterial3: true,
      ),
      home: const LoginPage()
    );
  }
}