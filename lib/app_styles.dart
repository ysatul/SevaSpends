import 'package:flutter/material.dart';

class AppPaddings {
  static const page = EdgeInsets.all(16.0);
}

class AppTextStyles {
  static const header = TextStyle(fontSize: 24, fontWeight: FontWeight.bold);
  static const role = TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: Colors.grey);
  static const date = TextStyle(fontSize: 20);
  static const error = TextStyle(color: Colors.red, fontSize: 16, fontWeight: FontWeight.w500); // Add this line
  static const subtitle = TextStyle(fontSize: 16, fontWeight: FontWeight.w400);
  static const sectionHeader = TextStyle(fontSize: 18, fontWeight: FontWeight.w600);
}

class AppButtonStyles {
  static final primary = ElevatedButton.styleFrom(
    backgroundColor: Colors.yellow,
    foregroundColor: Colors.black,
    elevation: 4,
    padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 24.0),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
  );
}