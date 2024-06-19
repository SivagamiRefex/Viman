import 'package:flutter/material.dart';
import '../host_module/create_appointment_page.dart'; // Import the CreateAppointmentPage
import '../host_module/scheduled_appointments_page.dart'; // Import the ScheduledAppointmentsPage

class DashboardPage extends StatefulWidget {
  @override
  _DashboardPageState createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  String? _selectedStatus;

  // Example data for upcoming events
  List<Map<String, dynamic>> upcomingEvents = [
    {
      'name': 'John Doe',
      'email': 'john.doe@example.com',
      'phone': '+1234567890',
      'purpose': 'Meeting',
      'status': 'Checked In',
      'avatar': 'assets/default_profile.png', // Replace with actual avatar path
    },
    {
      'name': 'Jane Smith',
      'email': 'jane.smith@example.com',
      'phone': '+9876543210',
      'purpose': 'Interview',
      'status': 'Scheduled',
      'avatar': 'assets/default_profile.png', // Replace with actual avatar path
    },
    // Add more events as needed
  ];

  List<Map<String, dynamic>> scheduledAppointments = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.indigo[300], // Good color for nav bar
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                SizedBox(width: 10),
                Text('Dashboard'),
              ],
            ),
            Row(
              children: [
                Icon(Icons.notifications),
                SizedBox(width: 20),
                Image.asset(
                  'assets/LOGO_Refex.png', // Replace with the actual path to your logo
                  height: 40,
                ),
              ],
            ),
          ],
        ),
        foregroundColor: Colors.white,
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            DrawerHeader(
              decoration: BoxDecoration(
                color: Colors.blue,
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
                // Handle Visit Log tap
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
                      scheduledAppointments: scheduledAppointments,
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
                Text('Hi, Hostname', style: TextStyle(fontSize: 18)),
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
                  },
                ),
              ],
            ),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStatisticCard('Total Visitors', 150, Colors.blue),
                _buildStatisticCard('Today\'s Visitors', 8, Colors.orange),
                _buildStatisticCard('Walk-ins Today', 2, Colors.purple),
                _buildStatisticCard('Scheduled Visitors', 5, Colors.green),
              ],
            ),
            SizedBox(height: 20),
            Text(
              'Upcoming Events',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16), // Add space between title and table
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
                    horizontalInside: BorderSide(width: 1, color: Colors.grey),
                  ),
                  children: [
                    TableRow(
                      decoration: BoxDecoration(
                        color: Colors.grey[200], // Light background color for header
                      ),
                      children: [
                        TableCell(
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text('Name', style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ),
                        TableCell(
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text('Email', style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ),
                        TableCell(
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text('Phone', style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ),
                        TableCell(
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text('Purpose', style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ),
                        TableCell(
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text('Status', style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                    ),
                    for (var event in upcomingEvents)
                      TableRow(
                        children: [
                          TableCell(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8.0),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 15,
                                    backgroundImage: AssetImage(event['avatar']),
                                  ),
                                  SizedBox(width: 8),
                                  Expanded(child: Text(event['name'])),
                                ],
                              ),
                            ),
                          ),
                          TableCell(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8.0),
                              child: Text(event['email']),
                            ),
                          ),
                          TableCell(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8.0),
                              child: Text(event['phone']),
                            ),
                          ),
                          TableCell(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8.0),
                              child: Text(event['purpose']),
                            ),
                          ),
                          TableCell(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8.0),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.check_circle,
                                    color: _getStatusColor(event['status']),
                                  ),
                                  Text(
                                    event['status'],
                                    style: TextStyle(
                                      color: _getStatusColor(event['status']),
                                    ),
                                  ),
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
            SizedBox(height: 20),
            Center(
              child: ElevatedButton.icon(
                onPressed: () {
                  _navigateToCreateAppointmentPage(context); // Call the navigation method
                },
                icon: Icon(Icons.add), // Add the plus icon
                label: Text('Create Appointment'),
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(200, 45), // Adjusted size
                  padding: EdgeInsets.symmetric(vertical: 12.0), // Padding around text
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Checked In':
        return Colors.green;
      case 'Scheduled':
        return Colors.blue;
      default:
        return Colors.black;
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
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              SizedBox(height: 8),
              Text(
                '$count',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _getStatusIcon(String status) {
    IconData iconData;
    Color iconColor;

    switch (status) {
      case 'Available':
        iconData = Icons.check_circle_outline;
        iconColor = Colors.green;
        break;
      case 'In a Meeting':
        iconData = Icons.schedule;
        iconColor = Colors.orange;
        break;
      case 'On Leave':
        iconData = Icons.beach_access;
        iconColor = Colors.blue;
        break;
      default:
        iconData = Icons.info_outline;
        iconColor = Colors.grey;
    }

    return Icon(
      iconData,
      color: iconColor,
    );
  }

  void _navigateToCreateAppointmentPage(BuildContext context) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CreateAppointmentPage(),
      ),
    );

    if (result != null && result is Map<String, dynamic>) {
      setState(() {
        scheduledAppointments.add(result);
      });
    }
  }
}


