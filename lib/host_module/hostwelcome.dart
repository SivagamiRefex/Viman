import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'create_appointment_page.dart';
import 'scheduled_appointments_page.dart';
import 'visitor_log_page.dart';

class DashboardPage extends StatefulWidget {
  final String userEmail;

  DashboardPage({required this.userEmail});

  @override
  _DashboardPageState createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  String? _selectedStatus;
  String? _hostId;
  String? _hostName;
  Image? _hostProfileImage;

  int _walkInsToday = 0;
  int _scheduledVisitorsToday = 0;
  int _totalVisitors = 0;

  @override
  void initState() {
    super.initState();
    _fetchHostProfile(widget.userEmail);
  }

  Future<void> _fetchHostProfile(String email) async {
    try {
      final response =
          await http.get(Uri.parse('http://192.168.1.100:3001/api/host_name/$email'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == true) {
          final hostData = data['results']['host'];
          setState(() {
            _hostId = hostData['host_id'].toString();
            _hostName = hostData['name'].toString();
            String hostProfile = hostData['host_profile'].toString();
            if (hostProfile.isNotEmpty) {
              _decodePhoto(hostProfile).then((image) {
                setState(() {
                  _hostProfileImage = image;
                });
              });
            } else {
              // Handle case where host profile image is empty or null
            }
            // Once _hostId is set, fetch visitor counts
            _fetchVisitorCounts();
          });
        } else {
          print('API returned status false');
        }
      } else {
        print('Failed to load profile: ${response.statusCode}');
      }
    } catch (error) {
      print('Error fetching profile: $error');
    }
  }

  Future<Image?> _decodePhoto(String base64Photo) async {
    try {
      if (base64Photo.startsWith('data:image')) {
        base64Photo = base64Photo.split(',')[1];
      }

      base64Photo = base64Photo.replaceAll(RegExp(r'[^A-Za-z0-9+/=]'), '');
      base64Photo = _addPadding(base64Photo);
      Uint8List bytes = base64Decode(base64Photo);
      return Image.memory(bytes);
    } catch (error) {
      print('Error decoding base64 string: $error');
      return null;
    }
  }

  String _addPadding(String base64String) {
    int missingPadding = (4 - base64String.length % 4) % 4;
    return base64String.padRight(base64String.length + missingPadding, '=');
  }

  Future<void> _fetchVisitorCounts() async {
    try {
      // Ensure _hostId is not null or empty
      if (_hostId == null || _hostId!.isEmpty) {
        print('Host ID is not set correctly.');
        return;
      }

      // Fetch Walk-ins Today
      final walkInsUrl = 'http://192.168.1.100:3001/api/visitorscount/$_hostId';
      print('Walk-ins API URL: $walkInsUrl');
      final walkInsResponse = await http.get(Uri.parse(walkInsUrl));

      if (walkInsResponse.statusCode == 200) {
        final data = json.decode(walkInsResponse.body);
        print('Walk-ins API Response: $data');
        if (data['status'] == true) {
          setState(() {
            _walkInsToday = data['results']['totalVisitors'];
          });
        } else {
          print('API returned status false');
        }
      } else {
        print('Failed to fetch walk-ins today: ${walkInsResponse.statusCode}');
      }

      // Fetch Scheduled Visitors Today
      final scheduledVisitorsUrl =
          'http://192.168.1.100:3001/api/scheduled-visitors/today/$_hostId';
      print('Scheduled Visitors API URL: $scheduledVisitorsUrl');
      final scheduledVisitorsResponse =
          await http.get(Uri.parse(scheduledVisitorsUrl));

      if (scheduledVisitorsResponse.statusCode == 200) {
        final data = json.decode(scheduledVisitorsResponse.body);
        print('Scheduled Visitors API Response: $data');
        if (data['status'] == true) {
          setState(() {
            _scheduledVisitorsToday =
                data['results']['totalScheduledVisitors'];
          });
        } else {
          print('API returned status false');
        }
      } else {
        print(
            'Failed to fetch scheduled visitors today: ${scheduledVisitorsResponse.statusCode}');
      }

      // Fetch Overall Total Visitors
      final overallVisitorsUrl =
          'http://192.168.1.100:3001/api/visitors/overall/$_hostId';
      final overallScheduledVisitorsUrl =
          'http://192.168.1.100:3001/api/scheduled-visitors/overall/$_hostId';
      print('Overall Visitors API URL: $overallVisitorsUrl');
      print('Overall Scheduled Visitors API URL: $overallScheduledVisitorsUrl');
      final overallVisitorsResponse =
          await http.get(Uri.parse(overallVisitorsUrl));
      final overallScheduledVisitorsResponse =
          await http.get(Uri.parse(overallScheduledVisitorsUrl));

      if (overallVisitorsResponse.statusCode == 200 &&
          overallScheduledVisitorsResponse.statusCode == 200) {
        final data1 = json.decode(overallVisitorsResponse.body);
        final data2 = json.decode(overallScheduledVisitorsResponse.body);
        print('Overall Visitors API Response: $data1');
        print('Overall Scheduled Visitors API Response: $data2');
        if (data1['status'] == true && data2['status'] == true) {
          setState(() {
            _totalVisitors = data1['results']['totalVisitors'] +
                data2['results']['totalScheduledVisitors'];
          });
        } else {
          print('API returned status false');
        }
      } else {
        print(
            'Failed to fetch total visitors: ${overallVisitorsResponse.statusCode}');
        print(
            'Failed to fetch scheduled visitors: ${overallScheduledVisitorsResponse.statusCode}');
      }
    } catch (error) {
      print('Error fetching visitor counts: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.indigo[300],
        leading: Builder(
          builder: (context) => IconButton(
            icon: Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: Image.asset(
          'assets/LOGO_Refex.png', // Replace with your logo asset
          height: 40,
        ),
        actions: [
          Row(
            children: [
              if (_hostProfileImage != null)
                CircleAvatar(
                  radius: 20,
                  backgroundImage: _hostProfileImage!.image,
                ),
              SizedBox(width: 10),
              Text(
                'Hi, ${_hostName ?? 'Hostname'}',
                style: TextStyle(fontSize: 18),
              ),
              SizedBox(width: 10),
            ],
          ),
        ],
        foregroundColor: Colors.white,
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            UserAccountsDrawerHeader(
              accountName: Text(_hostName ?? 'Hostname'),
              accountEmail: Text(widget.userEmail),
              currentAccountPicture: CircleAvatar(
                backgroundImage:
                    _hostProfileImage?.image ?? AssetImage('assets/default_profile.png'),
              ),
              decoration: BoxDecoration(
                color: Colors.blue,
              ),
            ),
            ListTile(
              leading: Icon(Icons.dashboard),
              title: Text('Dashboard'),
              onTap: () {
                Navigator.pushReplacementNamed(context, '/dashboard');
              },
            ),
            ListTile(
              leading: Icon(Icons.request_page),
              title: Text('Visitor Requests'),
              onTap: () {
                Navigator.pushReplacementNamed(context, '/visitor_requests');
              },
            ),
            ListTile(
              leading: Icon(Icons.history),
              title: Text('Visit Log'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => VisitorLogPage(),
                  ),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.event),
              title: Text('Scheduled Appointments'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ScheduledAppointmentsPage(
                      scheduledAppointments: [],
                      hostId: _hostId,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Dashboard',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                DropdownButton<String>(
                  hint: Text('Set your status'),
                  value: _selectedStatus,
                  items: <String>['Available', 'In a Meeting', 'On Leave']
                      .map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Row(
                        children: <Widget>[
                          _getStatusIcon(value), // Status icon
                          SizedBox(width: 10),
                          Text(value),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      _selectedStatus = newValue;
                    });
                    if (_selectedStatus != null) {
                      _updateAvailabilityStatus(_selectedStatus!);
                    }
                  },
                ),
              ],
            ),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStatisticCard('Total Visitors', _totalVisitors, Colors.lightBlue),
                _buildStatisticCard(
                    'Today\'s Visitors',
                    _walkInsToday + _scheduledVisitorsToday,
                    Colors.orange),
                _buildStatisticCard(
                    'Walk-ins Today', _walkInsToday, Colors.purple),
                _buildStatisticCard('Scheduled Visitors', _scheduledVisitorsToday,
                    Colors.green),
              ],
            ),
            SizedBox(height: 20),
            Text(
              'Upcoming Events',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                child: Table(
                  columnWidths: {
                    0: FlexColumnWidth(2),
                    1: FlexColumnWidth(2),
                    2: FlexColumnWidth(2),
                    3: FlexColumnWidth(2),
                    4: FlexColumnWidth(1),
                  },
                  border: TableBorder(
                    horizontalInside:
                        BorderSide(width: 1, color: Colors.grey),
                  ),
                  children: [
                    TableRow(
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                      ),
                      children: [
                        TableCell(
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text('Name',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold)),
                          ),
                        ),
                        TableCell(
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text('Email',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold)),
                          ),
                        ),
                        TableCell(
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text('Phone',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold)),
                          ),
                        ),
                        TableCell(
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text('Purpose',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold)),
                          ),
                        ),
                        TableCell(
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text('Status',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                    ),
                    // Example row, replace with your own data
                    TableRow(
                      children: [
                        TableCell(
                          child: Padding(
                            padding:
                                const EdgeInsets.symmetric(vertical: 8.0),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 15,
                                  backgroundImage: AssetImage(
                                      'assets/default_profile.png'),
                                ),
                                SizedBox(width: 8),
                                Text('John Doe'),
                              ],
                            ),
                          ),
                        ),
                        TableCell(
                          child: Padding(
                            padding:
                                const EdgeInsets.symmetric(vertical: 8.0),
                            child: Text('john.doe@example.com'),
                          ),
                        ),
                        TableCell(
                          child: Padding(
                            padding:
                                const EdgeInsets.symmetric(vertical: 8.0),
                            child: Text('+1234567890'),
                          ),
                        ),
                        TableCell(
                          child: Padding(
                            padding:
                                const EdgeInsets.symmetric(vertical: 8.0),
                            child: Text('Meeting'),
                          ),
                        ),
                        TableCell(
                          child: Padding(
                            padding:
                                const EdgeInsets.symmetric(vertical: 8.0),
                            child: Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.center,
                              children: [
                                Icon(Icons.check_circle,
                                    color: Colors.green),
                                SizedBox(width: 5),
                                Text('Checked In'),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 16),
            Center(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          CreateAppointmentPage(hostId: _hostId),
                    ),
                  );
                },
                child: Text('Create Appointment'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _updateAvailabilityStatus(String status) async {
    try {
      final url = Uri.parse('http://192.168.1.100:3001/api/hosts/$_hostId');
      print('API URL: $url'); // Print the API URL with host ID
      final response = await http.put(
        url,
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, String>{
          'availability_status': status,
        }),
      );

      if (response.statusCode == 200) {
        print('Status updated successfully');
      } else {
        print('Failed to update status: ${response.statusCode}');
      }
    } catch (error) {
      print('Error updating status: $error');
    }
  }

  Widget _buildStatisticCard(
      String title, int count, Color color) {
    return Expanded(
      child: Card(
        elevation: 2,
        color: color,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
              SizedBox(height: 8),
              Text(
                '$count',
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Icon _getStatusIcon(String status) {
    switch (status) {
      case 'Checked In':
        return Icon(Icons.check_circle,
            color: Colors.green);
      case 'Scheduled':
        return Icon(Icons.schedule,
            color: Colors.orange);
      case 'Available':
        return Icon(Icons.check_circle,
            color: Colors.green);
      case 'In a Meeting':
        return Icon(Icons.meeting_room,
            color: Colors.blue);
      case 'On Leave':
        return Icon(Icons.beach_access,
            color: Colors.red);
      default:
        return Icon(Icons.error,
            color: Colors.grey);
    }
  }
}
