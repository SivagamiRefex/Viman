import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:fl_chart/fl_chart.dart';
import 'package:path/path.dart';


import 'create_appointment_page.dart';
import 'scheduled_appointments_page.dart';
import 'visitor_pending.dart';
import 'visitor_requests_page.dart';
import 'visitor_log_page.dart';
import 'package:visitor_management_app/login_screen.dart';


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


  Map<String, int> _purposeOfVisits = {
    'Meeting': 0,
    'Interview': 0,
    'Discussion': 0,
    'Vendor': 0,
  };


  Map<String, int> _scheduledPurposeOfVisits = {
    'Meeting': 0,
    'Interview': 0,
    'Discussion': 0,
    'Vendor': 0,
  };


  @override
  void initState() {
    super.initState();
    _fetchHostProfile(widget.userEmail);
  }


  Future<void> _fetchHostProfile(String email) async {
    try {
      final response = await http.get(Uri.parse('http://192.168.1.100:3001/api/host_name/$email'));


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
            }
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


  Future<void> _fetchVisitorCounts() async {
    try {
      if (_hostId == null || _hostId!.isEmpty) {
        print('Host ID is not set correctly.');
        return;
      }


      final walkInsUrl = 'http://192.168.1.100:3001/api/visitorscount/$_hostId';
      final walkInsResponse = await http.get(Uri.parse(walkInsUrl));


      if (walkInsResponse.statusCode == 200) {
        final data = json.decode(walkInsResponse.body);
        if (data['status'] == true) {
          setState(() {
            _walkInsToday = data['results']['totalVisitors'] ?? 0;
          });
        } else {
          print('API returned status false');
        }
      } else {
        print('Failed to fetch walk-ins today: ${walkInsResponse.statusCode}');
      }


      final scheduledVisitorsUrl = 'http://192.168.1.100:3001/api/scheduled-visitors/today/$_hostId';
      final scheduledVisitorsResponse = await http.get(Uri.parse(scheduledVisitorsUrl));


      if (scheduledVisitorsResponse.statusCode == 200) {
        final data = json.decode(scheduledVisitorsResponse.body);
        if (data['status'] == true) {
          setState(() {
            _scheduledVisitorsToday = data['results']['totalScheduledVisitors'] ?? 0;
          });
        } else {
          print('API returned status false');
        }
      } else {
        print('Failed to fetch scheduled visitors today: ${scheduledVisitorsResponse.statusCode}');
      }


      final overallVisitorsUrl = 'http://192.168.1.100:3001/api/visitors/overall/$_hostId';
      final overallScheduledVisitorsUrl = 'http://192.168.1.100:3001/api/scheduled-visitors/overall/$_hostId';
      final overallVisitorsResponse = await http.get(Uri.parse(overallVisitorsUrl));
      final overallScheduledVisitorsResponse = await http.get(Uri.parse(overallScheduledVisitorsUrl));


      if (overallVisitorsResponse.statusCode == 200 && overallScheduledVisitorsResponse.statusCode == 200) {
        final data1 = json.decode(overallVisitorsResponse.body);
        final data2 = json.decode(overallScheduledVisitorsResponse.body);
        if (data1['status'] == true && data2['status'] == true) {
          setState(() {
            _totalVisitors = (data1['results']['totalVisitors'] ?? 0) + (data2['results']['totalScheduledVisitors'] ?? 0);
          });
        } else {
          print('API returned status false');
        }
      } else {
        print('Failed to fetch total visitors: ${overallVisitorsResponse.statusCode}');
        print('Failed to fetch scheduled visitors: ${overallScheduledVisitorsResponse.statusCode}');
      }


      final purposeOfVisitsUrl = 'http://192.168.1.100:3001/api/visitors/purpose_count/$_hostId';
      final purposeOfVisitsResponse = await http.get(Uri.parse(purposeOfVisitsUrl));


      if (purposeOfVisitsResponse.statusCode == 200) {
        final data = json.decode(purposeOfVisitsResponse.body);
        if (data['status'] == true) {
          _purposeOfVisits.forEach((key, value) {
            _purposeOfVisits[key] = 0;
          });


          List<dynamic> results = data['results'];
          results.forEach((entry) {
            String purpose = entry['purpose_of_visit'];
            int count = entry['count'] ?? 0;
            if (_purposeOfVisits.containsKey(purpose)) {
              _purposeOfVisits[purpose] = count;
            }
          });


          setState(() {});
        } else {
          print('API returned status false');
        }
      } else {
        print('Failed to fetch purpose of visits: ${purposeOfVisitsResponse.statusCode}');
      }


      final scheduledPurposeOfVisitsUrl = 'http://192.168.1.100:3001/api/scheduled_visitors/purpose_count/$_hostId';
      final scheduledPurposeOfVisitsResponse = await http.get(Uri.parse(scheduledPurposeOfVisitsUrl));
      print(scheduledPurposeOfVisitsUrl); // Print the URL for debugging


      if (scheduledPurposeOfVisitsResponse.statusCode == 200) {
        final data = json.decode(scheduledPurposeOfVisitsResponse.body);
        if (data['status'] == true) {
          _scheduledPurposeOfVisits.forEach((key, value) {
            _scheduledPurposeOfVisits[key] = 0;
          });


          List<dynamic> results = data['results'];
          results.forEach((entry) {
            String purpose = entry['purpose_of_visit'];
            int count = entry['count'] ?? 0;
            if (_scheduledPurposeOfVisits.containsKey(purpose)) {
              _scheduledPurposeOfVisits[purpose] = count;
            }
          });


          setState(() {});
        } else {
          print('API returned status false');
        }
      } else {
        print('Failed to fetch scheduled purpose of visits: ${scheduledPurposeOfVisitsResponse.statusCode}');
      }
    } catch (error) {
      print('Error fetching data: $error');
    }
  }

@override
Widget build(BuildContext context) {
  // Determine if the screen size is mobile
  bool isMobile = MediaQuery.of(context).size.width < 600;
  final double deviceWidth = MediaQuery.of(context).size.width;

  return Scaffold(
    appBar: AppBar(
      backgroundColor: Colors.indigo[300],
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (_hostProfileImage != null)
            CircleAvatar(
              radius: 20,
              backgroundImage: _hostProfileImage!.image,
            ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Hi, ${_hostName ?? 'Hostname'}',
              style: TextStyle(fontSize: 18),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          DropdownButton<String>(
            hint: Text('Set your status'),
            value: _selectedStatus,
            items: <String>['Available', 'In a Meeting', 'On Leave'].map((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Row(
                  children: <Widget>[
                    _getStatusIcon(value),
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
      foregroundColor: Colors.white,
      actions: [
        IconButton(
          icon: Icon(Icons.notifications),
          onPressed: () {},
        ),
        IconButton(
          icon: Icon(Icons.logout),
          onPressed: () {
            _showLogoutConfirmationDialog(context);
          },
        ),
      ],
    ),
    drawer: Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          DrawerHeader(
            decoration: BoxDecoration(
              color: Colors.indigo[300],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_hostProfileImage != null)
                  CircleAvatar(
                    radius: 30,
                    backgroundImage: _hostProfileImage!.image,
                  ),
                SizedBox(height: 10),
                Text(
                  'Hi, ${_hostName ?? 'Hostname'}',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  '${widget.userEmail}',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: Icon(Icons.request_page),
            title: Text('Visitor Requests'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => VisitorRequestsPage(
                    hostId: _hostId ?? '',
                    VisitorRequestsPage: [],
                  ),
                ),
              );
            },
          ),
          ListTile(
            leading: Icon(Icons.history),
            title: Text('Visit Log'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => VisitorLogPage(
                    hostId: _hostId ?? '',
                    VisitorLogPage: [],
                  ),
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
          ListTile(
            leading: Icon(Icons.event),
            title: Text('Visitors Pending'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => VisitorPendingPage(
                    hostId: _hostId ?? '',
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
  child: SingleChildScrollView(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isMobile) ...[
          Container(
            width: deviceWidth - 32, // Subtract padding
            child: _buildStatisticCard('Total Visitors', _totalVisitors, Colors.lightBlue),
          ),
          SizedBox(height: 16),
          Container(
            width: deviceWidth - 32, // Subtract padding
            child: _buildStatisticCard('Today\'s Visitors', _walkInsToday + _scheduledVisitorsToday, Colors.orange),
          ),
          SizedBox(height: 16),
          Container(
            width: deviceWidth - 32, // Subtract padding
            child: _buildStatisticCard('Walk-ins Today', _walkInsToday, Colors.purple),
          ),
          SizedBox(height: 16),
          Container(
            width: deviceWidth - 32, // Subtract padding
            child: _buildStatisticCard('Scheduled Visitors', _scheduledVisitorsToday, Colors.green),
          ),
        ] else ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: _buildStatisticCard('Total Visitors', _totalVisitors, Colors.lightBlue),
              ),
              SizedBox(width: 16),
              Expanded(
                child: _buildStatisticCard('Today\'s Visitors', _walkInsToday + _scheduledVisitorsToday, Colors.orange),
              ),
              SizedBox(width: 16),
              Expanded(
                child: _buildStatisticCard('Walk-ins Today', _walkInsToday, Colors.purple),
              ),
              SizedBox(width: 16),
              Expanded(
                child: _buildStatisticCard('Scheduled Visitors', _scheduledVisitorsToday, Colors.green),
              ),
            ],
          ),
        ],
        SizedBox(height: 16),
        if (isMobile) ...[
          Container(
            constraints: BoxConstraints(maxWidth: deviceWidth - 32, maxHeight: 330),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(10),
            ),
            padding: EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Expanded(
                  child: SizedBox(
                    width: double.infinity, // Ensures it takes full width
                    child: _purposeOfVisits.isNotEmpty
                        ? PieChart(
                            PieChartData(
                              sections: _purposeOfVisits.keys.map((purpose) {
                                return PieChartSectionData(
                                  value: _purposeOfVisits[purpose]!.toDouble(),
                                  title: '${_purposeOfVisits[purpose]} - $purpose',
                                  radius: 120,
                                  color: _getPieChartColor(purpose),
                                  titleStyle: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                  showTitle: true,
                                );
                              }).toList(),
                              sectionsSpace: 4,
                              centerSpaceRadius: 2,
                              borderData: FlBorderData(
                                show: false,
                              ),
                            ),
                          )
                        : Center(child: Text('No data to display')), // Display message if no data
                  ),
                ),
                SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.only(left: 8.0),
                  child: Text(
                    'Walk-in Visitors Purpose of Visits:',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(height: 4),
                Wrap(
                  alignment: WrapAlignment.center,
                  children: _purposeOfVisits.keys.map((purpose) {
                    return Container(
                      padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      margin: EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: _getPieChartColor(purpose),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '$purpose: ${_purposeOfVisits[purpose]}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          SizedBox(height: 16),
          Container(
            constraints: BoxConstraints(maxWidth: deviceWidth - 32, maxHeight: 330),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(4),
            ),
            padding: EdgeInsets.all(4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Expanded(
                  child: SizedBox(
                    width: double.infinity, // Ensures it takes full width
                    child: _scheduledPurposeOfVisits.isNotEmpty
                        ? PieChart(
                            PieChartData(
                              sections: _scheduledPurposeOfVisits.keys.map((purpose) {
                                return PieChartSectionData(
                                  value: _scheduledPurposeOfVisits[purpose]!.toDouble(),
                                  title: '${_scheduledPurposeOfVisits[purpose]} - $purpose',
                                  radius: 120,
                                  color: _getPieChartColor(purpose),
                                  titleStyle: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                  showTitle: true,
                                );
                              }).toList(),
                              sectionsSpace: 4,
                              centerSpaceRadius: 2,
                              borderData: FlBorderData(
                                show: false,
                              ),
                            ),
                          )
                        : Center(child: Text('No data to display')), // Display message if no data
                  ),
                ),
                SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.only(left: 8.0),
                  child: Text(
                    'Scheduled Visitors Purpose of Visits:',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(height: 4),
                Wrap(
                  alignment: WrapAlignment.center,
                  children: _scheduledPurposeOfVisits.keys.map((purpose) {
                    return Container(
                      padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      margin: EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: _getPieChartColor(purpose),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '$purpose: ${_scheduledPurposeOfVisits[purpose]}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ] else ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Container(
                  constraints: BoxConstraints(maxWidth: deviceWidth / 2 - 32, maxHeight: 330),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Expanded(
                        child: SizedBox(
                          width: double.infinity, // Ensures it takes full width
                          child: _purposeOfVisits.isNotEmpty
                              ? PieChart(
                                  PieChartData(
                                    sections: _purposeOfVisits.keys.map((purpose) {
                                      return PieChartSectionData(
                                        value: _purposeOfVisits[purpose]!.toDouble(),
                                        title: '${_purposeOfVisits[purpose]} - $purpose',
                                        radius: 120,
                                        color: _getPieChartColor(purpose),
                                        titleStyle: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                        showTitle: true,
                                      );
                                    }).toList(),
                                    sectionsSpace: 4,
                                    centerSpaceRadius: 2,
                                    borderData: FlBorderData(
                                      show: false,
                                    ),
                                  ),
                                )
                              : Center(child: Text('No data to display')), // Display message if no data
                        ),
                      ),
                      SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.only(left: 8.0),
                        child: Text(
                          'Walk-in Visitors Purpose of Visits:',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      SizedBox(height: 4),
                      Wrap(
                        alignment: WrapAlignment.center,
                        children: _purposeOfVisits.keys.map((purpose) {
                          return Container(
                            padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                            margin: EdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(
                              color: _getPieChartColor(purpose),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '$purpose: ${_purposeOfVisits[purpose]}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Container(
                  constraints: BoxConstraints(maxWidth: deviceWidth / 2 - 32, maxHeight: 330),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  padding: EdgeInsets.all(4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Expanded(
                        child: SizedBox(
                          width: double.infinity, // Ensures it takes full width
                          child: _scheduledPurposeOfVisits.isNotEmpty
                              ? PieChart(
                                  PieChartData(
                                    sections: _scheduledPurposeOfVisits.keys.map((purpose) {
                                      return PieChartSectionData(
                                        value: _scheduledPurposeOfVisits[purpose]!.toDouble(),
                                        title: '${_scheduledPurposeOfVisits[purpose]} - $purpose',
                                        radius: 120,
                                        color: _getPieChartColor(purpose),
                                        titleStyle: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                        showTitle: true,
                                      );
                                    }).toList(),
                                    sectionsSpace: 4,
                                    centerSpaceRadius: 2,
                                    borderData: FlBorderData(
                                      show: false,
                                    ),
                                  ),
                                )
                              : Center(child: Text('No data to display')), // Display message if no data
                        ),
                      ),
                      SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.only(left: 8.0),
                        child: Text(
                          'Scheduled Visitors Purpose of Visits:',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      SizedBox(height: 4),
                      Wrap(
                        alignment: WrapAlignment.center,
                        children: _scheduledPurposeOfVisits.keys.map((purpose) {
                          return Container(
                            padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                            margin: EdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(
                              color: _getPieChartColor(purpose),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '$purpose: ${_scheduledPurposeOfVisits[purpose]}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
        SizedBox(height: 22),
                Center(
  child: ElevatedButton.icon(
    onPressed: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CreateAppointmentPage(hostId: _hostId),
        ),
      );
    },
    icon: Icon(Icons.add, color: Colors.white), // Add an icon
    label: Text(
      'Create Appointment',
      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    ),
    style: ElevatedButton.styleFrom(
      foregroundColor: Colors.white, backgroundColor: Colors.indigo, // Text and icon color
      shadowColor: Colors.indigoAccent, // Shadow color
      elevation: 5, // Elevation
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12), // Padding
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(30), // Rounded corners
      ),
    ),
  ),
),
      ],
    ),
  ),
),
);
}

  Color _getPieChartColor(String purpose) {
    switch (purpose) {
      case 'Meeting':
        return Colors.blue;
      case 'Interview':
        return Colors.green;
      case 'Discussion':
        return Colors.orange;
      case 'Vendor':
        return Colors.purple;
      default:
        return Colors.grey;
    }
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


  Widget _buildStatisticCard(String title, int count, Color color) {
    return Expanded(
      child: Card(
        elevation: 2,
        color: color,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 8),
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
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
        return Icon(Icons.check_circle, color: Colors.green);
      case 'Scheduled':
        return Icon(Icons.schedule, color: Colors.orange);
      case 'Available':
        return Icon(Icons.check_circle, color: Colors.green);
      case 'In a Meeting':
        return Icon(Icons.meeting_room, color: Colors.blue);
      case 'On Leave':
        return Icon(Icons.beach_access, color: Colors.red);
      default:
        return Icon(Icons.help);
    }
  }


  Future<Image?> _decodePhoto(String base64Photo) async {
    try {
      final decodedBytes = base64Decode(base64Photo);
      return Image.memory(Uint8List.fromList(decodedBytes));
    } catch (e) {
      print('Error decoding photo: $e');
      return null;
    }
  }
}
 void _showLogoutConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Logout Confirmation"),
          content: Text("Are you sure you want to logout?"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Dismiss the dialog
              },
              child: Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Dismiss the dialog
                Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => LoginScreen()),
              );
              },
              child: Text("Logout"),
            ),
          ],
        );
      },
    );
  }