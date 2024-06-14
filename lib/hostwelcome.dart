import 'package:flutter/material.dart';


void main() {
  runApp(WelcomeHostApp());
}


class WelcomeHostApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: Text('Welcome Host'),
        ),
        body: Center(
          child: Text(
            'Welcome Host!',
            style: TextStyle(fontSize: 24.0),
          ),
        ),
      ),
    );
  }
}


