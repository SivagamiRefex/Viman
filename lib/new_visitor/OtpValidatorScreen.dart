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
              const SnackBar(content: Text('Invalid token. Please try again.')),
            );
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to validate OTP. Please try again.'),
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to validate OTP. Please try again.'),
          ),
        );
      }
    }
  }

@override
Widget build(BuildContext context) {
  final isLargeScreen = MediaQuery.of(context).size.width > 600;

  return WillPopScope(
    onWillPop: () async {
      return false; // Disable back navigation
    },
    child: Scaffold(
      appBar: AppBar(
        leading: Container(), // Disable back button
        title: Stack(
          alignment: Alignment.center,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Image.asset(
                'assets/v_logo.png',
                width: 100,
                height: 80,
              ),
            ),
            const Center(
              child: Text(
                'Enter OTP',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
          ],
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
    
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background Image
          Positioned.fill(
            child: Image.asset(
              'assets/Enter-Email.jpg',
              fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Align(
              alignment: isLargeScreen ? Alignment.centerRight : Alignment.center,
              child: Container(
                width: isLargeScreen ? MediaQuery.of(context).size.width * 0.6 : null,
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Enter Verification Code',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 20),
                      // OTP Input Fields
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(6, (index) {
                          return Container(
                            width: 60,
                            height: 60,
                            margin: const EdgeInsets.symmetric(horizontal: 6.0),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: const Color.fromRGBO(0, 150, 136, 1),
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 6,
                                  offset: Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Center(
                              child: TextFormField(
                                controller: _otpControllers[index],
                                decoration: const InputDecoration(
                                  counterText: "",
                                  border: InputBorder.none,
                                ),
                                keyboardType: TextInputType.number,
                                maxLength: 1,
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 24),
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
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: _validateOtp,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 30,
                            vertical: 15,
                          ),
                          textStyle: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text('Validate OTP',  style: TextStyle(
    color: Colors.white, // Set text color to white
    fontSize: 18,       // Optional: Adjust font size if needed
    fontWeight: FontWeight.bold, // Optional: Add bold styling for emphasis
  ),),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

}
