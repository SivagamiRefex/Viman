import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:math';
import 'OtpValidatorScreen.dart';

class VisitorPhoneNumberScreen extends StatefulWidget {
  @override
  _VisitorPhoneNumberScreenState createState() => _VisitorPhoneNumberScreenState();
}

class _VisitorPhoneNumberScreenState extends State<VisitorPhoneNumberScreen> {
  final TextEditingController _phoneNumberController = TextEditingController();
  bool _isButtonEnabled = false; // For enabling/disabling button
  String _otp = ""; // To store generated OTP

  @override
  void initState() {
    super.initState();
    _phoneNumberController.addListener(_validatePhoneNumber); // Add listener to validate phone number
  }

  void _validatePhoneNumber() {
    String phoneNumber = _phoneNumberController.text.trim();
    if (phoneNumber.length == 10) {
      setState(() {
        _isButtonEnabled = true; // Enable button when 10 digits are entered
      });
    } else {
      setState(() {
        _isButtonEnabled = false; // Disable button if phone number is not valid
      });
    }
  }

  // Function to check if the phone number already exists in the database
  Future<bool> _isPhoneNumberExists(String phoneNumber) async {
    final response = await http.get(
      Uri.parse('https://viman.refex.group/api/getIdbyphone/$phoneNumber'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      // Assuming the API returns a non-null result if the phone number exists
      return data['results'] != null;
    }
    return false;
  }

  // Function to generate OTP and send SMS
  Future<void> _sendOtp(BuildContext context) async {
    String phoneNumber = _phoneNumberController.text.trim();

    if (phoneNumber.length != 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid 10-digit phone number')),
      );
      return;
    }

    // Check if the phone number already exists
    bool isExists = await _isPhoneNumberExists(phoneNumber);
    if (isExists) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('⚠️ This phone number is already registered. Please use a different number.')),
      );
      return;
    }

    // Generate a random 6-digit OTP
    _otp = _generateOtp();

    // Construct the SMS sending API URL
    String apiUrl = "https://smsssl.dial4sms.com/api/v2/SendSMS?SenderId=REFVMN&Message=Hi Visitor,%0AThanks for the registration.%0AUse the following one-time password (OTP) to sign in to the VIMAN App.%0AOTP Token: $_otp REFEX&MobileNumbers=$phoneNumber&TemplateId=1107172838780372043&ApiKey=5Z3cANWdND2USjjknx9cTOF4teOxQYmPTTOR7QZpdpw=&ClientId=96e2d8fc-6f6e-4e6c-9b3a-82fe6d112ca4";

    try {
      // Send the OTP request
      var response = await http.get(Uri.parse(apiUrl));

      if (response.statusCode == 200) {
        // Save the phone number and OTP to the database
        await _savePhoneNumberAndOtp(phoneNumber, _otp);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('OTP sent successfully!')),
        );
        // Navigate to the OtpValidatorScreen after sending OTP
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => OtpValidatorScreen(phoneNumber: phoneNumber)),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to send OTP. Please try again.')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  // Function to save phone number and OTP to the database
  Future<void> _savePhoneNumberAndOtp(String phoneNumber, String otp) async {
    final response = await http.post(
      Uri.parse('https://viman.refex.group/api/createVisitorForSMSOTP'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, String>{
        'phone': phoneNumber,
        'token': otp,
      }),
    );

    if (response.statusCode != 201) {
      throw Exception('Failed to save phone number and OTP.');
    }
  }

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
  leading: IconButton(
    icon: Container(
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: Colors.teal,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: const Icon(
        Icons.arrow_back_ios_new, // Sleek back icon
        color: Colors.white,
        size: 24,
      ),
    ),
    onPressed: () {
      Navigator.of(context).pop(); // Navigate back to the previous screen
    },
  ),
  title: const Text(
    'Enter Your Phone Number',
    style: TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.bold,
      color: Colors.black,
    ),
  ),
  centerTitle: true, // Ensures the title is centered
  actions: [
    Padding(
      padding: const EdgeInsets.only(right: 8.0), // Adds some padding for aesthetics
      child: Image.asset(
        'assets/v_logo.png',
        width: 100,
        height: 80,
        fit: BoxFit.contain,
      ),
    ),
  ],
  elevation: 0,
  backgroundColor: Colors.transparent,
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
                      boxShadow: const [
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
                  maxLength: 10, // Ensure only 10 digits are entered
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly, // Allow only digits
                  ],
                  decoration: const InputDecoration(
                    hintText: 'Enter Phone Number',
                    counterText: "", // Hide character counter
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                    prefixIcon: Icon(Icons.phone, color: Colors.teal),
                  ),
                ),

                  ),
                  SizedBox(height: screenHeight * 0.04),
                  ElevatedButton(
                    onPressed: _isButtonEnabled ? () => _sendOtp(context) : null, // Enable/disable button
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
