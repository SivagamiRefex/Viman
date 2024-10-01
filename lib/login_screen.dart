import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:bcrypt/bcrypt.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home_screen.dart';
import 'admin_model/admin_dashboard.dart';
import 'admin_model/id_generation_page.dart';
import '../host_module/hostwelcome.dart';
import 'superadminwelcome.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  // Check if the user is already logged in by looking for the saved token
  Future<void> _checkLoginStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? savedToken = prefs.getString('auth_token');

    if (savedToken != null) {
      // User is already logged in, redirect to the dashboard
      final String? userType = prefs.getString('user_type');
      _navigateToDashboard(userType!);
    }
  }

  Future<void> _login() async {
    final email = _emailController.text;
    final password = _passwordController.text;

    try {
      final response =
          await http.get(Uri.parse('https://viman.refex.group/api/users'));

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
              // Save the token and user type locally
              SharedPreferences prefs = await SharedPreferences.getInstance();
              await prefs.setString('auth_token', user['token'] ?? '');
              await prefs.setString('user_type', user['user_type']);

              print('Logged in user email: $email');
              _navigateToDashboard(user['user_type']);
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

  // Redirect to the appropriate dashboard based on user type
  void _navigateToDashboard(String userType) {
    switch (userType) {
      case 'Visitor':
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => HomeScreen()),
        );
        break;
      case 'Admin':
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => AdminDashboard(userEmail: _emailController.text)),
        );
        break;
      case 'Host':
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (context) => DashboardPage(userEmail: _emailController.text)),
        );
        break;
      case 'SuperAdmin':
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => WelcomeSuperAdminApp()),
        );
        break;
      default:
        _showError('Invalid user type');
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

  Future<void> _logout() async {
    // Clear saved preferences
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_type');

    // Redirect to login screen
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isLargeScreen = screenSize.width > 600;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Image.asset(
              'assets/LOGO_Refex.png',
              width: 90,
              height: 60,
            ),
            Row(
              children: [
                Image.asset(
                  'assets/v_logo.png',
                  width: 100,
                  height: 80,
                ),
                SizedBox(width: 8),
                IconButton(
                  icon: Icon(Icons.logout),
                  onPressed: _logout, // Logout button action
                ),
              ],
            ),
          ],
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/Login_Page.jpg',
              fit: BoxFit.cover,
            ),
          ),
          Align(
            alignment: isLargeScreen ? Alignment.centerRight : Alignment.center,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                elevation: 8.0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.0),
                ),
                color: Colors.indigo[200],
                child: Container(
                  width: isLargeScreen ? screenSize.width * 0.5 : screenSize.width * 0.8,
                  height: screenSize.height * 0.5,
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
                            labelStyle: TextStyle(color: Colors.white),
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
                            labelStyle: TextStyle(color: Colors.white),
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