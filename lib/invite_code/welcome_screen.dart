import 'package:flutter/material.dart';
import 'visitor_details_screen.dart';

class WelcomeScreen extends StatelessWidget {
  final Map<String, dynamic> visitorDetails;

  WelcomeScreen({required this.visitorDetails});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => VisitorDetailsScreen(visitorDetails: visitorDetails),
            ),
          );
        },
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset('assets/LOGO_Refex'), // Replace with your banner image asset
              SizedBox(height: 20),
              Text(
                'Welcome to Refex!',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),
              Text(
                'Tap anywhere to continue',
                style: TextStyle(fontSize: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
