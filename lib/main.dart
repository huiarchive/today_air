import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';

// ▼▼ Firebase 콘솔 > 프로젝트 설정 > 웹 앱 firebaseConfig 값으로 교체 ▼▼
const firebaseOptions = FirebaseOptions(
  apiKey: "AIzaSyCqRmlOWr9RewQAajYuMWDEfOe_HV96Ia8",
  authDomain: "today-air-62a25.firebaseapp.com",
  projectId: "today-air-62a25",
  storageBucket: "today-air-62a25.firebasestorage.app",
  messagingSenderId: "3876430234",
  appId: "1:3876430234:web:4f10709629df87e0d6da23"
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: firebaseOptions);
  runApp(const TodayAirApp());
}

class AppColors {
  static const primary = Color(0xFF3182F6); // 토스 블루
  static const good = Color(0xFF2CC0A4);    // 좋음
  static const normal = Color(0xFF3182F6);  // 보통
  static const bad = Color(0xFFFF9800);     // 나쁨
  static const veryBad = Color(0xFFE74C3C); // 매우나쁨
  static const grey = Color(0xFF8B95A1);
  static const bg = Color(0xFFF2F4F6);
  static const text = Color(0xFF191F28);
  static const sub = Color(0xFF8B95A1);
}

class TodayAirApp extends StatelessWidget {
  const TodayAirApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '오늘의 공기',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.bg,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.bg,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
              color: AppColors.text, fontSize: 22, fontWeight: FontWeight.w700),
          iconTheme: IconThemeData(color: AppColors.text),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),

        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            minimumSize: const Size.fromHeight(52),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          return snapshot.hasData ? const HomeScreen() : const AuthScreen();
        },
      ),
    );
  }
}
