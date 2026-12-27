import 'package:flutter/material.dart';

class SplashProvider extends ChangeNotifier {
  double _opacity = 0.0;
  double _scale = 0.85;

  double get opacity => _opacity;
  double get scale => _scale;

  void triggerAnimations() async {
    // Wait brief moment for the frame to render, then trigger values
    await Future.delayed(const Duration(milliseconds: 100));
    _opacity = 1.0;
    _scale = 1.0;
    notifyListeners(); // Rebuilds only the Consumer listening to opacity & scale
  }

  void redirectToHome(VoidCallback onNavigate) async {
    await Future.delayed(const Duration(seconds: 3));
    onNavigate();
  }
}
