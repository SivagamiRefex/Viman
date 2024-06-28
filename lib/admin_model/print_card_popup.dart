import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class PrintCardPopup extends StatelessWidget {
  final dynamic visitor;

  PrintCardPopup({required this.visitor});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.0),
      ),
      elevation: 0.0,
      backgroundColor: Colors.transparent,
      child: SingleChildScrollView(
        child: Container(
          padding: EdgeInsets.all(20.0),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.rectangle,
            borderRadius: BorderRadius.circular(20.0),
            boxShadow: [
              BoxShadow(
                color: Colors.black,
                blurRadius: 10.0,
                offset: const Offset(0.0, 10.0),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Image.asset(
                'assets/LOGO_Refex.png',
                width: 100, // Adjust size as needed
                height: 100, // Adjust size as needed
              ),
              SizedBox(height: 16.0),
              CircleAvatar(
                radius: 50,
                backgroundImage: MemoryImage(base64Decode(visitor['visitor_photo'] ?? '')),
              ),
              SizedBox(height: 16.0),
              Text(
                visitor['visitor_name'] ?? '',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18.0),
              ),
              SizedBox(height: 8.0),
              Text(
                visitor['visitor_phone'] ?? '',
                style: TextStyle(fontSize: 16.0),
              ),
              SizedBox(height: 8.0),
              Text(
                visitor['visitor_email'] ?? 'Email not provided',
                style: TextStyle(fontSize: 16.0),
              ),
              SizedBox(height: 16.0),
              Text(
                'Host: ${visitor['host_name'] ?? ''}',
                style: TextStyle(fontSize: 16.0),
              ),
              SizedBox(height: 8.0),
              Text(
                  'Date & Time: ${_formatDateTime(visitor['check_in'])}',
                    style: TextStyle(fontSize: 16.0),
              ),
              SizedBox(height: 16.0),
              Text(
                'Check Out Token: ${visitor['token'] ?? ''}',
                style: TextStyle(fontSize: 16.0),
              ),
              SizedBox(height: 16.0),
              Text(
                'Please Return the Card to the Admin When Returning',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14.0, fontStyle: FontStyle.italic),
              ),
              SizedBox(height: 24.0),
              ElevatedButton(
                onPressed: () {
                  // Implement printing logic or close the dialog
                  Navigator.pop(context);
                },
                child: Text('Print'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _formatDateTime(String dateTimeString) {
  if (dateTimeString != null && dateTimeString.isNotEmpty) {
    DateTime dateTime = DateTime.parse(dateTimeString);
    return DateFormat('yyyy-MM-dd hh:mm:ss a').format(dateTime);
  }
  return '';
}
