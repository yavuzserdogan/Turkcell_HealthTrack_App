import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'presentation/screens/auth/login_screen.dart';

void main() {
  runApp(const HealthTrackApp());
}

class HealthTrackApp extends StatelessWidget {
  const HealthTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: "HealthTrack",
      home: LoginScreen(),
    );
  }
}
