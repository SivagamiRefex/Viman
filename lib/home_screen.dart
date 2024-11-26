import 'package:flutter/material.dart';
import 'package:visitor_management_app/login_screen.dart';
import 'checkout_screen.dart'; // Import your checkout screen
import 'new_visitor/emailscreen.dart';
import '../return_visitor_model/ReturningVisitorScreen.dart';
import 'already_have_invite_screen.dart'; // Import your new screen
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
              // Call logout functionality from LoginScreen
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

    final double commonWidth = MediaQuery.of(context).size.width * 0.8;

  return WillPopScope(
    onWillPop: () async {
      return false; 
    },
    child: Scaffold(
 appBar: AppBar(
  title: Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Image.asset(
        'assets/v_logo.png',
        width: 100,
        height: 80,
      ),
      Row( 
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
                  image: AssetImage('assets/Introduction-Page.jpg'),
                  fit: BoxFit.cover, 
                ),
        ),
      
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Centered Logo
                Container(
                  width: 350,
                  height: 180,
                  margin: const EdgeInsets.only(bottom: 0), // Further reduce bottom margin
                  child: Image.asset('assets/LOGO_Refex.png'),
                ),
                // Welcome Text
                const Padding(
                  padding: EdgeInsets.only(top: 0.0), // Removed top padding
                  child: Text(
                    'Welcomes You!',
                    style: TextStyle(
                      fontSize: 62,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Container(
                    width: 1159, // Set common width for text field
                    child: TextField(
                      controller: _tokenController,
                      maxLength: 6,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText:
                            'Already Have An Invite? ....... Please Enter Your Code Here.....',
                        counterText: '',
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.arrow_forward),
                          onPressed: _checkToken,
                        ),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                ),
             
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ReturningVisitorScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.person,  color: Colors.white),
                        label: const Text(
                          'I am a returning visitor here',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white ),


                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.indigo[300],
                          textStyle: const TextStyle(fontSize: 24),
                         
                          minimumSize: Size(commonWidth * 0.48,
                              140), // Set common width for buttons
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => VisitorPhoneNumberScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.person_add,  color: Colors.white),
                        label: const Text(
                          'I am a new visitor',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white),
                         
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.indigo[300],
                          textStyle: const TextStyle(fontSize: 24),
                          minimumSize: Size(commonWidth * 0.46,
                              140), // Set common width for buttons
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Container(
                    width: 1179, // Set common width for button
                    child: ElevatedButton.icon(
                      onPressed: _confirmCheckout,
                      icon: const Icon(Icons.exit_to_app),
                      label: const Text(
                        'I wish to checkout',
                        textAlign: TextAlign.center,
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        textStyle: const TextStyle(fontSize: 18),
                        minimumSize: const Size(double.infinity, 60),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
     
      ),
    );
  }
}


