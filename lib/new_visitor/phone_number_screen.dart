import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:math';

class VisitorPhoneNumberScreen extends StatefulWidget {
  @override
  _VisitorPhoneNumberScreenState createState() => _VisitorPhoneNumberScreenState();
}

class _VisitorPhoneNumberScreenState extends State<VisitorPhoneNumberScreen> {
  final TextEditingController _phoneNumberController = TextEditingController();
  bool _isButtonEnabled = false;  // For enabling/disabling button
  String _otp = "";  // To store generated OTP

  @override
  void initState() {
    super.initState();
    _phoneNumberController.addListener(_validatePhoneNumber);  // Add listener to validate phone number
  }

  // Function to validate phone number length
  void _validatePhoneNumber() {
    String phoneNumber = _phoneNumberController.text.trim();
    if (phoneNumber.length == 10) {
      setState(() {
        _isButtonEnabled = true;  // Enable button when 10 digits are entered
      });
    } else {
      setState(() {
        _isButtonEnabled = false;  // Disable button if phone number is not valid
      });
    }
  }

  // Function to generate OTP and send SMS
  Future<void> _sendOtp(BuildContext context) async {
    String phoneNumber = _phoneNumberController.text.trim();

    if (phoneNumber.length != 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enter a valid 10-digit phone number')),
      );
      return;
    }

    // Generate a random 6-digit OTP
    _otp = _generateOtp();

    // Construct the API URL
    String apiUrl = "https://smsssl.dial4sms.com/api/v2/SendSMS?SenderId=REFVMN&Message=Hi Visitor,%0AThanks for the registration.%0AUse the following one-time password (OTP) to sign in to the VIMAN App.%0AOTP Token: $_otp REFEX&MobileNumbers=$phoneNumber&TemplateId=1107172838780372043&ApiKey=5Z3cANWdND2USjjknx9cTOF4teOxQYmPTTOR7QZpdpw=&ClientId=96e2d8fc-6f6e-4e6c-9b3a-82fe6d112ca4";

    try {
      // Send the OTP request
      var response = await http.get(Uri.parse(apiUrl));

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('OTP sent successfully!')),
        );
        // Navigate to the OtpValidatorScreen after sending OTP
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => OtpValidatorScreen(phoneNumber: phoneNumber)),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send OTP. Please try again.')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  // Function to generate a random 6-digit OTP
  String _generateOtp() {
    var random = Random();
    return (random.nextInt(900000) + 100000).toString();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    final double paddingRight = screenWidth > 600 ? 50 : 20;
    final double containerWidth = screenWidth > 600 ? screenWidth * 0.5 : screenWidth * 0.9;
    final double fontSize = screenWidth > 600 ? 24 : 18;
    final double buttonFontSize = screenWidth > 600 ? 20 : 16;
    final double textFontSize = screenWidth > 600 ? 16 : 12;

    return Scaffold(
      appBar: AppBar(
        title: Text('Enter Phone Number'),
        centerTitle: true,
        backgroundColor: Colors.teal,
        elevation: 0,
      ),
      body: Stack(
        children: [
          // Background image
          Positioned.fill(
            child: Image.asset(
              "assets/Enter-Email.jpg",
              fit: BoxFit.cover,
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: EdgeInsets.only(right: paddingRight),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Enter your phone number to receive OTP',
                    style: TextStyle(
                      fontSize: fontSize,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: screenHeight * 0.05),
                  Container(
                    width: containerWidth,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _phoneNumberController,
                      keyboardType: TextInputType.phone,
                      maxLength: 10,  // Ensure only 10 digits are entered
                      decoration: InputDecoration(
                        hintText: 'Enter Phone Number',
                        counterText: "",  // Hide character counter
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                        prefixIcon: Icon(Icons.phone, color: Colors.teal),
                      ),
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.04),
                  ElevatedButton(
                    onPressed: _isButtonEnabled ? () => _sendOtp(context) : null,  // Enable/disable button
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      padding: EdgeInsets.symmetric(
                          horizontal: screenWidth * 0.1, vertical: screenHeight * 0.02),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      shadowColor: Colors.black12,
                      elevation: 8,
                    ),
                    child: Text(
                      'Request OTP',
                      style: TextStyle(
                        fontSize: buttonFontSize,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  Text(
                    'We will send an OTP to verify your phone number.',
                    style: TextStyle(
                      color: Colors.black54,
                      fontSize: textFontSize,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// OTP Validator Screen
class OtpValidatorScreen extends StatelessWidget {
  final String phoneNumber;

  OtpValidatorScreen({required this.phoneNumber});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Enter OTP'),
        backgroundColor: Colors.teal,
      ),
      body: Center(
        child: Text('OTP has been sent to $phoneNumber'),
      ),
    );
  }
}
