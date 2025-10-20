// lib/views/intro_page.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:hi/views/home_page.dart';
import 'package:hi/views/login.dart';

class IntroVideoScreen extends StatefulWidget {
  const IntroVideoScreen({super.key});

  @override
  State<IntroVideoScreen> createState() => _IntroVideoScreenState();
}

class _IntroVideoScreenState extends State<IntroVideoScreen> {
  late Timer _navigationTimer;
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    // Auto navigate after 8 seconds (adjust based on GIF/video duration)
    _navigationTimer = Timer(const Duration(seconds: 8), _navigateToAuth);
  }

  void _navigateToAuth() {
    if (!_isNavigating) {
      _isNavigating = true;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  void _skipIntro() {
    if (!_isNavigating) {
      _isNavigating = true;
      _navigationTimer.cancel();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  @override
  void dispose() {
    _navigationTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          SizedBox.expand(
            child: Image.asset(
              'asset/video.gif',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.purple,
                  child: const Center(
                    child: Icon(
                      Icons.play_arrow,
                      color: Colors.white,
                      size: 80,
                    ),
                  ),
                );
              },
            ),
          ),
          // Skip button
          Positioned(
            top: 40,
            right: 20,
            child: TextButton(
              onPressed: _skipIntro,
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.black54,
              ),
              child: const Text('Skip'),
            ),
          ),
        ],
      ),
    );
  }
}
