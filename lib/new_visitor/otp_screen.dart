import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'visit_type_screen.dart';
import 'package:http/http.dart' as http;


class OtpScreen extends StatelessWidget {
  final String email;
  final String otp;

  OtpScreen({required this.email, required this.otp});

  @override
  Widget build(BuildContext context) {
    TextEditingController _otpController = TextEditingController();

    return Scaffold(
      appBar: AppBar(
        title: Text('Enter OTP'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Enter the 6-digit OTP sent to $email',
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16.0),
            TextField(
              keyboardType: TextInputType.number,
              maxLength: 6,
              controller: _otpController,
              decoration: InputDecoration(labelText: 'Enter OTP'),
            ),
            SizedBox(height: 16.0),
            ElevatedButton(
              onPressed: () {
                if (_otpController.text == otp) {
                  // OTP is correct, navigate to the VisitTypeScreen
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => VisitTypeScreen(),
                    ),
                  );
                } else {
                  // Show error message if OTP is incorrect
                  Fluttertoast.showToast(
                    msg: 'Invalid OTP. Please try again.',
                    toastLength: Toast.LENGTH_SHORT,
                    gravity: ToastGravity.CENTER,
                  );
                }
              },
              child: Text('Verify OTP'),
            ),
          ],
        ),
      ),
    );
  }
}
