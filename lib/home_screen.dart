import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../invite_code/welcome_screen.dart';
import 'new_visitor/emailscreen.dart';
import '../return_visitor_model/ReturningVisitorScreen.dart';

class HomeScreen extends StatelessWidget {
  final TextEditingController tokenController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.grey,
        title: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              child: Transform.scale(
                scale: 0.9,
                child: Image.asset('assets/LOGO_Refex.png'),
              ),
            ),
            SizedBox(width: 10),
            Text('Welcome to Refex'),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                controller: tokenController,
                decoration: InputDecoration(
                  hintText: 'I have an appointment',
                  suffixIcon: IconButton(
                    icon: Icon(Icons.arrow_forward),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => WelcomeScreen(
                            visitorDetails: {
                              'token': tokenController.text,
                              // Add other necessary details if needed
                            },
                          ),
                        ),
                      );
                    },
                  ),
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ReturningVisitorScreen(),
                          ),
                        );
                      },
                      icon: Icon(Icons.person),
                      label: Text('I am a returning\nvisitor here'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey,
                        textStyle: TextStyle(fontSize: 14),
                        minimumSize: Size(double.infinity, 60),
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => EmailScreen(),
                          ),
                        );
                      },
                      icon: Icon(Icons.person_add),
                      label: Text('I am a new visitor\nwithout an appointment'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey,
                        textStyle: TextStyle(fontSize: 14),
                        minimumSize: Size(double.infinity, 60),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: ElevatedButton.icon(
                onPressed: () {
                  // Define checkout logic here
                },
                icon: Icon(Icons.exit_to_app),
                label: Text('I wish to checkout'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  textStyle: TextStyle(fontSize: 18),
                  minimumSize: Size(double.infinity, 60),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
