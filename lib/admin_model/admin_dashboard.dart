import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'dart:convert';
import 'dart:typed_data';
import 'id_generation_page.dart';
import 'walk_in_status.dart';
import 'scheduled_visits.dart';
import 'walkin_approve.dart';
import 'adminwelcome.dart'; // Import the new page
import 'package:visitor_management_app/login_screen.dart';
import 'mis_report.dart';
import 'appointment_list_page.dart';
import 'package:shared_preferences/shared_preferences.dart';






class AdminDashboard extends StatefulWidget {




final String userEmail;




  AdminDashboard({required this.userEmail});
 
  @override
  _AdminDashboardState createState() => _AdminDashboardState();
}




class _AdminDashboardState extends State<AdminDashboard> {
  int checkedInVisitors = 0;
  int totalVisitors = 0;
  int checkedOutVisitors = 0;
  int invitedVisitors = 0;




  List<Map<String, dynamic>> justCheckedInVisitors = [];
  List<Map<String, dynamic>> justCheckedOutVisitors = [];
  List<Map<String, dynamic>> scheduledVisitors = [];




  @override
  void initState() {
    super.initState();
    fetchData();
    fetchVisitorData();
    print('Logged in user email in AdminDashboard: ${widget.userEmail}');
  }




  Future<void> fetchData() async {
    try {
      int walkInCheckinCount =
          await fetchCount('https://viman.refex.group/api/walkin_visitors/checkin_count');
      int scheduledCheckinCount =
          await fetchCount('https://viman.refex.group/api/scheduled_visitors/checkin_count');




      int walkInCheckoutCount =
          await fetchCount('https://viman.refex.group/api/walkin_visitors/checkout_count');
      int scheduledCheckoutCount =
          await fetchCount('https://viman.refex.group/api/scheduled_visitors/checkout_count');




      setState(() {
        checkedInVisitors = walkInCheckinCount + scheduledCheckinCount;
        totalVisitors = walkInCheckinCount + scheduledCheckinCount;
        checkedOutVisitors = walkInCheckoutCount + scheduledCheckoutCount;
        invitedVisitors = scheduledCheckinCount;
      });
    } catch (e) {
      print('Error fetching data: $e');
    }
  }




  Future<int> fetchCount(String url) async {
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);
      return data['results']['count'];
    } else {
      throw Exception('Failed to load count');
    }
  }












  Future<void> fetchVisitorData() async {
    try {
      List<Map<String, dynamic>> walkInCheckin = await fetchVisitors(
          'https://viman.refex.group/api/visitors/today_approved_walkin/Checkin', 'Walk-In');
      List<Map<String, dynamic>> invitedCheckin = await fetchVisitors(
          'https://viman.refex.group/api/scheduled_visitors/today_approved/Checkin', 'Invited');




      List<Map<String, dynamic>> walkInCheckout = await fetchVisitors(
          'https://viman.refex.group/api/visitors/today_approved_walkin/Checkout', 'Walk-In');
      List<Map<String, dynamic>> invitedCheckout = await fetchVisitors(
          'https://viman.refex.group/api/scheduled_visitors/today_approved/Checkout', 'Invited');




      List<Map<String, dynamic>> scheduled = await fetchVisitors(
          'https://viman.refex.group/api/scheduled_visitors/approved/appointmentdate', 'Scheduled');




      setState(() {
        justCheckedInVisitors = [...walkInCheckin, ...invitedCheckin];
        justCheckedOutVisitors = [...walkInCheckout, ...invitedCheckout];
        scheduledVisitors = scheduled;
      });
    } catch (e) {
      print('Error fetching visitor data: $e');
    }
  }




  Future<List<Map<String, dynamic>>> fetchVisitors(String url, String tag) async {
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      List<dynamic> data = jsonDecode(response.body)['results'];
      return data.map((item) {
        return {
          'name': item['visitor_name'] ?? 'Unknown',
          'photo': item['visitor_photo'],
          'time': item['check_in'] ?? item['check_out'],
          'tag': tag,
        };
      }).toList();
    } else {
      throw Exception('Failed to load visitors');
    }
  }




  Uint8List? decodeBase64(String? base64String) {
    if (base64String == null) return null;
    base64String = base64String.split(',').last;
    return base64.decode(base64String);
  }
String formatDateTime(String? dateTimeString) {
  if (dateTimeString == null || dateTimeString.isEmpty) {
    return '';
  }




  try {
    DateTime dateTime = DateTime.parse(dateTimeString); // Attempt to parse date string
    return DateFormat('yyyy-MM-dd HH:mm:ss').format(dateTime); // Format the parsed date as desired
  } catch (e) {
    print('Error parsing date: $e');
    return ''; // Return empty string or handle the error case appropriately
  }
}








  IconData getTagIcon(String tag) {
    switch (tag) {
      case 'Walk-In':
        return Icons.directions_walk; // Example icon for Walk-In
      case 'Invited':
        return Icons.mail_outline; // Example icon for Invited
      default:
        return Icons.error_outline; // Default icon if tag doesn't match expected values
    }
  }




  Color getTagColor(String tag) {
    switch (tag) {
      case 'Walk-In':
        return Colors.green; // Green color for Walk-In
      case 'Invited':
        return Colors.orange; // Orange color for Invited
      default:
        return Colors.grey; // Default color if tag doesn't match expected values
    }
  }








@override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      title: Text('Dashboard'),
      backgroundColor: Colors.teal[200], // Set the background color of the AppBar
      actions: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Icon(Icons.admin_panel_settings), // Add an icon instead of an image view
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
          // ListTile(
            // leading: Icon(Icons.directions_walk),
            // title: Text('WalkIns Status'),
            // onTap: () {
              // Navigator.push(
                // context,
                // MaterialPageRoute(builder: (context) => WalkInVisitsPage()),
              // );
            // },
          // ),
          //ListTile(
            //leading: Icon(Icons.check),
           // title: Text('Walk-in Approval'),
           // onTap: () {
             // Navigator.push(
                //context,
                //MaterialPageRoute(builder: (context) => WalkInApprovePage()),
              //);
            //},
          //),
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
                MaterialPageRoute(builder: (context) => WelcomeAdminHome(userEmail: widget.userEmail)), // Redirect to adminwelcome.dart
              );
            },
          ),


                    ListTile(
            leading: Icon(Icons.event), // Add icon for accessibility
            title: Text('Upcoming Appoinments'),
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
    body: Padding(
      padding: const EdgeInsets.all(16.0),
      child: LayoutBuilder(
        builder: (context, constraints) {
          bool isMobile = constraints.maxWidth < 600;


return Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Align(
      alignment: Alignment.centerRight,
      child: ElevatedButton.icon(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => IdGenerationPage()),
          );
        },
        icon: Icon(Icons.badge),
        label: Text('Generate ID Card Here'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.orange[200], // Background color
        ),
      ),
    ),
    SizedBox(height: 20),
    if (isMobile)
      Expanded(
        child: ListView(
          children: [
            _buildStatisticCard('Checked-in Visitors', '$checkedInVisitors', Icons.person, Colors.blue, double.infinity),
            SizedBox(height: 16),
            _buildStatisticCard('Total Visitors', '$totalVisitors', Icons.group, Colors.teal, double.infinity),
            SizedBox(height: 16),
            _buildStatisticCard('Checked-out Visitors', '$checkedOutVisitors', Icons.check_circle, Colors.green, double.infinity),
            SizedBox(height: 16),
            _buildStatisticCard('Invited Visitors', '$invitedVisitors', Icons.mail, Colors.cyan, double.infinity),
            SizedBox(height: 20),
            Container(
              height: 300,
              width: double.infinity,
              child: SingleChildScrollView(
                scrollDirection: Axis.vertical,
child: _buildVisitorsTable(
  'Just Checked-in',
  justCheckedInVisitors,
  Colors.blue[50]!,
  ['Photo', 'Name', 'Check-in Time', 'Tag'],
),
              ),
            ),
            SizedBox(height: 16),
            Container(
              height: 300,
              width: double.infinity,
              child: SingleChildScrollView(
                scrollDirection: Axis.vertical,
child: _buildVisitorsTable(
  'Just Checked-out',
  justCheckedOutVisitors,
  Colors.orange[50]!,
  ['Photo', 'Name', 'Check-out Time', 'Tag'],
),
              ),
            ),
            SizedBox(height: 16),
            Container(
              height: 300, // Set a fixed height
              width: double.infinity, // Set width to fill the container
              child: SingleChildScrollView(
                scrollDirection: Axis.vertical,
child: _buildVisitorsTable(
  'Scheduled Visitors',
  scheduledVisitors,
  Colors.cyan[50]!,
  ['Photo', 'Name', 'Scheduled Time', 'Tag'],
),
              ),
            ),
          ],
        ),
      )
    else
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                double cardWidth = (constraints.maxWidth - 54) / 4; // 3 spacers * 18px + 4 cards
                return Wrap(
                  spacing: 18.0,
                  runSpacing: 18.0,
                  children: [
                    _buildStatisticCard('Checked-in Visitors', '$checkedInVisitors', Icons.person, Colors.blue, cardWidth),
                    _buildStatisticCard('Total Visitors', '$totalVisitors', Icons.group, Colors.teal, cardWidth),
                    _buildStatisticCard('Checked-out Visitors', '$checkedOutVisitors', Icons.check_circle, Colors.green, cardWidth),
                    _buildStatisticCard('Invited Visitors', '$invitedVisitors', Icons.mail, Colors.cyan, cardWidth),
                  ],
                );
              },
            ),
            SizedBox(height: 20),
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 300, // Set a fixed height
                      width: double.infinity, // Set width to fill the container
                      child: SingleChildScrollView(
                        scrollDirection: Axis.vertical,
child: _buildVisitorsTable(
  'Just Checked-in',
  justCheckedInVisitors,
  Colors.blue[50]!,
  ['Photo', 'Name', 'Check-in Time', 'Tag'],
),
                      ),
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Container(
                      height: 300, // Set a fixed height
                      width: double.infinity, // Set width to fill the container
                      child: SingleChildScrollView(
                        scrollDirection: Axis.vertical,
child: _buildVisitorsTable(
  'Just Checked-out',
  justCheckedOutVisitors,
  Colors.orange[50]!,
  ['Photo', 'Name', 'Check-out Time', 'Tag'],
),
                      ),
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Container(
                      height: 300, // Set a fixed height
                      width: double.infinity, // Set width to fill the container
                      child: SingleChildScrollView(
                        scrollDirection: Axis.vertical,
                       child: _buildVisitorsTable(
  'Scheduled Visitors',
  scheduledVisitors,
  Colors.cyan[50]!,
  ['Photo', 'Name', 'Scheduled Time', 'Tag'],
),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
  ],
);


        },
      ),
    ),
  );
}




Widget _buildStatisticCard(String title, String count, IconData icon, Color color, double width) {
  return Container(
    width: width,
    child: Card(
      color: color,
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.white, size: 40),
            SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
            ),
            SizedBox(height: 5),
            Text(
              count,
              style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    ),
  );
}


Widget _buildVisitorsTable(
  String title,
  List<Map<String, dynamic>> visitors,
  Color color,
  List<String> columnHeaders
) {
  return Card(
    elevation: 2,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          color: color,
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.person, color: Colors.black54),
              SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black54),
              ),
            ],
          ),
        ),
        // Add a SingleChildScrollView for horizontal scrolling
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: columnHeaders.map((header) => DataColumn(label: Text(header))).toList(),
            rows: visitors.isNotEmpty
                ? visitors.map((visitor) {
                    Uint8List? photo = decodeBase64(visitor['photo']);
                    return DataRow(
                      cells: [
                        DataCell(
                          CircleAvatar(
                            radius: 20,
                            backgroundImage: photo != null
                                ? MemoryImage(photo)
                                : AssetImage('assets/default_profile.png') as ImageProvider,
                          ),
                        ),
                        DataCell(Text(visitor['name'] ?? 'Unknown')),
                        DataCell(Text(formatDateTime(visitor['time'] ?? ''))),
                        DataCell(Icon(getTagIcon(visitor['tag'] ?? ''), color: getTagColor(visitor['tag'] ?? ''))),
                      ],
                    );
                  }).toList()
                : [
                    DataRow(
                      cells: [
                        DataCell(Text('No data available', style: TextStyle(color: Colors.black54, fontSize: 16))),
                        DataCell(Text('')),
                        DataCell(Text('')),
                        DataCell(Text('')),
                      ],
                    ),
                  ],
          ),
        ),
      ],
    ),
  );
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
            onPressed: () async {
              Navigator.of(context).pop(); // Dismiss the dialog
             
              // Clear authentication token and user type from SharedPreferences
              SharedPreferences prefs = await SharedPreferences.getInstance();
              await prefs.remove('auth_token');
              await prefs.remove('user_type');
             
              // Redirect to LoginScreen
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => LoginScreen()),
                (Route<dynamic> route) => false,
              );
            },
            child: Text("Logout"),
          ),
        ],
      );
    },
  );
}


