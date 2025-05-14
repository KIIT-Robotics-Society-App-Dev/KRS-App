import 'package:flutter/material.dart';
import 'package:krs_app/screens/admin_dashboard_screen.dart';
import 'package:krs_app/services/auth_services.dart';
import 'package:krs_app/screens/dashboard_screen.dart';
// import 'signup.dart';

class LoginPage extends StatefulWidget {
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {

  //From This part should not be chaned!!!!
  final AuthService _authService = AuthService();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;

  void _login() async {
    setState(() {
      _isLoading = true;
    });

    bool success = await _authService.login(
        _emailController.text, _passwordController.text);
    bool isAdmin = await _authService.isAdmin();

    setState(() {
      _isLoading = false;
    });

    if (success) {
      if (isAdmin) {
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (context) => AdminDashboardScreen()));
      } else {
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (context) => DashboardScreen()));
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("Invalid credentials!"), backgroundColor: Colors.red));
    }
  }
  //To this part should not be changed!!!!

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.08),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CircleAvatar(
                  backgroundImage: AssetImage('assets/krslogo.jpg'),
                  radius: screenWidth * 0.12,
                ),
                SizedBox(height: screenWidth * 0.05),
                Text(
                  'WELCOME!',
                  style: TextStyle(
                    fontSize: screenWidth * 0.07,
                    color: Colors.amber,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: screenWidth * 0.02),
                Text(
                  'LOGIN',
                  style: TextStyle(
                    fontSize: screenWidth * 0.06,
                    color: Colors.amber,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: screenWidth * 0.05),
                TextField(
                  controller: _emailController,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    hintText: 'Enter Email Address',
                    prefixIcon: Icon(Icons.email, color: Colors.black),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                SizedBox(height: screenWidth * 0.04),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    hintText: 'Enter Password',
                    prefixIcon: Icon(Icons.lock, color: Colors.black),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                SizedBox(height: screenWidth * 0.05),
                _isLoading
                    ? CircularProgressIndicator()
                    : ElevatedButton(
                        onPressed: _login,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.amber,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: EdgeInsets.symmetric(
                            vertical: screenWidth * 0.04,
                            horizontal: screenWidth * 0.25,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Login',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: screenWidth * 0.05,
                              ),
                            ),
                            SizedBox(width: screenWidth * 0.02),
                            Icon(Icons.login, color: Colors.white),
                          ],
                        ),
                      ),
                SizedBox(height: screenWidth * 0.03),
                Text(
                  'or',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: screenWidth * 0.045,
                  ),
                ),
                SizedBox(height: screenWidth * 0.03),
                ElevatedButton.icon(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: EdgeInsets.symmetric(
                      vertical: screenWidth * 0.035,
                      horizontal: screenWidth * 0.08,
                    ),
                  ),
                  icon: CircleAvatar(
                    backgroundImage: AssetImage('assets/download.png'),
                    radius: screenWidth * 0.03,
                  ),
                  label: Text(
                    'Continue with Google',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: screenWidth * 0.045,
                    ),
                  ),
                ),
                SizedBox(height: screenWidth * 0.05),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Forgot password?',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: screenWidth * 0.04,
                      ),
                    ),
                    // SizedBox(width: screenWidth * 0.015),
                    // GestureDetector(
                    //   onTap: () {
                    //     Navigator.push(
                    //       context,
                    //       MaterialPageRoute(builder: (context) => SignupPage()),
                    //     );
                    //   },
                    //   child: Text(
                    //     'Sign Up',
                    //     style: TextStyle(
                    //       color: Colors.amber,
                    //       fontSize: screenWidth * 0.04,
                    //       fontWeight: FontWeight.bold,
                    //     ),
                    //   ),
                    // ),
                  ],
                ),
                SizedBox(height: screenWidth * 0.08),
                Text(
                  'Ideas 💡 that Enlighten',
                  style: TextStyle(
                    color: Colors.amber,
                    fontSize: screenWidth * 0.045,
                  ),
                ),
                SizedBox(height: screenWidth * 0.05),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      backgroundImage: AssetImage('assets/kiit.jpg'),
                      radius: screenWidth * 0.07,
                    ),
                    SizedBox(width: screenWidth * 0.03),
                    CircleAvatar(
                      backgroundImage: AssetImage('assets/ksac.png'),
                      radius: screenWidth * 0.07,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
