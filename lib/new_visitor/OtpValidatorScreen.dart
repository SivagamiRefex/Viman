import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'visit_type_screen.dart';


class OtpValidatorScreen extends StatefulWidget {
  final String email;


  OtpValidatorScreen({required this.email});


  @override
  _OtpValidatorScreenState createState() => _OtpValidatorScreenState();
}


class _OtpValidatorScreenState extends State<OtpValidatorScreen> {
  final _otpController = TextEditingController();
  final _formKey = GlobalKey<FormState>();


  Future<void> _validateOtp() async {
    if (_formKey.currentState!.validate()) {
      final apiUrl = 'http://192.168.1.100:3001/api/otpvalidation/${widget.email}';


      // Debug output for API URL
      print('API URL: $apiUrl');


      final response = await http.get(
        Uri.parse(apiUrl),
      );


      if (response.statusCode == 200) {
        final responseBody = jsonDecode(response.body);


        // Debug output for response body
        print('Response Body: $responseBody');


        // Ensure the structure matches the expected format
        if (responseBody['status'] == true && responseBody['status_code'] == 200) {
          final token = responseBody['results']['token'];


          // Debug output for token
          print('Token from server: $token');
          print('Token entered by user: ${_otpController.text}');


          if (_otpController.text == token) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) =>  VisitTypeScreen()),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Invalid token. Please try again.')),
            );
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to validate OTP. Please try again.')),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to validate OTP. Please try again.')),
        );
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Enter OTP'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _otpController,
                decoration: InputDecoration(labelText: 'OTP'),
                keyboardType: TextInputType.number,
                maxLength: 6,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter the OTP';
                  }
                  if (value.length != 6) {
                    return 'OTP should be 6 digits';
                  }
                  return null;
                },
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _validateOtp,
                child: Text('Validate OTP'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
