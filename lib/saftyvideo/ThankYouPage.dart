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

    Timer(Duration(seconds: 5), () {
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
        title: Text('Thank You'),
        automaticallyImplyLeading: false, // Remove the back button
      ),
      body: Center(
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
              SizedBox(height: 20),
              Text(
                'Please proceed to the receptionist desk to collect your visitor pass.',
                style: TextStyle(fontSize: contentFontSize),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
