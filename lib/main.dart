import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const StudyLoopApp());
}

class StudyLoopApp extends StatelessWidget {
  const StudyLoopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StudyLoop',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF0F766E),
        useMaterial3: true,
      ),
      home: const Scaffold(
        body: Center(
          child: Text(
            'StudyLoop - Firebase connected!',
            style: TextStyle(fontSize: 20),
          ),
        ),
      ),
    );
  }
}