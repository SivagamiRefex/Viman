import 'package:flutter/material.dart';
import 'package:visitor_management_app/login_screen.dart';
import 'checkout_screen.dart'; // Import your checkout screen
import 'new_visitor/emailscreen.dart';
import '../return_visitor_model/ReturningVisitorScreen.dart';
import 'already_have_invite_screen.dart'; // Import your new screen
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'welcome_screen.dart'; // Import the welcome screen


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
        SnackBar(content: Text('Token must be exactly 6 digits')),
      );
      return;
    }


    final url = Uri.parse('http://192.168.1.100:3001/api/find/scheduled-visitor/$token');
    final response = await http.get(url);


    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['status']) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => WelcomeScreen(visitorData: data['results'], token: token),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['message'])),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to fetch data')),
      );
    }
  }


  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Confirm Logout'),
          content: Text('Are you sure you want to logout?'),
          actions: <Widget>[
            TextButton(
              child: Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text('Yes'),
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => LoginScreen(), // Assuming WelcomeScreen is your login screen
                  ),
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
          title: Text('Confirm Checkout'),
          content: Text('Are you sure you want to checkout?'),
          actions: <Widget>[
            TextButton(
              child: Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text('Yes'),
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
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: _confirmLogout,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                controller: _tokenController,
                maxLength: 6,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: 'Enter your 6-digit token',
                  counterText: '',
                  suffixIcon: IconButton(
                    icon: Icon(Icons.arrow_forward),
                    onPressed: _checkToken,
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
                onPressed: _confirmCheckout,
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
