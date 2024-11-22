import 'package:flutter/material.dart';
import 'package:visitor_management_app/login_screen.dart';
import 'checkout_screen.dart'; // Import your checkout screen
import '../return_visitor_model/ReturningVisitorScreen.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'welcome_screen.dart'; // Import the welcome screen
import 'new_visitor/phone_number_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _tokenController = TextEditingController();

  Future<void> _checkToken() async {
    final token = _tokenController.text;
    if (token.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Token must be exactly 6 digits')),
      );
      return;
    }

    final url =
        Uri.parse('https://viman.refex.group/api/find/scheduled-visitor/$token');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['status']) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                WelcomeScreen(visitorData: data['results'], token: token),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['message'])),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to fetch data')),
      );
    }
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Logout'),
          content: const Text('Are you sure you want to logout?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Yes'),
              onPressed: () async {
                Navigator.of(context).pop();
                SharedPreferences prefs = await SharedPreferences.getInstance();
                await prefs.remove('auth_token');
                await prefs.remove('user_type');
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => LoginScreen()),
                  (Route<dynamic> route) => false,
                );
              },
            ),
          ],
        );
      },
    );
  }

  void _confirmCheckout() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Checkout'),
          content: const Text('Are you sure you want to checkout?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Yes'),
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CheckoutScreen(),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double buttonWidth = screenWidth * 0.4;

    return WillPopScope(
      onWillPop: () async {
        return false; // Disable back navigation
      },
    child:
 Scaffold(
            appBar: AppBar(
  title: Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Image.asset(
        'assets/v_logo.png',
        width: 100,
        height: 80,
      ),
      Row( // This is nested Row for additional widgets
        children: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _confirmLogout,
          ),
        ],
      ),
    ],
  ),
  elevation: 0,
  backgroundColor: Colors.transparent,
),


      body: Container(
decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/Introduction-Page.jpg'), // Set background image
          fit: BoxFit.cover, // Cover the entire screen
        ),
),

        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Logo Section
                  Image.asset(
                    'assets/LOGO_Refex.png',
                    width: screenWidth * 0.4,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 30),
                  // Welcome Text
                  Text(
                    'Welcome to Refex!',
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Colors.teal.shade800,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
Row(
  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
  children: [
    ElevatedButton.icon(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ReturningVisitorScreen(),
          ),
        );
      },
      icon: const Icon(Icons.person, size: 32, color: Colors.white), // White icon color
      label: const Text(
        'I Am A Returning Visitor Here',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 20, // Increased font size
          fontWeight: FontWeight.bold,
          color: Colors.white, // Text color set to white
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color.fromARGB(255, 125, 138, 210),
        minimumSize: Size(buttonWidth, 150), // Height increased to 150
        padding: const EdgeInsets.symmetric(vertical: 20), // Added vertical padding
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
    ElevatedButton.icon(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => VisitorPhoneNumberScreen(),
          ),
        );
      },
      icon: const Icon(Icons.person_add, size: 32, color: Colors.white), // White icon color
      label: const Text(
        'I Am A New Visitor',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 20, // Increased font size
          fontWeight: FontWeight.bold,
          color: Colors.white, // Text color set to white
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color.fromARGB(255, 125, 138, 210),
        minimumSize: Size(buttonWidth, 150), // Height increased to 150
        padding: const EdgeInsets.symmetric(vertical: 20), // Added vertical padding
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
  ],
),
       const SizedBox(height: 20),
                  
                  ElevatedButton.icon(
                    onPressed: _confirmCheckout,
                    icon: const Icon(Icons.exit_to_app, size: 24,color: Colors.white),
                    label: const Text(' I wish to Checkout',
                        style: TextStyle(
      fontSize: 16,
      color: Colors.white, // Set text color to white
    ),),
                    
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      
                      
                      minimumSize: Size(screenWidth * 0.8, 60),
                      textStyle: const TextStyle(fontSize: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
 ),
    );
  }

}
