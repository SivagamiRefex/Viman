import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'visitor_edit_popup.dart'; // Import the visitor edit popup widget

class IdGenerationPage extends StatefulWidget {
  @override
  _IdGenerationPageState createState() => _IdGenerationPageState();
}

class _IdGenerationPageState extends State<IdGenerationPage> {
  List<dynamic> walkInVisitors = []; // List to hold walk-in visitor data
  List<dynamic> invitedVisitors = []; // List to hold invited visitor data

  @override
  void initState() {
    super.initState();
    fetchWalkInVisitors();
    fetchInvitedVisitors(); // Fetch invited visitors when the widget initializes
  }

  Future<void> fetchWalkInVisitors() async {
    final url = Uri.parse('https://viman.refex.group/api/walkin-visitor/print');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);
      setState(() {
        walkInVisitors = jsonData['results'];
      });
    } else {
      throw Exception('Failed to load walk-in visitors data');
    }
  }

  Future<void> fetchInvitedVisitors() async {
    final url = Uri.parse('https://viman.refex.group/api/scheduled-visitor/print');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);
      setState(() {
        invitedVisitors = jsonData['results'];
      });
    } else {
      throw Exception('Failed to load invited visitors data');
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

  // Function to build the list of visitors
  Widget buildVisitorList(List<dynamic> visitors, Color color, IconData icon, bool isWalkIn) {
    return ListView.builder(
      itemCount: visitors.length,
      itemBuilder: (BuildContext context, int index) {
        var visitor = visitors[index];

        return Card(
          color: color,
          margin: EdgeInsets.all(8.0),
          child: ListTile(
            leading: decodeBase64Image(visitor['visitor_photo'] ?? ''), // Handle null or empty visitor photo
            title: Row(
              children: [
                Icon(icon, color: Colors.white), // Icon to differentiate the visitor type
                SizedBox(width: 8),
                Text(visitor['visitor_name'] ?? ''),
              ],
            ),
            subtitle: Text(visitor['visitor_phone'] ?? ''),
            trailing: IconButton(
              icon: Icon(Icons.edit),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => VisitorEditPopup(visitor: visitor, isWalkIn: isWalkIn),
                    fullscreenDialog: true,
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

@override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      title: Text('Today\'s Visitors'),
    ),
    body: LayoutBuilder(
      builder: (context, constraints) {
        bool isMobile = constraints.maxWidth < 600;

        return isMobile
            ? Column(
                children: [
                  // For Walk-in Visitors
                  Expanded(
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Row(
                            children: [
                              Icon(Icons.directions_walk, color: Colors.green),
                              SizedBox(width: 8),
                              Text(
                                'Walk-in Visitors',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                        Expanded(child: buildVisitorList(walkInVisitors, Colors.lightGreen, Icons.directions_walk, true)),
                      ],
                    ),
                  ),
                  // For Invited Visitors
                  Expanded(
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Row(
                            children: [
                              Icon(Icons.mail_outline, color: Colors.orange),
                              SizedBox(width: 8),
                              Text(
                                'Invited Visitors',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                        Expanded(child: buildVisitorList(invitedVisitors, Colors.orange, Icons.mail_outline, false)),
                      ],
                    ),
                  ),
                ],
              )
            : Row(
                children: [
                  // Left half for Walk-in Visitors
                  Expanded(
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Row(
                            children: [
                              Icon(Icons.directions_walk, color: Colors.green),
                              SizedBox(width: 8),
                              Text(
                                'Walk-in Visitors',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                        Expanded(child: buildVisitorList(walkInVisitors, Colors.lightGreen, Icons.directions_walk, true)),
                      ],
                    ),
                  ),
                  // Right half for Invited Visitors
                  Expanded(
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Row(
                            children: [
                              Icon(Icons.mail_outline, color: Colors.orange),
                              SizedBox(width: 8),
                              Text(
                                'Invited Visitors',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                        Expanded(child: buildVisitorList(invitedVisitors, Colors.orange, Icons.mail_outline, false)),
                      ],
                    ),
                  ),
                ],
              );
      },
    ),
  );
}


}
