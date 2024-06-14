import 'package:flutter/material.dart';


void main() {
  runApp(WelcomeSuperAdminApp());
}


class WelcomeSuperAdminApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: Text('Welcome SuperAdmin'),
        ),
        body: Center(
          child: Text(
            'Welcome SuperAdmin!',
            style: TextStyle(fontSize: 24.0),
          ),
        ),
      ),
    );
  }
}
