import 'package:flutter/material.dart';
import 'package:visitor_management_app/home_screen.dart';
import 'package:visitor_management_app/new_visitor/emailscreen.dart';
import 'login_screen.dart';
import 'new_visitor/phone_number_screen.dart';
//import './new_visitor/emailscreen.dart';
//import './return_visitor_model/ReturningVisitorScreen.dart';
//import './admin_model/adminwelcome.dart';
import 'new_visitor/visit_type_screen.dart';
import 'new_visitor/nda_form.dart';

void main() {
  runApp(VisitorManagementApp());
}

class VisitorManagementApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Viman',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: LoginScreen(),
    );
  }
}
