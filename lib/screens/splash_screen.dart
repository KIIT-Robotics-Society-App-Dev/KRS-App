import 'package:flutter/material.dart';
import 'package:krs_app/screens/admin_dashboard_screen.dart';
import 'dart:async';
// import 'package:shared_preferences/shared_preferences.dart';
import 'package:krs_app/screens/login_screen.dart';
import 'package:krs_app/screens/dashboard_screen.dart';
import 'package:krs_app/services/auth_services.dart';

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  late AnimationController _scaleController;
  late AnimationController _textController;
  String displayedText = "";
  String fullText = "KIIT ROBOTICS SOCIETY";
  int textIndex = 0;
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();

    // Fade-in animation for background elements
    _fadeController = AnimationController(
      vsync: this,
      duration: Duration(seconds: 2),
    );
    _fadeAnimation =
        CurvedAnimation(parent: _fadeController, curve: Curves.easeIn);
    _fadeController.forward();

    // Zoom-in effect on logo
    _scaleController = AnimationController(
      vsync: this,
      duration: Duration(seconds: 2),
      lowerBound: 0.6,
      upperBound: 1.0,
    )..forward();

    // Typewriter text animation (Letter by Letter)
    _textController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 100), // Adjust speed here
    )..addListener(() {
        if (textIndex < fullText.length) {
          setState(() {
            displayedText = fullText.substring(0, textIndex + 1);
            textIndex++;
          });
          _textController.forward(from: 0);
        }
      });

    Future.delayed(Duration(milliseconds: 500), () {
      _textController.forward();
    });

    // Timer(Duration(seconds: 4), () {
    //   Navigator.pushReplacement(
    //     context,
    //     MaterialPageRoute(builder: (context) => LoginPage()),
    //   );
    // });


    //From This part should not be chaned!!!!
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    await Future.delayed(Duration(seconds: 4));
    bool isAuthenticated = await _authService.isAuthenticated();
    bool isAdmin = await _authService.isAdmin();

    if (isAuthenticated) {
      if (isAdmin) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => AdminDashboardScreen()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => DashboardScreen()),
        );
      }
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => LoginPage()),
      );
    }
  }
  //To this part should not be changed!!!!

  @override
  void dispose() {
    _fadeController.dispose();
    _scaleController.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.black, Colors.grey.shade900],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Netflix-style typewriter text effect
                Text(
                  displayedText, // Dynamically updating text
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: screenWidth * 0.06,
                    color: Colors.redAccent, // Netflix red color effect
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                    shadows: [
                      Shadow(color: Colors.black, blurRadius: 4),
                    ],
                  ),
                ),
                SizedBox(height: screenWidth * 0.05),

                // Zoom-in effect on logo
                ScaleTransition(
                  scale: _scaleController,
                  child: CircleAvatar(
                    backgroundColor: Colors.amber,
                    radius: screenWidth * 0.32,
                    child: CircleAvatar(
                      backgroundImage: AssetImage('assets/krslogo.jpg'),
                      radius: screenWidth * 0.3,
                    ),
                  ),
                ),

                SizedBox(height: screenWidth * 0.05),

                // Subtitle with fade-in effect
                Text(
                  'Ideas 💡 that Enlighten',
                  style: TextStyle(
                    color: Colors.amberAccent,
                    fontSize: screenWidth * 0.045,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w600,
                    shadows: [
                      Shadow(color: Colors.black, blurRadius: 3),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
