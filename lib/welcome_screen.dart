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
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Centered Image View
              Center(
                child: Container(
                  width: 700, // Set a decent size for the image
                  height: 300,
                  margin: EdgeInsets.only(bottom: 20), // Add margin for spacing
                  child: Image.asset('assets/LOGO_Refex.png'), // Update with your image path
                ),
              ),
              // Welcome Text
              Text(
                'Welcome to Refex',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              Spacer(), // Pushes the text to the bottom
              // Tap to Check-in Text
              Padding(
                padding: const EdgeInsets.only(bottom: 40.0), // Add bottom padding
                child: Text(
                  'Tap anywhere to check in',
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
