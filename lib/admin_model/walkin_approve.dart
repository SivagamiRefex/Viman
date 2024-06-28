import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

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
  final String walkinVisitorId; // New field to store Walkin ID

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
      visitorName: json['visitor_name'],
      visitorPhoto: json['visitor_photo'],
      hostName: json['host_name'],
      hostProfile: json['host_profile'],
      hostEmail: json['host_email'],
      hostPhone: json['host_phone'],
      hostDepartment: json['host_department'],
      hostAvailability: json['host_availability_status'],
      checkIn: DateTime.parse(json['check_in']),
      isApproved: isApproved,
      rejectionReason: json['host_reject_reason'] ?? '',
      walkinVisitorId: json['id'].toString(), // Fetch and store the 'id' as Walkin ID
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
    final walkInUrl = 'http://192.168.1.100:3001/api/walkin-visitors/today';

    try {
      final response = await http.get(Uri.parse(walkInUrl));

      if (response.statusCode == 200) {
        final walkInData = json.decode(response.body);

        setState(() {
          walkInVisitors = (walkInData['results'] as List)
              .map((visitor) => Visitor.fromJson(visitor, true))
              .toList();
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
        'http://192.168.1.100:3001/api/update/visitors/$walkinVisitorId';

    try {
      // Generate a random alphanumeric token
      String randomToken = _generateRandomToken();

      final response = await http.put(Uri.parse(url), body: {
        'is_approved': '1',
        'token': randomToken,
      });

      if (response.statusCode == 200) {
        // Update local state after successful approval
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
    final String url = 'http://192.168.1.100:3001/api/update/visitors/$walkinVisitorId';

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
        // Remove the rejected request from local state
        setState(() {
          walkInVisitors.removeWhere((visitor) => visitor.walkinVisitorId == walkinVisitorId);
        });
      } else {
        print('Failed to update visitor rejection. Status code: ${response.statusCode}');
        print('Response body: ${response.body}');
      }
    } catch (e) {
      print('Error updating visitor rejection: $e');
    }
  }

  String _generateRandomToken() {
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final random = Random();
    return List.generate(6, (index) => chars[random.nextInt(chars.length)]).join();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Walk-in Visits'),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: Colors.teal[200],
              ),
              child: Text(
                'Menu',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                ),
              ),
            ),
            ListTile(
              title: Text('Scheduled Visits'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/scheduled_visits');
              },
            ),
            ListTile(
              title: Text('Today\'s Visitors'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/todays_visitors');
              },
            ),
            ListTile(
              title: Text('Generate ID Card'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/id_generation');
              },
            ),
            ListTile(
              title: Text('Admin Dashboard'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/admin_dashboard');
              },
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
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
              backgroundImage: MemoryImage(base64Decode(visitor.visitorPhoto)),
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
              backgroundImage: MemoryImage(base64Decode(visitor.hostProfile)),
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
            title: Text('Check-in: ${DateFormat('dd-MM-yyyy HH:mm').format(visitor.checkIn)}'),
          ),
          ButtonBar(
            children: [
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
}


