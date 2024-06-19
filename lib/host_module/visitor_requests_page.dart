import 'package:flutter/material.dart';

class VisitorRequestsPage extends StatelessWidget {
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
          ],
        ),
      ),
      body: Center(
        child: Text('Visitor Requests Content Here'),
      ),
    );
  }
}
