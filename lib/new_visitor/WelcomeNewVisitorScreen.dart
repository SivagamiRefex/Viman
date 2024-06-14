
import 'package:flutter/material.dart';


class WelcomeNewVisitorScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Welcome'),
      ),
      body: Center(
        child: Text(
          'Welcome, New Visitor!',
          style: TextStyle(fontSize: 24),
        ),
      ),
    );
  }
}
