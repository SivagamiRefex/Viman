import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'id_generation_page.dart';
import 'walk_in_status.dart';
import 'scheduled_visits.dart';
import 'walkin_approve.dart';
import 'admin_dashboard.dart';
import 'adminwelcome.dart';
class Visitor {
  final String visitorName;
  final String visitorPhoto;
  final String hostName;
  final String hostProfile;
  final DateTime checkIn;
  final bool isApproved;
  final String rejectionReason;

  Visitor({
    required this.visitorName,
    required this.visitorPhoto,
    required this.hostName,
    required this.hostProfile,
    required this.checkIn,
    required this.isApproved,
    this.rejectionReason = '',
  });

  factory Visitor.fromJson(Map<String, dynamic> json, bool isApproved) {
    return Visitor(
      visitorName: json['visitor_name'],
      visitorPhoto: json['visitor_photo'],
      hostName: json['host_name'],
      hostProfile: json['host_profile'],
      checkIn: DateTime.parse(json['check_in']),
      isApproved: isApproved,
      rejectionReason: json['host_reject_reason'] ?? '',
    );
  }
}

class WalkInVisitsPage extends StatefulWidget {
  @override
  _WalkInVisitsPageState createState() => _WalkInVisitsPageState();
}

class _WalkInVisitsPageState extends State<WalkInVisitsPage> {
List<Visitor> approvedVisitors = [];
  List<Visitor> rejectedVisitors = [];

  @override
  void initState() {
    super.initState();
    fetchVisitors();
  }

  Future<void> fetchVisitors() async {
    final approvedUrl = 'http://192.168.1.100:3001/api/approved/visitors/';
    final rejectedUrl = 'http://192.168.1.100:3001/api/rejected/visitors/';

    try {
      final approvedResponse = await http.get(Uri.parse(approvedUrl));
      final rejectedResponse = await http.get(Uri.parse(rejectedUrl));

      if (approvedResponse.statusCode == 200 && rejectedResponse.statusCode == 200) {
        final approvedData = json.decode(approvedResponse.body);
        final rejectedData = json.decode(rejectedResponse.body);

        List<Visitor> newApprovedVisitors = (approvedData['results'] as List)
            .map((visitor) => Visitor.fromJson(visitor, true))
            .toList();

        List<Visitor> newRejectedVisitors = (rejectedData['results'] as List)
            .map((visitor) => Visitor.fromJson(visitor, false))
            .toList();

        // Sort lists in descending order based on check-in time or any other criteria
        newApprovedVisitors.sort((a, b) => b.checkIn.compareTo(a.checkIn));
        newRejectedVisitors.sort((a, b) => b.checkIn.compareTo(a.checkIn));

        setState(() {
          approvedVisitors = newApprovedVisitors;
          rejectedVisitors = newRejectedVisitors;
        });
      } else {
        print('Failed to fetch visitor data');
      }
    } catch (e) {
      print('Error fetching visitor data: $e');
    }
  }

  Future<Image?> decodePhoto(String base64Photo) async {
    try {
      if (base64Photo.startsWith('data:image')) {
        base64Photo = base64Photo.split(',')[1];
      }

      base64Photo = base64Photo.replaceAll(RegExp(r'[^A-Za-z0-9+/=]'), '');
      base64Photo = addPadding(base64Photo);
      Uint8List bytes = base64Decode(base64Photo);
      return Image.memory(bytes);
    } catch (error) {
      print('Error decoding base64 string: $error');
      return null;
    }
  }

  String addPadding(String base64String) {
    int missingPadding = (4 - base64String.length % 4) % 4;
    return base64String.padRight(base64String.length + missingPadding, '=');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal[200],
        title: Text('Walk-in Visits'),
        leading: Builder(
          builder: (context) => IconButton(
            icon: Icon(Icons.menu),
            onPressed: () {
              Scaffold.of(context).openDrawer();
            },
          ),
        ),
      ),    drawer: Drawer(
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
                  MaterialPageRoute(builder: (context) => WelcomeAdminHome()), // Redirect to adminwelcome.dart
                );
              },
            ),
          ],
        ),
      ),
body: Container(
        padding: EdgeInsets.all(10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Approval Status',
              style: TextStyle(fontSize: 24.0, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10.0),
            Expanded(
              child: ListView.builder(
                itemCount: approvedVisitors.length + rejectedVisitors.length,
                itemBuilder: (context, index) {
                  if (index < approvedVisitors.length) {
                    return buildApprovedVisitorCard(approvedVisitors[index]);
                  } else {
                    return buildRejectedVisitorCard(rejectedVisitors[index - approvedVisitors.length]);
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildApprovedVisitorCard(Visitor visitor) {
    return FutureBuilder<Image?>(
      future: decodePhoto(visitor.visitorPhoto),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        } else if (snapshot.data != null) {
          return Card(
            color: Colors.green,
            child: ListTile(
              leading: snapshot.data!,
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    visitor.visitorName,
                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  Text(
                    'was approved by ${visitor.hostName}',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
              subtitle: Text(
                'Check-in: ${formatDateTime(visitor.checkIn)}',
                style: TextStyle(color: Colors.white),
              ),
            ),
          );
        } else {
          return Center(child: Text('Failed to load image'));
        }
      },
    );
  }

  Widget buildRejectedVisitorCard(Visitor visitor) {
    return FutureBuilder<Image?>(
      future: decodePhoto(visitor.visitorPhoto),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        } else if (snapshot.data != null) {
          return Card(
            color: Colors.red,
            child: ListTile(
              leading: snapshot.data!,
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    visitor.visitorName,
                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  Text(
                    'was rejected by ${visitor.hostName}',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
              trailing: IconButton(
                icon: Icon(Icons.info_outline, color: Colors.yellow),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) {
                      return AlertDialog(
                        title: Text('Rejection Reason'),
                        content: Text(visitor.rejectionReason),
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
              subtitle: Text(
                'Check-in: ${formatDateTime(visitor.checkIn)}',
                style: TextStyle(color: Colors.white),
              ),
            ),
          );
        } else {
          return Center(child: Text('Failed to load image'));
        }
      },
    );
  }

  String formatDateTime(DateTime dateTime) {
    return '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')} '
        '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')} ${dateTime.hour < 12 ? 'AM' : 'PM'}';
  }
}
