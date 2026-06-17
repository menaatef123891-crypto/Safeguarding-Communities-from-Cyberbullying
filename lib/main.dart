import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'core/injection_container.dart' as di;
import 'auth_checker.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 🔥 Firebase Init (Web + Mobile compatible)
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyDSk2OVhQ5sgYOuAxqYlgAsEGPAgPapV3s",
      authDomain: "school-app-project-1b758.firebaseapp.com",
      projectId: "school-app-project-1b758",
      storageBucket: "school-app-project-1b758.appspot.com",
      messagingSenderId: "794503567836",
      appId: "1:794503567836:web:2cec9e5a58940390195719",
      measurementId: "G-2DV5X3QJBL",
    ),
  );

  // 🔧 Dependency Injection (لو مستخدمه فعلاً)
  await di.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      title: "بيئة تعليمية آمنة 📖🔒",

      theme: ThemeData(
        primarySwatch: Colors.green,
        useMaterial3: true,
      ),

      // 🚀 أول صفحة
      home: const AuthChecker(),
    );
  }
}