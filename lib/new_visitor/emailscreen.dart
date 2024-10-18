import 'dart:math';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
// import 'OtpValidatorScreen.dart';

class EmailScreen extends StatefulWidget {
  @override
  _EmailScreenState createState() => _EmailScreenState();
}

class _EmailScreenState extends State<EmailScreen> {
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  Future<void> _checkEmailAndSendEmail() async {
    if (_formKey.currentState!.validate()) {
      final email = _emailController.text;
      final response = await http.get(
        Uri.parse('http://192.168.1.100:3001/api/getId/$email'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['results']['visitor_id'] != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('⚠️ The above email ID is registered as a visitor already. Please go back and log in as a registered visitor.')),
          );
        } else {
          _sendEmail(email);
        }
      } else {
        _sendEmail(email);
      }
    }
  }

  Future<void> _sendEmail(String email) async {
    final token = _generateToken();
    final response = await http.post(
      Uri.parse('http://192.168.1.100:3001/api/createVisitorforotp'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, String>{
        'email': email,
        'token': token,
      }),
    );

    // if (response.statusCode == 201) {
    //   Navigator.push(
    //     context,
    //     // MaterialPageRoute(
    //     //   builder: (context) => OtpValidatorScreen(email: email),
    //     // ),
    //   );
    // } else {
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     SnackBar(content: Text('Failed to send email. Please try again.')),
    //   );
    // }
  }

  String _generateToken() {
    var rng = Random();
    return (rng.nextInt(900000) + 100000).toString(); // Generates a 6 digit random number
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Enter Email'),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/Enter-Email.jpg', // Replace with your background image path
              fit: BoxFit.cover,
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth >= 600) {
                  // Larger screens: Right alignment
                  return Container(
                    margin: EdgeInsets.only(right: 47.0), // Adjusted margin
                    padding: EdgeInsets.all(20.0),
                    width: MediaQuery.of(context).size.width * 0.5, // Increased width
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12.0),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.5),
                          spreadRadius: 2,
                          blurRadius: 5,
                          offset: Offset(0, 3), // changes position of shadow
                        ),
                      ],
                    ),
                    child: _buildForm(),
                  );
                } else {
                  // Smaller screens: Right alignment
                  return Container(
                    margin: EdgeInsets.only(right: 7.0), // Adjusted margin
                    padding: EdgeInsets.all(20.0),
                    width: MediaQuery.of(context).size.width * 0.8, // Increased width
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12.0),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.5),
                          spreadRadius: 2,
                          blurRadius: 5,
                          offset: Offset(0, 3), // changes position of shadow
                        ),
                      ],
                    ),
                    child: _buildForm(),
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Enter Email Address',
            style: TextStyle(
              fontSize: 18.0,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 10.0),
          TextFormField(
            controller: _emailController,
            decoration: InputDecoration(
              hintText: 'Email Address',
              filled: true,
              fillColor: Colors.grey[200],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0),
                borderSide: BorderSide.none,
              ),
              contentPadding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
            ),
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter an email address';
              }
              final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+'); // Basic email validation
              if (!emailRegex.hasMatch(value)) {
                return 'Please enter a valid email address';
              }
              return null;
            },
          ),
          SizedBox(height: 20),
          ElevatedButton(
            onPressed: _checkEmailAndSendEmail,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
              padding: EdgeInsets.symmetric(vertical: 14.0),
            ),
            child: Text('Send Email'),
          ),
        ],
      ),
    );
  }
}
