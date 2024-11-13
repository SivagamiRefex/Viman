import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'visit_type_screen.dart';

class OtpValidatorScreen extends StatefulWidget {
  final String phoneNumber;

  OtpValidatorScreen({required this.phoneNumber});

  @override
  _OtpValidatorScreenState createState() => _OtpValidatorScreenState();
}

class _OtpValidatorScreenState extends State<OtpValidatorScreen> {
  final _otpControllers = List<TextEditingController>.generate(
    6,
    (index) => TextEditingController(),
  );
  final _formKey = GlobalKey<FormState>();

  Future<void> _validateOtp() async {
    if (_formKey.currentState!.validate()) {
      final otp = _otpControllers.map((controller) => controller.text).join();
      final apiUrl =
          'https://viman.refex.group/api/otpvalidationbyphone/${widget.phoneNumber}';
      print('API URL: $apiUrl');

      final response = await http.get(
        Uri.parse(apiUrl),
      );

      if (response.statusCode == 200) {
        final responseBody = jsonDecode(response.body);
        print('Response Body: $responseBody');

        if (responseBody['status'] == true &&
            responseBody['status_code'] == 200) {
          final token = responseBody['results']['token'];
          print('Token from server: $token');
          print('Token entered by user: $otp');

          if (otp == token) {
            // Pass both phoneNumber and token to VisitTypeScreen
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => VisitTypeScreen(
                  phoneNumber: widget.phoneNumber,
                  // Include the token here
                ),
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Invalid token. Please try again.')),
            );
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to validate OTP. Please try again.'),
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to validate OTP. Please try again.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLargeScreen = MediaQuery.of(context).size.width > 600;

    return Scaffold(
      appBar: AppBar(
        title: Text('Enter OTP'),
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
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Align(
              alignment: isLargeScreen ? Alignment.centerRight : Alignment.center,
              child: Container(
                width: isLargeScreen ? MediaQuery.of(context).size.width * 0.6 : null, // Adjust width for large screens
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Enter Verification Code',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(6, (index) {
                          return Container(
                            width: 70,
                            height: 60,
                            margin: EdgeInsets.symmetric(horizontal: 6.0),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color.fromRGBO(223, 237, 131, 1).withOpacity(0.9),
                              border: Border.all(color: const Color.fromARGB(255, 189, 23, 23)),
                            ),
                            child: Center(
                              child: TextFormField(
                                controller: _otpControllers[index],
                                decoration: InputDecoration(
                                  counterText: "",
                                  border: InputBorder.none,
                                ),
                                keyboardType: TextInputType.number,
                                maxLength: 1,
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 24),
                                onChanged: (value) {
                                  if (value.length == 1 && index < 5) {
                                    FocusScope.of(context).nextFocus();
                                  } else if (value.isEmpty && index > 0) {
                                    FocusScope.of(context).previousFocus();
                                  }
                                },
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return '';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          );
                        }),
                      ),
                      SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: _validateOtp,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color.fromARGB(255, 189, 224, 181),
                          padding: EdgeInsets.symmetric(horizontal: 30, vertical: 10),
                          textStyle: TextStyle(fontSize: 20),
                        ),
                        child: Text('Validate OTP'),
                      ),
                      SizedBox(height: 20),
                    ],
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
