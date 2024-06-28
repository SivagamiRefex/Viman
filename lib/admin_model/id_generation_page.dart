import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'visitor_edit_popup.dart'; // Import the visitor edit popup widget
import 'id_generation_page.dart';
import 'walk_in_status.dart';
import 'scheduled_visits.dart';
import 'walkin_approve.dart';
import 'admin_dashboard.dart';
import 'adminwelcome.dart';

class Visitor {
  final String visitorName;
  final String visitorPhoto;
  final String visitorPhone;

  Visitor({
    required this.visitorName,
    required this.visitorPhoto,
    required this.visitorPhone,
  });

  factory Visitor.fromJson(Map<String, dynamic> json) {
    return Visitor(
      visitorName: json['visitor_name'],
      visitorPhoto: json['visitor_photo'],
      visitorPhone: json['visitor_phone'],
    );
  }
}

class IdGenerationPage extends StatefulWidget {
  @override
  _IdGenerationPageState createState() => _IdGenerationPageState();
}

class _IdGenerationPageState extends State<IdGenerationPage> {
  List<Visitor> visitors = []; // List to hold visitor data

  @override
  void initState() {
    super.initState();
    fetchData(); // Fetch data when the widget initializes
  }

  Future<void> fetchData() async {
    final url = Uri.parse('http://192.168.1.100:3001/api/walkin-visitor/print');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);
      setState(() {
        visitors = (jsonData['results'] as List)
            .map((visitorJson) => Visitor.fromJson(visitorJson))
            .toList();
      });
    } else {
      throw Exception('Failed to load data');
    }
  }

  // Function to decode base64 image
  Widget decodeBase64Image(String base64String) {
    if (base64String.isNotEmpty) {
      return Image.memory(
        base64Decode(base64String),
        fit: BoxFit.cover,
        width: 50, // Adjust the size as needed
        height: 50,
      );
    } else {
      // Return a placeholder or default image widget
      return Icon(Icons.person); // Placeholder icon for example
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal[200], // Set the background color of the AppBar
        title: Text('Today\'s Visitors'),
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
      body: ListView.builder(
        itemCount: visitors.length,
        itemBuilder: (BuildContext context, int index) {
          var visitor = visitors[index];

          return Card(
            margin: EdgeInsets.all(8.0),
            child: ListTile(
              leading: decodeBase64Image(visitor.visitorPhoto), // Handle null or empty visitor photo
              title: Text(visitor.visitorName),
              subtitle: Text(visitor.visitorPhone),
              trailing: IconButton(
                icon: Icon(Icons.edit),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => VisitorEditPopup(visitor: visitor),
                      fullscreenDialog: true,
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
