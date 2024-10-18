import 'package:flutter/material.dart';
import '../new_visitor/phone_number_screen.dart';
import 'walk_in_status.dart';
import 'scheduled_visits.dart';
import 'admin_dashboard.dart';

import '../checkout_screen.dart';
import '../return_visitor_model/ReturningVisitorScreen.dart';
import 'id_generation_page.dart';
import 'walkin_approve.dart';
import 'admin_create_scheduled_appointments.dart';
import 'appointment_list_page.dart';
import 'mis_report.dart'; // Import the MIS Report Screen


class WelcomeAdminHome extends StatelessWidget {
  final String userEmail;


  WelcomeAdminHome({required this.userEmail});


  @override
  Widget build(BuildContext context) {
    // Check the screen width
    bool isMobile = MediaQuery.of(context).size.width < 600;


    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal[200], // Set the background color of the AppBar
        leading: Builder(
          builder: (context) => IconButton(
            icon: Icon(Icons.menu),
            onPressed: () {
              Scaffold.of(context).openDrawer();
            },
          ),
        ),
        title: Text('Welcome Admin'),
        actions: [
          IconButton(
            icon: Icon(Icons.notifications),
            onPressed: () {
              // Handle notifications action
            },
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              child: Text(
                'Navigation',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                ),
              ),
              decoration: BoxDecoration(
                color: Colors.blue,
              ),
            ),
            ListTile(
              leading: Icon(Icons.dashboard),
              title: Text('Dashboard'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => AdminDashboard(userEmail: userEmail)),
                );
              },
            ),
            // ListTile(
            //   leading: Icon(Icons.directions_walk),
            //   title: Text('WalkIns Status'),
            //   onTap: () {
            //     Navigator.push(
            //       context,
            //       MaterialPageRoute(builder: (context) => WalkInVisitsPage()),
            //     );
            //   },
            // ),
            // ListTile(
            //   leading: Icon(Icons.check),
            //   title: Text('Walk-in Approval'),
            //   onTap: () {
            //     Navigator.push(
            //       context,
            //       MaterialPageRoute(builder: (context) => WalkInApprovePage()),
            //     );
            //   },
            // ),
            ListTile(
              leading: Icon(Icons.schedule),
              title: Text('Scheduled Visit Approval'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ScheduledVisitsPage()),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.badge),
              title: Text('ID Card Generation'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => IdGenerationPage()),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.accessibility_new), // Add icon for accessibility
              title: Text('Accessibilities'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => WelcomeAdminHome(userEmail: userEmail)), // Redirect to adminwelcome.dart
                );
              },
            ),
                    ListTile(
            leading: Icon(Icons.event), // Add icon for accessibility
            title: Text('AppointmentListPage'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => AppointmentListPage()), // Redirect to adminwelcome.dart
              );
            },
          ),
            ListTile(
              leading: Icon(Icons.pie_chart), // Icon for MIS Report
              title: Text('MIS Report'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => VisitorReportScreen()), // Redirect to MIS Report screen
                );
              },
            ),
          ],
        ),
      ),
      body: isMobile
          ? SingleChildScrollView( // Enable scrolling on mobile screens
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: _buildButtons(context),
              ),
            )
          : Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: _buildButtons(context),
              ),
            ),
    );
  }


  List<Widget> _buildButtons(BuildContext context) {
    return [
      SizedBox(height: 20.0), // Adjust vertical spacing
      _buildButton(context, 'Create New Visitor', Icons.person_add, Colors.redAccent, () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => VisitorPhoneNumberScreen()),
        );
      }),
      SizedBox(height: 20.0), // Adjust vertical spacing
      _buildButton(context, 'Create Returning Visitor', Icons.autorenew, Colors.greenAccent, () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => ReturningVisitorScreen()),
        );
      }),
      SizedBox(height: 20.0), // Adjust vertical spacing
      _buildButton(context, 'CheckOut', Icons.exit_to_app, Colors.blueAccent, () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => CheckoutScreen()),
        );
      }),
      SizedBox(height: 20.0), // Adjust vertical spacing
      _buildButton(context, 'Create Scheduled Appointment', Icons.calendar_today, Colors.orangeAccent, () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => AdminCreateScheduledAppointments(userEmail: userEmail)), // Navigate with userEmail
        );
      }),
    ];
  }


  Widget _buildButton(BuildContext context, String text, IconData icon, Color color, Function() onTap) {
    double buttonWidth = MediaQuery.of(context).size.width < 600 ? 250.0 : 300.0;
    double buttonHeight = 100.0;


    return GestureDetector(
      onTap: onTap,
      child: Card(
        color: color,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15.0),
        ),
        child: Container(
          width: buttonWidth,
          height: buttonHeight,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: Colors.white,
                size: 40.0, // Adjust icon size as needed
              ),
              SizedBox(height: 8.0), // Adjust vertical spacing between icon and text
              Text(
                text,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20, // Increased font size
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}



