import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:bcrypt/bcrypt.dart';
import 'home_screen.dart';
import 'admin_model/admin_dashboard.dart';
import 'admin_model/id_generation_page.dart';
import '../host_module/hostwelcome.dart';
import 'superadminwelcome.dart';
import 'admin_model/admin_dashboard.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;

  Future<void> _login() async {
    final email = _emailController.text;
    final password = _passwordController.text;

    try {
      final response =
          await http.get(Uri.parse('http://192.168.1.100:3001/api/users'));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data is Map<String, dynamic> && data['status'] == true) {
          final List<dynamic> users = data['results'];

          final user = users.firstWhere(
            (dynamic user) =>
                user is Map<String, dynamic> && user['email'] == email,
            orElse: () => null,
          );

          if (user != null && user is Map<String, dynamic>) {
            final String? hashedPassword = user['password'] as String?;
            final passwordMatches = hashedPassword != null &&
                BCrypt.checkpw(password, hashedPassword);

            if (passwordMatches) {
              print('Logged in user email: $email');
              switch (user['user_type']) {
                case 'Visitor':
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => HomeScreen()),
                  );
                  break;
                case 'Admin':
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => AdminDashboard()),
                  );
                  break;
                case 'Host':
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                        builder: (context) =>
                            DashboardPage(userEmail: email)),
                  );
                  break;
                case 'SuperAdmin':
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                        builder: (context) => WelcomeSuperAdminApp()),
                  );
                  break;
                default:
                  _showError('Invalid user type');
              }
            } else {
              _showError('Incorrect email or password');
            }
          } else {
            _showError('Incorrect email or password');
          }
        } else {
          _showError('Failed to fetch user data');
        }
      } else {
        _showError('Failed to fetch user data');
      }
    } catch (error, stacktrace) {
      print('Error: $error');
      print('Stacktrace: $stacktrace');
      _showError('An error occurred. Please try again later.');
    }
  }

  void _showError(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isLargeScreen = screenSize.width > 600; // Define the threshold for large screens

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween, // Align elements in a row with space between them
          children: [
            // Logo on the left
            Image.asset(
              'assets/LOGO_Refex.png', // Update with your logo path
              width: 90, // Adjust the size of the logo as needed
              height: 60,
            ),
            // Image and title on the right
            Row(
              children: [
                Image.asset(
                  'assets/v_logo.png', // Path to your small image
                  width: 100, // Set the width of the small image
                  height: 80, // Set the height of the small image
                ),
                SizedBox(width: 8), // Add some spacing between the image and the title
                
              ],
            ),
          ],
        ),
        elevation: 0, // Remove app bar elevation
        backgroundColor: Colors.transparent, // Make app bar transparent
      ),
      extendBodyBehindAppBar: true, // Extend background behind app bar
      body: Stack(
        children: [
          // Background image
          Positioned.fill(
            child: Image.asset(
              'assets/Login Page.jpg', // Make sure this path is correct
              fit: BoxFit.cover,
            ),
          ),
          // Login form
          Align(
            alignment: isLargeScreen ? Alignment.centerRight : Alignment.center, // Adjust alignment based on screen size
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                elevation: 8.0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.0),
                ),
                color: Colors.indigo[200],
                child: Container(
                  width: isLargeScreen ? screenSize.width * 0.5 : screenSize.width * 0.8, // Adjust the width of the card based on screen size
                  height: screenSize.height * 0.5, // Adjust the height of the card
                  padding: const EdgeInsets.all(16.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        TextFormField(
                          controller: _emailController,
                          decoration: InputDecoration(
                            labelText: 'Email',
                            labelStyle: TextStyle(color: Colors.white), // Text color
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your email';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 16),
                        TextFormField(
                          controller: _passwordController,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            labelStyle: TextStyle(color: Colors.white), // Text color
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword ? Icons.visibility : Icons.visibility_off,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                            ),
                          ),
                          obscureText: _obscurePassword,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your password';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            if (_formKey.currentState!.validate()) {
                              _login();
                            }
                          },
                          child: Text('Login'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
