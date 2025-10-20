// lib/models.dart

import 'package:flutter/material.dart';

// --- Login/Signup Models ---

class LoginFormData {
  String emailOrPhone;
  bool isLoading;

  LoginFormData({required this.emailOrPhone, required this.isLoading});

  LoginFormData copyWith({String? emailOrPhone, bool? isLoading}) {
    return LoginFormData(
      emailOrPhone: emailOrPhone ?? this.emailOrPhone,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class SocialLoginOption {
  final String label;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;

  SocialLoginOption({
    required this.label,
    required this.color,
    required this.icon,
    required this.onTap,
  });
}

// --- Style/Chat Models ---

class StyleItem {
  final String name;
  final String image;

  StyleItem({required this.name, required this.image});
}

class ChatMessage {
  final String text;
  final bool isUser;

  ChatMessage({required this.text, required this.isUser});
}

class Occasion {
  final String name;
  final IconData icon;
  final Color color;

  Occasion({required this.name, required this.icon, required this.color});
}
