import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'id_generation_page.dart'; // Import the updated ID Generation page
import 'walk_in_visits.dart';
import 'scheduled_visits.dart';
import '../new_visitor/emailscreen.dart';
import '../return_visitor_model/ReturningVisitorScreen.dart';

class AdminDashboard extends StatefulWidget {
  @override
  _AdminDashboardState createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  Future<List<Map<String, dynamic>>> fetchVisitors() async {
    final response = await http.get(Uri.parse('http://192.168.1.100:3001/api/visitors'));

    if (response.statusCode == 200) {
      List<dynamic> data = jsonDecode(response.body);
      List<Map<String, dynamic>> visitors = [];

      for (var item in data) {
        visitors.add({
          'name': item['name'],
          'email': item['email'],
          'company': item['company'],
          'location': item['location'],
          'phone': item['phone'],
          'photo': item['photo'], // Replace with actual field name for photo
        });
      }

      return visitors;
    } else {
      throw Exception('Failed to load visitors');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Admin Dashboard'),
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
              title: Text('Walk-in Visits'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => WalkInVisitsPage()),
                );
              },
            ),
            ListTile(
              title: Text('Scheduled Visits'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ScheduledVisitsPage()),
                );
              },
            ),
            ListTile(
              title: Text('ID Card Generation'), // Added menu item for ID Card Generation
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => IdGenerationPage(fetchVisitors: fetchVisitors)),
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
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => IdGenerationPage(fetchVisitors: fetchVisitors)),
                );
              },
              child: Text('Generate ID Card Here'),
            ),
            SizedBox(height: 20),
            LayoutBuilder(
              builder: (context, constraints) {
                double cardWidth = (constraints.maxWidth - 54) / 4; // 3 spacers * 18px + 4 cards
                return Wrap(
                  spacing: 18.0,
                  runSpacing: 18.0,
                  children: [
                    _buildStatisticCard('Checked-in Visitors', '24', Icons.person, Colors.blue, cardWidth),
                    _buildStatisticCard('Total Visitors', '598', Icons.group, Colors.teal, cardWidth),
                    _buildStatisticCard('Checked-out Visitors', '424', Icons.check_circle, Colors.green, cardWidth),
                    _buildStatisticCard('Invited Visitors', '84%', Icons.mail, Colors.cyan, cardWidth),
                  ],
                );
              },
            ),
            SizedBox(height: 20),
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: _buildVisitorsTable(
                      'Just Checked-in',
                      ['Chris Carter', 'Andrew Miller', 'Neeta Sharma', 'Jason Clarke', 'Jeremy Hill', 'Rahul Kumar'],
                      Colors.blue[50]!,
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: _buildVisitorsTable(
                      'Just Checked-out',
                      ['Rachel Parker', 'Matt Lee', 'Sumit Goel', 'Mike Stills', 'Nancy Smith', 'Tony McCain'],
                      Colors.orange[50]!,
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: _buildVisitorsTable(
                      'Scheduled Visitors',
                      ['Mary Harris', 'Khaled Hamad', 'Tyler Green', 'Eric Wood', 'Venkat Raju', 'Jessica Williams'],
                      Colors.cyan[50]!,
                    ),
                  ),
                ],
              ),
            ),
          ],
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

  Widget _buildVisitorsTable(String title, List<String> visitors, Color color) {
    return Card(
      elevation: 2,
      child: Column(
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
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: visitors.map((visitor) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundImage: AssetImage('assets/default_profile.png'), // Replace with actual profile image
                      ),
                      SizedBox(width: 10),
                      Expanded(child: Text(visitor)),
                      Text('10:00 AM'), // Replace with actual check-in/check-out time
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
