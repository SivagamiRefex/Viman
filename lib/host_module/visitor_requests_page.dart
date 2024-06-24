import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: VisitorRequestsPage(),
      routes: {
        '/dashboard': (context) => DummyPage(title: 'Dashboard'),
        '/visitor_requests': (context) => VisitorRequestsPage(),
      },
    );
  }
}

class VisitorRequest {
  final String name;
  final String purpose;
  final String date;
  final String checkInTime;

  VisitorRequest({
    required this.name,
    required this.purpose,
    required this.date,
    required this.checkInTime,
  });
}

class VisitorRequestsPage extends StatelessWidget {
  final List<VisitorRequest> requests = [
    VisitorRequest(name: "Praveena M", purpose: "Interview", date: "05/06/2024", checkInTime: "09:00 AM"),
    VisitorRequest(name: "Pavithra S", purpose: "Business Meeting", date: "05/06/2024", checkInTime: "09:00 AM"),
    VisitorRequest(name: "Dinesh R", purpose: "Interview", date: "05/06/2024", checkInTime: "09:00 AM"),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.indigo[300],
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                SizedBox(width: 10),
                Text('Visitor Requests'),
              ],
            ),
            Row(
              children: [
                Icon(Icons.notifications),
                SizedBox(width: 20),
                Image.asset(
                  'assets/LOGO_Refex.png',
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
                Navigator.pop(context); // Close the drawer
              },
            ),
            ListTile(
              leading: Icon(Icons.history),
              title: Text('Visit Log'),
              onTap: () {
                // Handle Visit Log tap
              },
            ),
          ],
        ),
      ),
      body: ListView.builder(
        padding: EdgeInsets.all(10),
        itemCount: requests.length,
        itemBuilder: (context, index) {
          return VisitorRequestCard(request: requests[index]);
        },
      ),
    );
  }
}

class VisitorRequestCard extends StatelessWidget {
  final VisitorRequest request;

  VisitorRequestCard({required this.request});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 10),
      child: Padding(
        padding: EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  child: Icon(Icons.person),
                ),
                SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.name,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(request.purpose),
                  ],
                ),
                Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(request.date, style: TextStyle(fontWeight: FontWeight.bold)),
                    Text("Check-In Time: ${request.checkInTime}"),
                  ],
                ),
              ],
            ),
            SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ButtonStyle(
                      backgroundColor: MaterialStateProperty.all(Colors.green),
                      foregroundColor: MaterialStateProperty.all(Colors.white),
                    ),
                    onPressed: () {
                      // Handle approve action
                      print('Approve button pressed for ${request.name}');
                    },
                    child: Text("Approve"),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    style: ButtonStyle(
                      backgroundColor: MaterialStateProperty.all(Colors.red),
                      foregroundColor: MaterialStateProperty.all(Colors.white),
                    ),
                    onPressed: () {
                      // Handle reject action
                      print('Reject button pressed for ${request.name}');
                    },
                    child: Text("Reject"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class DummyPage extends StatelessWidget {
  final String title;

  DummyPage({required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: Center(
        child: Text(title),
      ),
    );
  }
}
