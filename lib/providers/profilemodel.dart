import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileModel extends ChangeNotifier {
  String? name;
  String? domain;
  String? email;
  String? profileImage;
  bool isDarkMode = true;
  int currentIndex = 2;
  bool isFlipped = false;

  ProfileModel() {
    loadData();
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    name = prefs.getString('name') ?? 'Saswat Ranjan Behera';
    domain = prefs.getString('domain') ?? 'App Dev';
    email = prefs.getString('email') ?? 'krsmember@kiit.ac.in';
    profileImage =
        prefs.getString('image') ??
        'https://krs.kiit.ac.in/_next/image?url=%2F_next%2Fstatic%2Fmedia%2FKRS.31bc350a.png&w=384&q=75';
    notifyListeners();
  }

  void updateCurrentIndex(int index) {
    currentIndex = index;
    notifyListeners();
  }

  void toggleTheme() {
    isDarkMode = !isDarkMode;
    notifyListeners();
  }

  void flipCard() {
    isFlipped = !isFlipped;
    notifyListeners();
  }
}