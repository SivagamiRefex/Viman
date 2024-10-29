import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'appointment_list_page.dart';
import 'admin_dashboard.dart';
import 'adminwelcome.dart';
import 'id_generation_page.dart';
import 'scheduled_visits.dart';
import 'walk_in_status.dart';
import 'mis_report.dart';

class Visitor {
  final String visitorName;
  final String visitorPhoto;
  final String hostName;
  final String hostProfile;
  final String hostEmail;
  final String hostPhone;
  final String hostDepartment;
  final String hostAvailability;
  final DateTime checkIn;
  final bool isApproved;
  final String rejectionReason;
  final String walkinVisitorId;

  Visitor({
    required this.visitorName,
    required this.visitorPhoto,
    required this.hostName,
    required this.hostProfile,
    required this.hostEmail,
    required this.hostPhone,
    required this.hostDepartment,
    required this.hostAvailability,
    required this.checkIn,
    required this.isApproved,
    this.rejectionReason = '',
    required this.walkinVisitorId,
  });

  factory Visitor.fromJson(Map<String, dynamic> json, bool isApproved) {
    return Visitor(
      visitorName: json['visitor_name'] ?? 'No Name',
      visitorPhoto: json['visitor_photo'] ?? '', // Assuming a default photo or empty string
      hostName: json['host_name'] ?? 'No Host Name',
      hostProfile: json['host_profile'] ?? '', // Assuming a default profile or empty string
      hostEmail: json['host_email'] ?? 'No Email',
      hostPhone: json['host_phone'] ?? 'No Phone',
      hostDepartment: json['host_department'] ?? 'No Department',
      hostAvailability: json['host_availability_status'] ?? 'Unknown',
      checkIn: json['check_in'] != null ? DateTime.parse(json['check_in']) : DateTime.now(),
      isApproved: isApproved,
      rejectionReason: json['host_reject_reason'] ?? '',
      walkinVisitorId: json['id'].toString(),
    );
  }
}

class WalkInApprovePage extends StatefulWidget {
  @override
  _WalkInApprovePageState createState() => _WalkInApprovePageState();
}

class _WalkInApprovePageState extends State<WalkInApprovePage> {
  List<Visitor> walkInVisitors = [];

  @override
  void initState() {
    super.initState();
    fetchWalkInVisitors();
  }

  Future<void> fetchWalkInVisitors() async {
    final walkInUrl = 'https://viman.refex.group/api/walkin-visitors/today';

    try {
      final response = await http.get(Uri.parse(walkInUrl));

      if (response.statusCode == 200) {
        final walkInData = json.decode(response.body);

        // Extract visitors and map to Visitor objects
        List<Visitor> newVisitors = (walkInData['results'] as List)
            .map((visitor) => Visitor.fromJson(visitor, true))
            .toList();

        // Sort visitors in descending order based on checkIn time
        newVisitors.sort((a, b) => b.checkIn.compareTo(a.checkIn));

        // Update state to prepend new visitors to the existing list
        setState(() {
          walkInVisitors = newVisitors + walkInVisitors;
        });
      } else {
        print('Failed to fetch walk-in visitor data');
      }
    } catch (e) {
      print('Error fetching walk-in visitor data: $e');
    }
  }

  Future<void> updateVisitorApproval(String walkinVisitorId) async {
    final String url =
        'https://viman.refex.group/api/update/visitors/approval/$walkinVisitorId';

    try {
      int randomToken = _generateRandomToken();

      final response = await http.put(Uri.parse(url), body: {
        'is_approved': '1',
        'token': randomToken.toString(),
      });

      if (response.statusCode == 200) {
        setState(() {
          walkInVisitors.removeWhere((visitor) => visitor.walkinVisitorId == walkinVisitorId);
        });
      } else {
        print('Failed to update visitor approval');
      }
    } catch (e) {
      print('Error updating visitor approval: $e');
    }
  }

  Future<void> showRejectReasonDialog(String walkinVisitorId) async {
    String rejectionReason = '';

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text('Reject Visitor Request'),
              content: TextField(
                maxLines: 3,
                onChanged: (value) {
                  setState(() {
                    rejectionReason = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Enter reason for rejection (at least 5 words)',
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text('Cancel'),
                ),
                if (rejectionReason.trim().split(' ').length >= 5)
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop(rejectionReason);
                    },
                    child: Text('Next'),
                  ),
              ],
            );
          },
        );
      },
    );

    if (rejectionReason.trim().split(' ').length >= 5) {
      await updateVisitorRejection(walkinVisitorId, rejectionReason);
    }
  }

  Future<void> updateVisitorRejection(String walkinVisitorId, String reason) async {
    final String url =
        'https://viman.refex.group/api/update/visitors/rejection/$walkinVisitorId';

    try {
      final response = await http.put(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'host_reject': 1,
          'host_reject_reason': reason,
        }),
      );

      if (response.statusCode == 200) {
        setState(() {
          walkInVisitors.removeWhere((visitor) => visitor.walkinVisitorId == walkinVisitorId);
        });
      } else {
        print(
            'Failed to update visitor rejection. Status code: ${response.statusCode}');
        print('Response body: ${response.body}');
      }
    } catch (e) {
      print('Error updating visitor rejection: $e');
    }
  }

  int _generateRandomToken() {
    final random = Random();
    return random.nextInt(900000) + 100000; // Generates a 6-digit random number
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal[200], // Customize app bar color
        title: Text('Walk-in Approval'),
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
              title: Text('Dashboard'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => AdminDashboard(userEmail: '',)),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.directions_walk),
              title: Text('WalkIns Status'),
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => WalkInVisitsPage()),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.check),
              title: Text('Walk-in Approval'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => WalkInApprovePage()),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.schedule),
              title: Text('Scheduled Visit Approval'),
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => ScheduledVisitsPage()),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.badge),
              title: Text('ID Card Generation'),
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => IdGenerationPage()),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.accessibility_new),
              title: Text('Accessibilities'),
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => WelcomeAdminHome(userEmail: '',)),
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
              }
          ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: walkInVisitors.isEmpty
                ? Center(
                    child: Text(
                      'No walk-in visitors today.',
                      style: TextStyle(fontSize: 18.0),
                    ),
                  )
                : ListView.builder(
                    itemCount: walkInVisitors.length,
                    itemBuilder: (context, index) {
                      return buildVisitorApprovalCard(walkInVisitors[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget buildVisitorApprovalCard(Visitor visitor) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            leading: CircleAvatar(
              backgroundImage: visitor.visitorPhoto.isNotEmpty
                  ? MemoryImage(base64Decode(visitor.visitorPhoto))
                  : AssetImage('assets/default_photo.png') as ImageProvider,
            ),
            title: Text(
              visitor.visitorName,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              'Came Here To Meet',
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
          ),
          ListTile(
            leading: CircleAvatar(
              backgroundImage: visitor.hostProfile.isNotEmpty
                  ? MemoryImage(base64Decode(visitor.hostProfile))
                  : AssetImage('assets/default_profile.png') as ImageProvider,
            ),
            title: Text(
              visitor.hostName,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            trailing: IconButton(
              icon: Icon(Icons.message),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) {
                    return AlertDialog(
                      title: Text('Host Information'),
                      content: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Name: ${visitor.hostName}'),
                          Text('Email: ${visitor.hostEmail}'),
                          Text('Phone: ${visitor.hostPhone}'),
                          Text('Department: ${visitor.hostDepartment}'),
                          Text('Availability Status: ${visitor.hostAvailability}'),
                        ],
                      ),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                          child: Text('Close'),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
          ListTile(
            title: Text('Check-in: ${_formatDateTime(visitor.checkIn)}'),
          ),
          ButtonBar(
            children: [
              ElevatedButton(
                onPressed: () {
                  updateVisitorApproval(visitor.walkinVisitorId);
                },
                style: ButtonStyle(
                  backgroundColor:
                      MaterialStateProperty.all<Color>(Colors.green),
                ),
                child: Text('Approve'),
              ),
              ElevatedButton(
                onPressed: () {
                  showRejectReasonDialog(visitor.walkinVisitorId);
                },
                style: ButtonStyle(
                  backgroundColor: MaterialStateProperty.all<Color>(Colors.red),
                ),
                child: Text('Reject'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${DateFormat('dd-MM-yyyy hh:mm a').format(dateTime)}';
  }
}
