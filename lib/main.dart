import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:hi/views/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ Initialize Firebase
  await Firebase.initializeApp(
    options: FirebaseOptions(
      apiKey: "AIzaSyDrBctVWXlr3x1LP02CFpnWiUDgcIh0iV8",
      appId: "1:149429578031:android:84bf92f9588409cf7619da",
      messagingSenderId: "149429578031",
      projectId: "flutterapp-1e811",
    )
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'StyleMate App',
      theme: ThemeData(
        primaryColor: Colors.purple.shade700,
        hintColor: Colors.pinkAccent.shade400,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        useMaterial3: false, // For better control over older UIs
      ),
      home: const SplashScreen(),
    );
  }
}
