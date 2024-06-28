import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';
import 'id_generation_page.dart';
import 'walk_in_status.dart';
import 'scheduled_visits.dart';
import 'walkin_approve.dart';
import 'admin_dashboard.dart';
import 'adminwelcome.dart';

class ScheduledVisitsPage extends StatefulWidget {
  @override
  _ScheduledVisitsPageState createState() => _ScheduledVisitsPageState();
}

class _ScheduledVisitsPageState extends State<ScheduledVisitsPage> {
  List<Map<String, dynamic>> appointments = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchScheduledVisits();
  }

  Future<void> fetchScheduledVisits() async {
    final url =
        'http://192.168.1.100:3001/api/today_scheduled_visitors/wating_for_approved';
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == true) {
          setState(() {
            appointments = List<Map<String, dynamic>>.from(
              data['results'].map((appointment) {
                return {
                  'id': appointment['id'],
                  'sv_id': appointment['sv_id'],
                  'host': {
                    'name': appointment['Host_name'],
                    'email': appointment['Host_email'],
                    'phone': appointment['Host_phone'],
                  },
                  'visitor': {
                    'name': appointment['visitor_name'],
                    'email': appointment['visitor_email'],
                    'phone': appointment['visitor_phone'],
                  },
                  'appointmentDate': appointment['appointment_date'],
                  'validTill': appointment['valid_till'],
                  'is_admin_approved': appointment['is_admin_approved'],
                };
              }),
            );
            isLoading = false;
          });

          // Print ids in terminal
          appointments.forEach((appointment) {
            print(
                'ID: ${appointment['id']}, SV ID: ${appointment['sv_id']}');
          });
        }
      } else {
        throw Exception('Failed to load scheduled visits');
      }
    } catch (e) {
      print(e);
      setState(() {
        isLoading = false;
      });
    }
  }

  String formatDate(String dateStr) {
    DateTime date = DateTime.parse(dateStr);
    return DateFormat('yyyy-MM-dd hh:mm a').format(date);
  }

  Future<void> updateAppointment(int id, String visitorEmail) async {
    try {
      // Generate a random 6-digit numeric code for visitor_token
      Random random = Random();
      String visitorToken =
          random.nextInt(999999).toString().padLeft(6, '0');

      final url =
          'http://192.168.1.100:3001/api/scheduledvisitors/$id';
      final response = await http.put(
        Uri.parse(url),
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "is_admin_approved": 1,
          "visitor_token": visitorToken,
          "check_in": DateFormat('yyyy-MM-dd HH:mm:ss')
              .format(DateTime.now()), // Assuming check_in needs current timestamp
        }),
      );

      if (response.statusCode == 200) {
        print('Appointment with ID $id updated successfully');

        // Send email to visitor
        await sendMail(visitorEmail, visitorToken);
        print(
            'Email sent to $visitorEmail with visitor token: $visitorToken');
      } else {
        throw Exception('Failed to update appointment with ID $id');
      }
    } catch (e) {
      print('Error updating appointment: $e');
    }
  }

  Future<void> sendMail(String recipient, String visitorToken) async {
    String username = 'pavithra.s@refex.co.in'; // Your email username
    String password = 'abipavi2.0'; // Your email password

    final smtpServer = gmail(username, password);

    final message = Message()
      ..from = Address(username, 'Your Name')
      ..recipients.add(recipient)
      ..subject = 'Your Visit Invitation'
      ..text =
          'Dear visitor,\n\nYour visit has been approved.\n\nVisitor Token: $visitorToken\n\nBest regards,\nYour Company';

    try {
      final sendReport = await send(message, smtpServer);
      print('Message sent: ' + sendReport.toString());
    } catch (e) {
      print('Error sending email: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal[200], // Set the background color of the AppBar
        title: Text('Scheduled Visits'),
        leading: Builder(
          builder: (context) => IconButton(
            icon: Icon(Icons.menu),
            onPressed: () {
              Scaffold.of(context).openDrawer();
            },
          ),
        ),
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
              title: Text('Admin Dashboard'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => AdminDashboard()),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.directions_walk),
              title: Text('Walk-in Status'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => WalkInVisitsPage()),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.check),
              title: Text('Walk-in Approve Model'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => WalkInApprovePage()),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.schedule),
              title: Text('Scheduled Visits'),
              onTap: () {
                Navigator.pop(context); // Close drawer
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
                  MaterialPageRoute(builder: (context) => WelcomeAdminHome()), // Redirect to adminwelcome.dart
                );
              },
            ),
          ],
        ),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: appointments.length,
              itemBuilder: (context, index) {
                final appointment = appointments[index];
                final host = appointment['host'];
                final visitor = appointment['visitor'];
                return Card(
                  margin: EdgeInsets.all(10.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15.0),
                  ),
                  elevation: 5.0,
                  child: Padding(
                    padding: EdgeInsets.all(15.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionTitle('Host Details'),
                        _buildDetailRow(
                            'Name', host['name'], Icons.person),
                        _buildDetailRow(
                            'Email', host['email'], Icons.email),
                        _buildDetailRow(
                            'Phone', host['phone'], Icons.phone),
                        SizedBox(height: 10.0),
                        _buildSectionTitle('Visitor Details'),
                        _buildDetailRow(
                            'Name', visitor['name'], Icons.person_outline),
                        _buildDetailRow(
                            'Email', visitor['email'], Icons.email_outlined),
                        _buildDetailRow(
                            'Phone', visitor['phone'], Icons.phone_outlined),
                        SizedBox(height: 10.0),
                        _buildSectionTitle('Appointment Details'),
                        _buildDetailRow('Date',
                            formatDate(appointment['appointmentDate']),
                            Icons.date_range),
                        _buildDetailRow(
                            'Valid Till',
                            formatDate(appointment['validTill']),
                            Icons.access_time),
                        SizedBox(height: 10.0),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            ElevatedButton(
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (BuildContext context) {
                                    return AlertDialog(
                                      title: Text('Send Invite'),
                                      content: Text(
                                          'Are you sure you want to send an invite to ${visitor['name']}?'),
                                      actions: <Widget>[
                                        TextButton(
                                          child: Text('Cancel'),
                                          onPressed: () {
                                            Navigator.of(context).pop();
                                          },
                                        ),
                                        TextButton(
                                          child: Text('Send'),
                                          onPressed: () {
                                            Navigator.of(context).pop();
                                            updateAppointment(
                                                appointment['id'],
                                                visitor['email']);
                                          },
                                        ),
                                      ],
                                    );
                                  },
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                              ),
                              child: Text('Send Invite'),
                            ),
                            SizedBox(width: 10.0),
                            ElevatedButton(
                              onPressed: () {
                                // Implement cancel invite logic
                                print(
                                    'Cancel Invite pressed for ${visitor['name']}');
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                              ),
                              child: Text('Cancel Invite'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: 5.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18.0,
          fontWeight: FontWeight.bold,
          color: Colors.pink[900],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.blueAccent),
          SizedBox(width: 5.0),
          Text(
            '$label: ',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }
}
