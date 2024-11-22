import 'dart:async';

import 'package:flutter/material.dart';

import '../home_screen.dart';

class ThankYouPage extends StatefulWidget {
  @override
  _ThankYouPageState createState() => _ThankYouPageState();
}

class _ThankYouPageState extends State<ThankYouPage> {
  @override
  void initState() {
    super.initState();

    Timer(const Duration(seconds: 5), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => HomeScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    // Get the screen width to adjust text size for mobile
    double screenWidth = MediaQuery.of(context).size.width;

    // Define base font sizes
    double baseTitleFontSize = 20;
    double baseContentFontSize = 18;

    // Adjust font sizes for mobile screens
    double titleFontSize = screenWidth < 600 ? baseTitleFontSize - 4 : baseTitleFontSize;
    double contentFontSize = screenWidth < 600 ? baseContentFontSize - 4 : baseContentFontSize;

    return Scaffold(
      
 appBar: AppBar(
        leading: Container(), // Disable back button
        title: Stack(
          alignment: Alignment.center,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Image.asset(
                'assets/v_logo.png',
                width: 100,
                height: 80,
              ),
            ),
            const Center(
              child: Text(
                'Thank You',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
          ],
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
    

      body:      Stack(
  children: [
      Positioned.fill(
      child: Image.asset(
        'assets/Introduction-Page.jpg',
        fit: BoxFit.cover, // Cover the entire screen
      ),
    ),

    // White Translucent Layer
    Positioned.fill(
      child: Container(
        color: Colors.white.withOpacity(0.4), // White layer with 80% opacity
      ),
    ),Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Your visitor details have been submitted successfully!',
                style: TextStyle(fontSize: titleFontSize, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Text(
                'Please proceed to the receptionist desk to collect your visitor pass.',
                style: TextStyle(fontSize: contentFontSize),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
  ],
  ),
    );
  }
}
