import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';
import 'dart:convert';
import 'otp_screen.dart';

class EmailScreen extends StatefulWidget {
  @override
  _EmailScreenState createState() => _EmailScreenState();
}

class _EmailScreenState extends State<EmailScreen> {
  TextEditingController _emailController = TextEditingController();

  void _sendOtp(String email) async {
    // Generate a 6-digit OTP
    String otp = (100000 + (DateTime.now().millisecondsSinceEpoch % 900000)).toString().padLeft(6, '0');

      // Your SMTP server configuration
  final smtpServer = SmtpServer(
    'smtp.gmail.com',
    port: 587,
    
    username: 'pavithra.s@refex.co.in',
    password: 'abipavi2.0',
    ignoreBadCertificate: false, // if self-signed certificate
  );
    // Create the email message
    final message = Message()
      ..from = Address('pavithra.s@refex.co.in', 'Your Name')
      ..recipients.add(email)
      ..subject = 'Your OTP Code'
      ..text = 'Your OTP code is $otp';

    try {
      final sendReport = await send(message, smtpServer);
      print('Message sent: ' + sendReport.toString());

      // Update the email and OTP token in the database
      var url = Uri.parse('http://192.168.1.100:3001/api/visitors_master');
      var response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email, "token": otp}),
      );

      if (response.statusCode == 200) {
        // Navigate to OTP screen
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OtpScreen(email: email, otp: otp),
          ),
        );
      } else {
        print('Failed to update the database: ${response.body}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update the database. Please try again.'),
          ),
        );
      }
    } on MailerException catch (e) {
      print('Message not sent.');
      print(e.toString());
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to send OTP. Please try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Enter Email Address'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              keyboardType: TextInputType.emailAddress,
              controller: _emailController,
              decoration: InputDecoration(labelText: 'Enter Email Address'),
            ),
            SizedBox(height: 16.0),
            ElevatedButton(
              onPressed: () {
                String email = _emailController.text;
                // Simple email validation
                if (email.contains('@') && email.contains('.')) {
                  _sendOtp(email);
                } else {
                  // Show error message if email is not valid
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Please enter a valid email address'),
                    ),
                  );
                }
              },
              child: Text('Generate OTP'),
            ),
          ],
        ),
      ),
    );
  }
}
