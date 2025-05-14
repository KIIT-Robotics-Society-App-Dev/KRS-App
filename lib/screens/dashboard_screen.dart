import 'package:flutter/material.dart';
import 'package:krs_app/services/auth_services.dart';
import 'package:krs_app/screens/login_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DashboardScreen extends StatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  //From This part should not be chaned!!!!
  String name = "";
  String designation = "";

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  void loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      name = prefs.getString("name") ?? "User";
      designation = prefs.getString("designation") ?? "N/A";
    });
  }

  void logout() async {
    await AuthService().logout();
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => LoginPage()));
  }
  //From This part should not be chaned!!!!

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Dashboard"), actions: [
        IconButton(icon: Icon(Icons.logout), onPressed: logout),
      ]),
      body: Center(child: Text("Welcome $name ($designation)")),
    );
  }
}
