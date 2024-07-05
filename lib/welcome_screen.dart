import 'package:flutter/material.dart';
import 'dart:convert'; // Import this package for base64Decode
import 'already_have_invite_screen.dart'; // Import your new screen

class WelcomeScreen extends StatelessWidget {
  final Map<String, dynamic> visitorData;
  final String token; // Add token parameter

  WelcomeScreen({required this.visitorData, required this.token}); // Update constructor

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AlreadyHaveInviteScreen(
                visitorData: visitorData,
                token: token, // Pass token
              ),
            ),
          );
        },
        child: Container(
          color: Colors.white,
          child: Center(
            child: Text(
              'Welcome to Refex',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
    );
  }
}
