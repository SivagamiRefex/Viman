import 'dart:math';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'OtpValidatorScreen.dart';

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

    if (response.statusCode == 201) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => OtpValidatorScreen(email: email),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to send email. Please try again.')),
      );
    }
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
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _emailController,
                decoration: InputDecoration(labelText: 'Email Address'),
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
                child: Text('Send Email'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
