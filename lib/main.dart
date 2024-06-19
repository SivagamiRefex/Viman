import 'package:flutter/material.dart';
import 'login_screen.dart';
import '../host_module/hostwelcome.dart';
import '../host_module/visitor_requests_page.dart';
import '../host_module/create_appointment_page.dart'; // Ensure the path is correct

void main() {
  runApp(VisitorManagementApp());
}

class VisitorManagementApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Visitor Management',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      initialRoute: '/dashboard',
      routes: {
        '/dashboard': (context) => DashboardPage(),
        '/visitor_requests': (context) => VisitorRequestsPage(),
         '/create_appointment': (context) => CreateAppointmentPage(),
      },
    );
  }
}
